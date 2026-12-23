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

-- Update the hidden gate vector for the convolutional LSTM controller.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_hidden_gate_vector is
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

    s_in_enable : in    std_logic; -- for l in 0 to L-1
    o_in_enable : in    std_logic; -- for l in 0 to L-1

    s_out_enable : out   std_logic; -- for l in 0 to L-1
    o_out_enable : out   std_logic; -- for l in 0 to L-1

    h_out_enable : out   std_logic; -- for l in 0 to L-1

    -- Number of elements along the L axis.
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Cell state and associated gate operands.
    s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    o_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Hidden state result word.
    h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_hidden_gate_vector;

-- Buffer incoming samples and sequence computation and result transfers.

architecture accelerator_hidden_gate_vector_architecture of accelerator_hidden_gate_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- h[t] = o[t]*tanh(s[t]).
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
    STATE_HIDDEN
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state   : controller_fsm_t;
  signal len_l   : natural range 0 to MAX_DIM;
  signal idx_l   : natural range 0 to MAX_DIM;
  signal count_s : natural range 0 to MAX_DIM;
  signal count_o : natural range 0 to MAX_DIM;

  -- Cell state and gate values held across computation phases.
  signal s_buf : ann_buffer_t(0 to MAX_DIM - 1);
  signal o_buf : ann_buffer_t(0 to MAX_DIM - 1);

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
      s_out_enable <= '0';
      o_out_enable <= '0';
      h_out_enable <= '0';
      h_out        <= ZERO_DATA;
      idx_l        <= 0;
      len_l        <= 0;
      count_s      <= 0;
      count_o      <= 0;
    elsif rising_edge(clk) then
      ready        <= '0';
      s_out_enable <= '0';
      o_out_enable <= '0';
      h_out_enable <= '0';

      case state is

        when STATE_STARTER =>

          if (start = '1') then
            len_l <= to_integer(unsigned(size_l_in));
            idx_l <= 0;
            if (to_integer(unsigned(size_l_in)) = 0) then
              ready <= '1';
            else
              count_s      <= 0;
              s_out_enable <= '1';
              count_o      <= 0;
              o_out_enable <= '1';
              state        <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if (count_s < len_l and s_in_enable = '1') then
            s_buf(count_s) <= s_in;
            count_s        <= count_s + 1;
            if (count_s + 1 < len_l) then
              s_out_enable <= '1';
            end if;
          end if;
          if (count_o < len_l and o_in_enable = '1') then
            o_buf(count_o) <= o_in;
            count_o        <= count_o + 1;
            if (count_o + 1 < len_l) then
              o_out_enable <= '1';
            end if;
          end if;
          if (count_s = len_l and count_o = len_l) then
            state <= STATE_HIDDEN;
          end if;

        when STATE_HIDDEN =>

          h_out        <= fp_mul(o_buf(idx_l), fp_tanh(s_buf(idx_l)));
          h_out_enable <= '1';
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

end architecture accelerator_hidden_gate_vector_architecture;
