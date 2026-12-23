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

-- Sequence the input and result transfers for tensor inverse.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_tensor_inverse is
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
end entity accelerator_tensor_inverse;

-- Buffer incoming samples and sequence computation and result transfers.

architecture accelerator_tensor_inverse_architecture of accelerator_tensor_inverse is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Gauss-Jordan elimination with partial pivoting on the last two axes.
  -- Return zeros for a singular slice. Empty or non-square inputs finish without data.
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
    STATE_IDENTITY,
    STATE_START_PIVOT,
    STATE_FIND_PIVOT,
    STATE_EXCHANGE,
    STATE_PIVOT,
    STATE_NORMALIZE,
    STATE_ELIMINATE_LOAD,
    STATE_ELIMINATE_SUBTRACT,
    STATE_ELIMINATE_NEXT,
    STATE_NEXT_COLUMN,
    STATE_OUTPUT,
    STATE_NEXT_SLICE
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state      : controller_fsm_t;
  signal len_i      : natural range 0 to MAX_DIM;
  signal len_j      : natural range 0 to MAX_DIM;
  signal len_k      : natural range 0 to MAX_DIM;
  signal idx_h      : natural range 0 to MAX_DIM;
  signal idx_i      : natural range 0 to MAX_DIM;
  signal idx_j      : natural range 0 to MAX_DIM;
  signal idx_k      : natural range 0 to MAX_DIM;
  signal idx_p      : natural range 0 to MAX_DIM;
  signal count_data : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_data_1 : natural range 0 to MAX_DIM;
  signal pos_data_2 : natural range 0 to MAX_DIM;

  -- Pivot and matrix workspace for row elimination.
  signal pivot_value : ann_word_t;
  signal factor      : ann_word_t;
  signal singular    : std_logic;
  signal data_buf    : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);
  signal inv_buf     : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);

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
      idx_h             <= 0;
      idx_i             <= 0;
      idx_j             <= 0;
      idx_k             <= 0;
      idx_p             <= 0;
      singular          <= '0';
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
            idx_h <= 0;
            idx_i <= 0;
            idx_j <= 0;
            idx_k <= 0;
            idx_p <= 0;
            if (to_integer(unsigned(size_i_in)) = 0 or to_integer(unsigned(size_j_in)) = 0 or to_integer(unsigned(size_k_in)) = 0 or to_integer(unsigned(size_j_in)) /= to_integer(unsigned(size_k_in))) then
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
            state <= STATE_IDENTITY;
          end if;

        when STATE_IDENTITY =>

          if (idx_j = idx_k) then
            inv_buf(((idx_i * len_j + idx_j) * len_k + idx_k)) <= ONE_DATA;
          else
            inv_buf(((idx_i * len_j + idx_j) * len_k + idx_k)) <= ZERO_DATA;
          end if;
          singular <= '0';
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            if (idx_j + 1 = len_k) then
              idx_j <= 0;
              state <= STATE_START_PIVOT;
            else
              idx_j <= idx_j + 1;
            end if;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_START_PIVOT =>

          idx_p <= idx_h;
          state <= STATE_FIND_PIVOT;

        when STATE_FIND_PIVOT =>

          -- Select the largest absolute pivot in the remaining rows.
          if (unsigned(data_buf(((idx_i * len_j + idx_j) * len_k + idx_h))(62 downto 0)) > unsigned(data_buf(((idx_i * len_j + idx_p) * len_k + idx_h))(62 downto 0)) and idx_j >= idx_h) then
            idx_p <= idx_j;
          end if;
          if (idx_j + 1 = len_k) then
            idx_j <= 0;
            state <= STATE_EXCHANGE;
          else
            idx_j <= idx_j + 1;
          end if;

        when STATE_EXCHANGE =>

          if (idx_p /= idx_h) then
            data_buf(((idx_i * len_j + idx_p) * len_k + idx_k)) <= data_buf(((idx_i * len_j + idx_h) * len_k + idx_k));
            data_buf(((idx_i * len_j + idx_h) * len_k + idx_k)) <= data_buf(((idx_i * len_j + idx_p) * len_k + idx_k));
            inv_buf(((idx_i * len_j + idx_p) * len_k + idx_k))  <= inv_buf(((idx_i * len_j + idx_h) * len_k + idx_k));
            inv_buf(((idx_i * len_j + idx_h) * len_k + idx_k))  <= inv_buf(((idx_i * len_j + idx_p) * len_k + idx_k));
          end if;
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= STATE_PIVOT;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_PIVOT =>

          pivot_value <= data_buf(((idx_i * len_j + idx_h) * len_k + idx_h));
          if (data_buf(((idx_i * len_j + idx_h) * len_k + idx_h)) = ZERO_DATA) then
            singular <= '1';
          end if;
          state <= STATE_NORMALIZE;

        when STATE_NORMALIZE =>

          data_buf(((idx_i * len_j + idx_h) * len_k + idx_k)) <= fp_div(data_buf(((idx_i * len_j + idx_h) * len_k + idx_k)), pivot_value);
          inv_buf(((idx_i * len_j + idx_h) * len_k + idx_k))  <= fp_div(inv_buf(((idx_i * len_j + idx_h) * len_k + idx_k)), pivot_value);
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= STATE_ELIMINATE_LOAD;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_ELIMINATE_LOAD =>

          factor <= data_buf(((idx_i * len_j + idx_j) * len_k + idx_h));
          state  <= STATE_ELIMINATE_SUBTRACT;

        when STATE_ELIMINATE_SUBTRACT =>

          if (idx_j /= idx_h) then
            data_buf(((idx_i * len_j + idx_j) * len_k + idx_k)) <= fp_sub(data_buf(((idx_i * len_j + idx_j) * len_k + idx_k)), fp_mul(factor, data_buf(((idx_i * len_j + idx_h) * len_k + idx_k))));
            inv_buf(((idx_i * len_j + idx_j) * len_k + idx_k))  <= fp_sub(inv_buf(((idx_i * len_j + idx_j) * len_k + idx_k)), fp_mul(factor, inv_buf(((idx_i * len_j + idx_h) * len_k + idx_k))));
          end if;
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= STATE_ELIMINATE_NEXT;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_ELIMINATE_NEXT =>

          if (idx_j + 1 = len_k) then
            idx_j <= 0;
            state <= STATE_NEXT_COLUMN;
          else
            idx_j <= idx_j + 1;
            state <= STATE_ELIMINATE_LOAD;
          end if;

        when STATE_NEXT_COLUMN =>

          if (idx_h + 1 = len_k) then
            idx_h <= 0;
            state <= STATE_OUTPUT;
          else
            idx_h <= idx_h + 1;
            state <= STATE_START_PIVOT;
          end if;

        when STATE_OUTPUT =>

          if (singular = '1') then
            data_out <= ZERO_DATA;
          else
            data_out <= inv_buf(((idx_i * len_j + idx_j) * len_k + idx_k));
          end if;
          if (idx_j = 0 and idx_k = 0) then
            data_out_i_enable <= '1';
          end if;
          if (idx_k = 0) then
            data_out_j_enable <= '1';
          end if;
          data_out_k_enable <= '1';
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            if (idx_j + 1 = len_k) then
              idx_j <= 0;
              state <= STATE_NEXT_SLICE;
            else
              idx_j <= idx_j + 1;
            end if;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_NEXT_SLICE =>

          if (idx_i + 1 = len_i) then
            idx_i <= 0;
            state <= STATE_STARTER;
            ready <= '1';
          else
            idx_i <= idx_i + 1;
            state <= STATE_IDENTITY;
          end if;

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_tensor_inverse_architecture;
