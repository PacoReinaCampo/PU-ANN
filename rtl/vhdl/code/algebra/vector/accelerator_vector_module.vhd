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
--              Peripheral-NTM for MPSoC                                      --
--              Neural Turing Machine for MPSoC                               --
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

-- Sequence the input and result transfers for vector module.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.

entity accelerator_vector_module is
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

    -- Operand transfer strobe.
    data_in_enable : in    std_logic;

    -- Stream strobe.
    data_enable : out   std_logic;

    -- Result transfer strobe.
    data_out_enable : out   std_logic;

    -- Active extent and data words.
    length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_vector_module;

-- Buffer incoming samples and sequence computation and result transfers.

architecture accelerator_vector_module_architecture of accelerator_vector_module is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Euclidean norm. DATA_ENABLE requests a sample and DATA_OUT_ENABLE marks the result.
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
    STATE_CLEAR,
    STATE_SUM,
    STATE_OUTPUT
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state      : controller_fsm_t;
  signal len_i      : natural range 0 to MAX_DIM;
  signal idx_i      : natural range 0 to MAX_DIM;
  signal count_data : natural range 0 to MAX_DIM;

  -- Accumulated squares and saved input data.
  signal squares  : ann_word_t;
  signal data_buf : ann_buffer_t(0 to MAX_DIM - 1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      state           <= STATE_STARTER;
      ready           <= '0';
      data_enable     <= '0';
      data_out_enable <= '0';
      data_out        <= ZERO_DATA;
      idx_i           <= 0;
      len_i           <= 0;
      count_data      <= 0;
    elsif rising_edge(clk) then
      ready           <= '0';
      data_enable     <= '0';
      data_out_enable <= '0';

      case state is

        when STATE_STARTER =>

          if (start = '1') then
            len_i <= to_integer(unsigned(length_in));
            idx_i <= 0;
            if (to_integer(unsigned(length_in)) = 0) then
              ready <= '1';
            else
              count_data  <= 0;
              data_enable <= '1';
              state       <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if (count_data < len_i and data_in_enable = '1') then
            data_buf(count_data) <= data_in;
            count_data           <= count_data + 1;
            if (count_data + 1 < len_i) then
              data_enable <= '1';
            end if;
          end if;
          if (count_data = len_i) then
            state <= STATE_CLEAR;
          end if;

        when STATE_CLEAR =>

          squares <= ZERO_DATA;
          state   <= STATE_SUM;

        when STATE_SUM =>

          squares <= fp_add(squares, fp_mul(data_buf(idx_i), data_buf(idx_i)));
          if (idx_i + 1 = len_i) then
            idx_i <= 0;
            state <= STATE_OUTPUT;
          else
            idx_i <= idx_i + 1;
          end if;

        when STATE_OUTPUT =>

          data_out        <= fp_sqrt(squares);
          data_out_enable <= '1';
          state           <= STATE_STARTER;
          ready           <= '1';

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_vector_module_architecture;
