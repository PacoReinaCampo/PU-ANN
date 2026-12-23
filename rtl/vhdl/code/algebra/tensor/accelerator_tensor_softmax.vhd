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

-- Sequence the input and result transfers for tensor softmax.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_tensor_softmax is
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

    -- Operand transfer strobes for the active dimensions.
    data_in_i_enable : in    std_logic;
    data_in_j_enable : in    std_logic;
    data_in_k_enable : in    std_logic;

    -- Stream strobes for the active dimensions.
    data_i_enable : out   std_logic;
    data_j_enable : out   std_logic;
    data_k_enable : out   std_logic;

    -- Result transfer strobes for the active dimensions.
    data_out_i_enable : out   std_logic;
    data_out_j_enable : out   std_logic;
    data_out_k_enable : out   std_logic;

    -- Active dimensions, input operands and result word.
    size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_tensor_softmax;

-- Buffer incoming samples and sequence computation and result transfers.

architecture accelerator_tensor_softmax_architecture of accelerator_tensor_softmax is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Softmax along the last axis. Subtract the row maximum before exponentiation.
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
    STATE_ROW_INIT,
    STATE_ROW_MAX,
    STATE_ROW_EXP,
    STATE_ROW_SUM,
    STATE_ROW_OUTPUT,
    STATE_ROW_NEXT
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state      : controller_fsm_t;
  signal len_i      : natural range 0 to MAX_DIM;
  signal len_j      : natural range 0 to MAX_DIM;
  signal len_k      : natural range 0 to MAX_DIM;
  signal idx_i      : natural range 0 to MAX_DIM;
  signal idx_j      : natural range 0 to MAX_DIM;
  signal idx_k      : natural range 0 to MAX_DIM;
  signal count_data : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_data_1 : natural range 0 to MAX_DIM;
  signal pos_data_2 : natural range 0 to MAX_DIM;

  -- Row maximum and saved data for normalization.
  signal row_max  : ann_word_t;
  signal row_sum  : ann_word_t;
  signal data_buf : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      state             <= STATE_STARTER;
      ready             <= '0';
      data_i_enable     <= '0';
      data_j_enable     <= '0';
      data_k_enable     <= '0';
      data_out_i_enable <= '0';
      data_out_j_enable <= '0';
      data_out_k_enable <= '0';
      data_out          <= ZERO_DATA;
      idx_i             <= 0;
      idx_j             <= 0;
      idx_k             <= 0;
      len_i             <= 0;
      len_j             <= 0;
      len_k             <= 0;
      count_data        <= 0;
      pos_data_1        <= 0;
      pos_data_2        <= 0;
    elsif rising_edge(clk) then
      ready             <= '0';
      data_i_enable     <= '0';
      data_j_enable     <= '0';
      data_k_enable     <= '0';
      data_out_i_enable <= '0';
      data_out_j_enable <= '0';
      data_out_k_enable <= '0';

      case state is

        when STATE_STARTER =>

          if (start = '1') then
            len_i <= to_integer(unsigned(size_i_in));
            len_j <= to_integer(unsigned(size_j_in));
            len_k <= to_integer(unsigned(size_k_in));
            idx_i <= 0;
            idx_j <= 0;
            idx_k <= 0;
            if (to_integer(unsigned(size_i_in)) = 0 or to_integer(unsigned(size_j_in)) = 0 or to_integer(unsigned(size_k_in)) = 0) then
              ready <= '1';
            else
              count_data    <= 0;
              pos_data_1    <= 0;
              pos_data_2    <= 0;
              data_i_enable <= '1';
              data_j_enable <= '1';
              data_k_enable <= '1';
              state         <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if (count_data < len_i * len_j * len_k and data_in_k_enable = '1' and (data_in_i_enable = '1' or pos_data_1 /= 0 or pos_data_2 /= 0) and (data_in_j_enable = '1' or pos_data_2 /= 0)) then
            data_buf(count_data) <= data_in;
            count_data           <= count_data + 1;
            if (count_data + 1 < len_i * len_j * len_k) then
              if (pos_data_1 + 1 = len_j and pos_data_2 + 1 = len_k) then
                data_i_enable <= '1';
              end if;
              if (pos_data_2 + 1 = len_k) then
                data_j_enable <= '1';
              end if;
              data_k_enable <= '1';
            end if;
            if (pos_data_2 + 1 = len_k) then
              pos_data_2 <= 0;
              if (pos_data_1 + 1 = len_j) then
                pos_data_1 <= 0;
              else
                pos_data_1 <= pos_data_1 + 1;
              end if;
            else
              pos_data_2 <= pos_data_2 + 1;
            end if;
          end if;
          if (count_data = len_i * len_j * len_k) then
            state <= STATE_ROW_INIT;
          end if;

        when STATE_ROW_INIT =>

          row_sum <= ZERO_DATA;
          row_max <= data_buf(((idx_i * len_j + idx_j) * len_k + 0));
          state   <= STATE_ROW_MAX;

        when STATE_ROW_MAX =>

          if (fp_less(row_max, data_buf(((idx_i * len_j + idx_j) * len_k + idx_k)))) then
            row_max <= data_buf(((idx_i * len_j + idx_j) * len_k + idx_k));
          end if;
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= STATE_ROW_EXP;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_ROW_EXP =>

          data_buf(((idx_i * len_j + idx_j) * len_k + idx_k)) <= exp_negative(fp_sub(row_max, data_buf(((idx_i * len_j + idx_j) * len_k + idx_k))));
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= STATE_ROW_SUM;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_ROW_SUM =>

          row_sum <= fp_add(row_sum, data_buf(((idx_i * len_j + idx_j) * len_k + idx_k)));
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= STATE_ROW_OUTPUT;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_ROW_OUTPUT =>

          data_out <= fp_div(data_buf(((idx_i * len_j + idx_j) * len_k + idx_k)), row_sum);
          if (idx_j = 0 and idx_k = 0) then
            data_out_i_enable <= '1';
          end if;
          if (idx_k = 0) then
            data_out_j_enable <= '1';
          end if;
          data_out_k_enable <= '1';
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= STATE_ROW_NEXT;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_ROW_NEXT =>

          if (idx_j + 1 = len_j) then
            idx_j <= 0;
            if (idx_i + 1 = len_i) then
              idx_i <= 0;
              state <= STATE_STARTER;
              ready <= '1';
            else
              idx_i <= idx_i + 1;
              state <= STATE_ROW_INIT;
            end if;
          else
            idx_j <= idx_j + 1;
            state <= STATE_ROW_INIT;
          end if;

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_tensor_softmax_architecture;
