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

entity accelerator_tensor_softmax is
  generic (
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
    );
  port (
    -- GLOBAL
    CLK : in std_logic;
    RST : in std_logic;

    -- CONTROL
    START : in  std_logic;
    READY : out std_logic;

    DATA_IN_I_ENABLE : in std_logic;
    DATA_IN_J_ENABLE : in std_logic;
    DATA_IN_K_ENABLE : in std_logic;

    DATA_I_ENABLE : out std_logic;
    DATA_J_ENABLE : out std_logic;
    DATA_K_ENABLE : out std_logic;

    DATA_OUT_I_ENABLE : out std_logic;
    DATA_OUT_J_ENABLE : out std_logic;
    DATA_OUT_K_ENABLE : out std_logic;

    -- DATA
    SIZE_I_IN : in  std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_J_IN : in  std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_K_IN : in  std_logic_vector(CONTROL_SIZE-1 downto 0);
    DATA_IN   : in  std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_OUT  : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_tensor_softmax_architecture of accelerator_tensor_softmax is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Softmax along the last axis. Subtract the row maximum before exponentiation.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  constant MAX_DIM : positive := 2**CONTROL_SIZE-1;
  type controller_fsm is (
    STARTER_STATE,
    INPUT_STATE,
    ROW_INIT_STATE,
    ROW_MAX_STATE,
    ROW_EXP_STATE,
    ROW_SUM_STATE,
    ROW_OUTPUT_STATE,
    ROW_NEXT_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_i : natural range 0 to MAX_DIM;
  signal len_j : natural range 0 to MAX_DIM;
  signal len_k : natural range 0 to MAX_DIM;
  signal idx_i : natural range 0 to MAX_DIM;
  signal idx_j : natural range 0 to MAX_DIM;
  signal idx_k : natural range 0 to MAX_DIM;
  signal count_data : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_data_1 : natural range 0 to MAX_DIM;
  signal pos_data_2 : natural range 0 to MAX_DIM;

  signal row_max : ann_word;
  signal row_sum : ann_word;
  signal data_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  ctrl_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      state <= STARTER_STATE;
      READY <= '0';
      DATA_I_ENABLE <= '0';
      DATA_J_ENABLE <= '0';
      DATA_K_ENABLE <= '0';
      DATA_OUT_I_ENABLE <= '0';
      DATA_OUT_J_ENABLE <= '0';
      DATA_OUT_K_ENABLE <= '0';
      DATA_OUT <= ZERO_DATA;
      idx_i <= 0;
      idx_j <= 0;
      idx_k <= 0;
      len_i <= 0;
      len_j <= 0;
      len_k <= 0;
      count_data <= 0;
      pos_data_1 <= 0;
      pos_data_2 <= 0;
    elsif rising_edge(CLK) then
      READY <= '0';
      DATA_I_ENABLE <= '0';
      DATA_J_ENABLE <= '0';
      DATA_K_ENABLE <= '0';
      DATA_OUT_I_ENABLE <= '0';
      DATA_OUT_J_ENABLE <= '0';
      DATA_OUT_K_ENABLE <= '0';
      case state is

        when STARTER_STATE =>
          if (START = '1') then
            len_i <= to_integer(unsigned(SIZE_I_IN));
            len_j <= to_integer(unsigned(SIZE_J_IN));
            len_k <= to_integer(unsigned(SIZE_K_IN));
            idx_i <= 0;
            idx_j <= 0;
            idx_k <= 0;
            if (to_integer(unsigned(SIZE_I_IN)) = 0 or to_integer(unsigned(SIZE_J_IN)) = 0 or to_integer(unsigned(SIZE_K_IN)) = 0) then
              READY <= '1';
            else
              count_data <= 0;
              pos_data_1 <= 0;
              pos_data_2 <= 0;
              DATA_I_ENABLE <= '1';
              DATA_J_ENABLE <= '1';
              DATA_K_ENABLE <= '1';
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if (count_data < len_i*len_j*len_k and DATA_IN_K_ENABLE = '1' and (DATA_IN_I_ENABLE = '1' or pos_data_1 /= 0 or pos_data_2 /= 0) and (DATA_IN_J_ENABLE = '1' or pos_data_2 /= 0)) then
            data_buf(count_data) <= DATA_IN;
            count_data <= count_data + 1;
            if (count_data + 1 < len_i*len_j*len_k) then
              if (pos_data_1 + 1 = len_j and pos_data_2 + 1 = len_k) then
                DATA_I_ENABLE <= '1';
              end if;
              if (pos_data_2 + 1 = len_k) then
                DATA_J_ENABLE <= '1';
              end if;
              DATA_K_ENABLE <= '1';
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
          if (count_data = len_i*len_j*len_k) then
            state <= ROW_INIT_STATE;
          end if;

        when ROW_INIT_STATE =>
          row_sum <= ZERO_DATA;
          row_max <= data_buf(((idx_i*len_j + idx_j)*len_k + 0));
          state <= ROW_MAX_STATE;

        when ROW_MAX_STATE =>
          if (fp_less(row_max, data_buf(((idx_i*len_j + idx_j)*len_k + idx_k)))) then
            row_max <= data_buf(((idx_i*len_j + idx_j)*len_k + idx_k));
          end if;
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= ROW_EXP_STATE;
          else
            idx_k <= idx_k + 1;
          end if;

        when ROW_EXP_STATE =>
          data_buf(((idx_i*len_j + idx_j)*len_k + idx_k)) <= exp_negative(fp_sub(row_max, data_buf(((idx_i*len_j + idx_j)*len_k + idx_k))));
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= ROW_SUM_STATE;
          else
            idx_k <= idx_k + 1;
          end if;

        when ROW_SUM_STATE =>
          row_sum <= fp_add(row_sum, data_buf(((idx_i*len_j + idx_j)*len_k + idx_k)));
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= ROW_OUTPUT_STATE;
          else
            idx_k <= idx_k + 1;
          end if;

        when ROW_OUTPUT_STATE =>
          DATA_OUT <= fp_div(data_buf(((idx_i*len_j + idx_j)*len_k + idx_k)), row_sum);
          if (idx_j = 0 and idx_k = 0) then
            DATA_OUT_I_ENABLE <= '1';
          end if;
          if (idx_k = 0) then
            DATA_OUT_J_ENABLE <= '1';
          end if;
          DATA_OUT_K_ENABLE <= '1';
          if (idx_k + 1 = len_k) then
            idx_k <= 0;
            state <= ROW_NEXT_STATE;
          else
            idx_k <= idx_k + 1;
          end if;

        when ROW_NEXT_STATE =>
          if (idx_j + 1 = len_j) then
            idx_j <= 0;
            if (idx_i + 1 = len_i) then
              idx_i <= 0;
              state <= STARTER_STATE;
              READY <= '1';
            else
              idx_i <= idx_i + 1;
              state <= ROW_INIT_STATE;
            end if;
          else
            idx_j <= idx_j + 1;
            state <= ROW_INIT_STATE;
          end if;

        when others => state <= STARTER_STATE;
      end case;
    end if;
  end process;

end architecture;
