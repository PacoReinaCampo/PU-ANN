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

use work.model_arithmetic_vhdl_pkg.all;
use work.model_ann_controller_vhdl_pkg.all;

entity model_trainer is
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

    X_IN_T_ENABLE : in std_logic;       -- for t in 0 to T-1
    X_IN_X_ENABLE : in std_logic;       -- for x in 0 to X-1

    X_OUT_T_ENABLE : out std_logic;     -- for t in 0 to T-1
    X_OUT_X_ENABLE : out std_logic;     -- for x in 0 to X-1

    H_IN_T_ENABLE : in std_logic;       -- for t in 0 to T-1
    H_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1

    H_OUT_T_ENABLE : out std_logic;     -- for t in 0 to T-1
    H_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    W_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    W_OUT_X_ENABLE : out std_logic;     -- for x in 0 to X-1

    B_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    -- DATA
    SIZE_T_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_X_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_L_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    X_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    H_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    W_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    B_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture model_trainer_architecture of model_trainer is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- dW = sum over t of dh[t,l]*x[t,x]. db = sum over t of dh[t,l].
  -- Use unit time steps and a zero initial derivative.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  constant MAX_DIM : positive := 2**CONTROL_SIZE-1;
  type controller_fsm is (
    STARTER_STATE,
    INPUT_STATE,
    DIFFERENCE_STATE,
    WEIGHT_START_STATE,
    WEIGHT_SUM_STATE,
    WEIGHT_STORE_STATE,
    BIAS_START_STATE,
    BIAS_SUM_STATE,
    BIAS_STORE_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_t : natural range 0 to MAX_DIM;
  signal len_x : natural range 0 to MAX_DIM;
  signal len_l : natural range 0 to MAX_DIM;
  signal idx_l : natural range 0 to MAX_DIM;
  signal idx_t : natural range 0 to MAX_DIM;
  signal idx_x : natural range 0 to MAX_DIM;
  signal count_x : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_x_1 : natural range 0 to MAX_DIM;
  signal count_h : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_h_1 : natural range 0 to MAX_DIM;

  signal acc_weight : ann_word;
  signal acc_bias : ann_word;
  signal x_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal h_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal delta_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  ctrl_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      state <= STARTER_STATE;
      READY <= '0';
      X_OUT_T_ENABLE <= '0';
      X_OUT_X_ENABLE <= '0';
      W_OUT_L_ENABLE <= '0';
      W_OUT_X_ENABLE <= '0';
      B_OUT_L_ENABLE <= '0';
      W_OUT <= ZERO_DATA;
      B_OUT <= ZERO_DATA;
      H_OUT_T_ENABLE <= '0';
      H_OUT_L_ENABLE <= '0';
      idx_l <= 0;
      idx_t <= 0;
      idx_x <= 0;
      len_t <= 0;
      len_x <= 0;
      len_l <= 0;
      count_x <= 0;
      pos_x_1 <= 0;
      count_h <= 0;
      pos_h_1 <= 0;
    elsif rising_edge(CLK) then
      READY <= '0';
      X_OUT_T_ENABLE <= '0';
      X_OUT_X_ENABLE <= '0';
      W_OUT_L_ENABLE <= '0';
      W_OUT_X_ENABLE <= '0';
      B_OUT_L_ENABLE <= '0';
      H_OUT_T_ENABLE <= '0';
      H_OUT_L_ENABLE <= '0';
      case state is

        when STARTER_STATE =>
          if (START = '1') then
            len_t <= to_integer(unsigned(SIZE_T_IN));
            len_x <= to_integer(unsigned(SIZE_X_IN));
            len_l <= to_integer(unsigned(SIZE_L_IN));
            idx_l <= 0;
            idx_t <= 0;
            idx_x <= 0;
            if (to_integer(unsigned(SIZE_T_IN)) = 0 or to_integer(unsigned(SIZE_X_IN)) = 0 or to_integer(unsigned(SIZE_L_IN)) = 0) then
              READY <= '1';
            else
              count_x <= 0;
              pos_x_1 <= 0;
              X_OUT_T_ENABLE <= '1';
              X_OUT_X_ENABLE <= '1';
              count_h <= 0;
              pos_h_1 <= 0;
              H_OUT_T_ENABLE <= '1';
              H_OUT_L_ENABLE <= '1';
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if (count_x < len_t*len_x and X_IN_X_ENABLE = '1' and (X_IN_T_ENABLE = '1' or pos_x_1 /= 0)) then
            x_buf(count_x) <= X_IN;
            count_x <= count_x + 1;
            if (count_x + 1 < len_t*len_x) then
              if (pos_x_1 + 1 = len_x) then
                X_OUT_T_ENABLE <= '1';
              end if;
              X_OUT_X_ENABLE <= '1';
            end if;
            if (pos_x_1 + 1 = len_x) then
              pos_x_1 <= 0;
            else
              pos_x_1 <= pos_x_1 + 1;
            end if;
          end if;
          if (count_h < len_t*len_l and H_IN_L_ENABLE = '1' and (H_IN_T_ENABLE = '1' or pos_h_1 /= 0)) then
            h_buf(count_h) <= H_IN;
            count_h <= count_h + 1;
            if (count_h + 1 < len_t*len_l) then
              if (pos_h_1 + 1 = len_l) then
                H_OUT_T_ENABLE <= '1';
              end if;
              H_OUT_L_ENABLE <= '1';
            end if;
            if (pos_h_1 + 1 = len_l) then
              pos_h_1 <= 0;
            else
              pos_h_1 <= pos_h_1 + 1;
            end if;
          end if;
          if (count_x = len_t*len_x and count_h = len_t*len_l) then
            state <= DIFFERENCE_STATE;
          end if;

        when DIFFERENCE_STATE =>
          if (idx_t = 0) then
            delta_buf((idx_t*len_l + idx_l)) <= ZERO_DATA;
          else
            delta_buf((idx_t*len_l + idx_l)) <= fp_sub(h_buf((idx_t*len_l + idx_l)), h_buf(((idx_t - 1)*len_l + idx_l)));
          end if;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_t + 1 = len_t) then
              idx_t <= 0;
              state <= WEIGHT_START_STATE;
            else
              idx_t <= idx_t + 1;
            end if;
          else
            idx_l <= idx_l + 1;
          end if;

        when WEIGHT_START_STATE =>
          acc_weight <= ZERO_DATA;
          state <= WEIGHT_SUM_STATE;

        when WEIGHT_SUM_STATE =>
          acc_weight <= fp_add(acc_weight, fp_mul(delta_buf((idx_t*len_l + idx_l)), x_buf((idx_t*len_x + idx_x))));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= WEIGHT_STORE_STATE;
          else
            idx_t <= idx_t + 1;
          end if;

        when WEIGHT_STORE_STATE =>
          W_OUT <= acc_weight;
          if (idx_x = 0) then
            W_OUT_L_ENABLE <= '1';
          end if;
          W_OUT_X_ENABLE <= '1';
          if (idx_x + 1 = len_x) then
            idx_x <= 0;
            if (idx_l + 1 = len_l) then
              idx_l <= 0;
              state <= BIAS_START_STATE;
            else
              idx_l <= idx_l + 1;
              state <= WEIGHT_START_STATE;
            end if;
          else
            idx_x <= idx_x + 1;
            state <= WEIGHT_START_STATE;
          end if;

        when BIAS_START_STATE =>
          acc_bias <= ZERO_DATA;
          state <= BIAS_SUM_STATE;

        when BIAS_SUM_STATE =>
          acc_bias <= fp_add(acc_bias, delta_buf((idx_t*len_l + idx_l)));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= BIAS_STORE_STATE;
          else
            idx_t <= idx_t + 1;
          end if;

        when BIAS_STORE_STATE =>
          B_OUT <= acc_bias;
          B_OUT_L_ENABLE <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STARTER_STATE;
            READY <= '1';
          else
            idx_l <= idx_l + 1;
            state <= BIAS_START_STATE;
          end if;

        when others => state <= STARTER_STATE;
      end case;
    end if;
  end process;

end architecture;
