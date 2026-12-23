--------------------------------------------------------------------------------
--                                            __ _      _     _               --
--                                           / _(_)    | |   | |              --
--                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              --
--               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              --
--              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              --
--               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              --
--                  | |                                                       --
--                  |_|                                                       --
--                                                                            --
--                                                                            --
--              Peripheral-ANN for MPSoC                                      --
--              Artificial Neural Network for MPSoC                           --
--                                                                            --
--------------------------------------------------------------------------------

-- Copyright (c) 2020-2021 by the author(s)
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.
--
--------------------------------------------------------------------------------
-- Author(s):
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.accelerator_arithmetic_vhdl_pkg.all;
  use work.accelerator_core_vhdl_pkg.all;

-- Update the state gate vector for the convolutional LSTM controller.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_state_gate_vector is
  generic (
    -- Word and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- Processing clock and reset.
    clk : in    std_logic;
    rst : in    std_logic;

    -- Request an operation and indicate completion.
    start : in    std_logic;
    ready : out   std_logic;

    i_in_enable : in    std_logic; -- for l in 0 to L-1
    f_in_enable : in    std_logic; -- for l in 0 to L-1
    a_in_enable : in    std_logic; -- for l in 0 to L-1

    i_out_enable : out   std_logic; -- for l in 0 to L-1
    f_out_enable : out   std_logic; -- for l in 0 to L-1
    a_out_enable : out   std_logic; -- for l in 0 to L-1

    s_in_enable : in    std_logic; -- for l in 0 to L-1

    s_out_enable : out   std_logic; -- for l in 0 to L-1

    -- Number of elements along the L axis.
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Cell state and associated gate operands.
    s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    f_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Updated cell state word.
    s_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_state_gate_vector;

-- Buffer incoming samples and sequence computation and result transfers.

architecture accelerator_state_gate_vector_architecture of accelerator_state_gate_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- s[t] = f[t]*s[t-1] + i[t]*a[t]. S_OUT_ENABLE qualifies results.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Maximum dimension representable by the control field.
  constant MAX_DIM : positive := 2 ** CONTROL_SIZE - 1;

  -- Control phases for accepting requests and producing results.

  type controller_fsm_t is (
    STATE_STARTER,
    STATE_INPUT,
    STATE_STATE
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state   : controller_fsm_t;
  signal len_l   : natural range 0 to MAX_DIM;
  signal idx_l   : natural range 0 to MAX_DIM;
  signal count_i : natural range 0 to MAX_DIM;
  signal count_f : natural range 0 to MAX_DIM;
  signal count_a : natural range 0 to MAX_DIM;
  signal count_s : natural range 0 to MAX_DIM;

  -- Gate values and cell state held across computation phases.
  signal i_buf : ann_buffer_t(0 to MAX_DIM - 1);
  signal f_buf : ann_buffer_t(0 to MAX_DIM - 1);
  signal a_buf : ann_buffer_t(0 to MAX_DIM - 1);
  signal s_buf : ann_buffer_t(0 to MAX_DIM - 1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      state        <= STATE_STARTER;
      ready        <= '0';
      i_out_enable <= '0';
      f_out_enable <= '0';
      a_out_enable <= '0';
      s_out_enable <= '0';
      s_out        <= ZERO_DATA;
      idx_l        <= 0;
      len_l        <= 0;
      count_i      <= 0;
      count_f      <= 0;
      count_a      <= 0;
      count_s      <= 0;
    elsif rising_edge(clk) then
      ready        <= '0';
      i_out_enable <= '0';
      f_out_enable <= '0';
      a_out_enable <= '0';
      s_out_enable <= '0';

      case state is

        when STATE_STARTER =>

          if (start = '1') then
            len_l <= to_integer(unsigned(size_l_in));
            idx_l <= 0;
            if (to_integer(unsigned(size_l_in)) = 0) then
              ready <= '1';
            else
              count_i      <= 0;
              i_out_enable <= '1';
              count_f      <= 0;
              f_out_enable <= '1';
              count_a      <= 0;
              a_out_enable <= '1';
              count_s      <= 0;
              state        <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if (count_i < len_l and i_in_enable = '1') then
            i_buf(count_i) <= i_in;
            count_i        <= count_i + 1;
            if (count_i + 1 < len_l) then
              i_out_enable <= '1';
            end if;
          end if;
          if (count_f < len_l and f_in_enable = '1') then
            f_buf(count_f) <= f_in;
            count_f        <= count_f + 1;
            if (count_f + 1 < len_l) then
              f_out_enable <= '1';
            end if;
          end if;
          if (count_a < len_l and a_in_enable = '1') then
            a_buf(count_a) <= a_in;
            count_a        <= count_a + 1;
            if (count_a + 1 < len_l) then
              a_out_enable <= '1';
            end if;
          end if;
          if (count_s < len_l and s_in_enable = '1') then
            s_buf(count_s) <= s_in;
            count_s        <= count_s + 1;
          end if;
          if (count_i = len_l and count_f = len_l and count_a = len_l and count_s = len_l) then
            state <= STATE_STATE;
          end if;

        when STATE_STATE =>

          s_out        <= fp_add(fp_mul(f_buf(idx_l), s_buf(idx_l)), fp_mul(i_buf(idx_l), a_buf(idx_l)));
          s_out_enable <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_STARTER;
            ready <= '1';
          else
            idx_l <= idx_l + 1;
          end if;

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_state_gate_vector_architecture;
