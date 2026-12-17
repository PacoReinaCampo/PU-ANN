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

entity accelerator_vector_softmax is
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

    DATA_IN_ENABLE : in std_logic;

    DATA_ENABLE : out std_logic;

    DATA_OUT_ENABLE : out std_logic;

    -- DATA
    SIZE_IN  : in  std_logic_vector(CONTROL_SIZE-1 downto 0);
    DATA_IN  : in  std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_vector_softmax_architecture of accelerator_vector_softmax is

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
    INIT_STATE,
    MAX_STATE,
    EXP_STATE,
    SUM_STATE,
    OUTPUT_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_i : natural range 0 to MAX_DIM;
  signal idx_i : natural range 0 to MAX_DIM;
  signal count_data : natural range 0 to MAX_DIM;

  signal row_max : ann_word;
  signal row_sum : ann_word;
  signal data_buf : ann_buffer(0 to MAX_DIM-1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  ctrl_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      state <= STARTER_STATE;
      READY <= '0';
      DATA_ENABLE <= '0';
      DATA_OUT_ENABLE <= '0';
      DATA_OUT <= ZERO_DATA;
      idx_i <= 0;
      len_i <= 0;
      count_data <= 0;
    elsif rising_edge(CLK) then
      READY <= '0';
      DATA_ENABLE <= '0';
      DATA_OUT_ENABLE <= '0';
      case state is

        when STARTER_STATE =>
          if (START = '1') then
            len_i <= to_integer(unsigned(SIZE_IN));
            idx_i <= 0;
            if (to_integer(unsigned(SIZE_IN)) = 0) then
              READY <= '1';
            else
              count_data <= 0;
              DATA_ENABLE <= '1';
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if (count_data < len_i and DATA_IN_ENABLE = '1') then
            data_buf(count_data) <= DATA_IN;
            count_data <= count_data + 1;
            if (count_data + 1 < len_i) then
              DATA_ENABLE <= '1';
            end if;
          end if;
          if (count_data = len_i) then
            state <= INIT_STATE;
          end if;

        when INIT_STATE =>
          row_sum <= ZERO_DATA;
          row_max <= data_buf(0);
          state <= MAX_STATE;

        when MAX_STATE =>
          if (fp_less(row_max, data_buf(idx_i))) then
            row_max <= data_buf(idx_i);
          end if;
          if (idx_i + 1 = len_i) then
            idx_i <= 0;
            state <= EXP_STATE;
          else
            idx_i <= idx_i + 1;
          end if;

        when EXP_STATE =>
          data_buf(idx_i) <= exp_negative(fp_sub(row_max, data_buf(idx_i)));
          if (idx_i + 1 = len_i) then
            idx_i <= 0;
            state <= SUM_STATE;
          else
            idx_i <= idx_i + 1;
          end if;

        when SUM_STATE =>
          row_sum <= fp_add(row_sum, data_buf(idx_i));
          if (idx_i + 1 = len_i) then
            idx_i <= 0;
            state <= OUTPUT_STATE;
          else
            idx_i <= idx_i + 1;
          end if;

        when OUTPUT_STATE =>
          DATA_OUT <= fp_div(data_buf(idx_i), row_sum);
          DATA_OUT_ENABLE <= '1';
          if (idx_i + 1 = len_i) then
            idx_i <= 0;
            state <= STARTER_STATE;
            READY <= '1';
          else
            idx_i <= idx_i + 1;
          end if;

        when others => state <= STARTER_STATE;
      end case;
    end if;
  end process;

end architecture;
