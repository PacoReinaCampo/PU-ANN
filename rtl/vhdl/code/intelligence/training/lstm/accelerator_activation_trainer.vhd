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

entity accelerator_activation_trainer is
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

    X_IN_T_ENABLE : in std_logic;       -- for t in 0 to X-1
    X_IN_X_ENABLE : in std_logic;       -- for x in 0 to X-1

    X_OUT_T_ENABLE : out std_logic;     -- for t in 0 to X-1
    X_OUT_X_ENABLE : out std_logic;     -- for x in 0 to X-1

    R_IN_T_ENABLE : in std_logic;       -- for t in 0 to T-1
    R_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    R_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    R_OUT_T_ENABLE : out std_logic;     -- for t in 0 to T-1
    R_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    R_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    RHO_IN_T_ENABLE : in std_logic;     -- for t in 0 to T-1
    RHO_IN_I_ENABLE : in std_logic;     -- for i in 0 to R-1 (read heads flow)
    RHO_IN_M_ENABLE : in std_logic;     -- for m in 0 to M-1

    RHO_OUT_T_ENABLE : out std_logic;   -- for t in 0 to T-1
    RHO_OUT_I_ENABLE : out std_logic;   -- for i in 0 to R-1 (read heads flow)
    RHO_OUT_M_ENABLE : out std_logic;   -- for m in 0 to M-1

    XI_IN_T_ENABLE : in std_logic;      -- for t in 0 to T-1
    XI_IN_S_ENABLE : in std_logic;      -- for s in 0 to S-1

    XI_OUT_T_ENABLE : out std_logic;    -- for t in 0 to T-1
    XI_OUT_S_ENABLE : out std_logic;    -- for s in 0 to S-1

    H_IN_T_ENABLE : in std_logic;       -- for t in 0 to T-1
    H_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1

    H_OUT_T_ENABLE : out std_logic;     -- for t in 0 to T-1
    H_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    A_IN_T_ENABLE : in std_logic;       -- for t in 0 to T-1
    A_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1

    A_OUT_T_ENABLE : out std_logic;     -- for t in 0 to T-1
    A_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    I_IN_T_ENABLE : in std_logic;       -- for t in 0 to T-1
    I_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1

    I_OUT_T_ENABLE : out std_logic;     -- for t in 0 to T-1
    I_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    S_IN_T_ENABLE : in std_logic;       -- for t in 0 to T-1
    S_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1

    S_OUT_T_ENABLE : out std_logic;     -- for t in 0 to T-1
    S_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    W_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    W_OUT_X_ENABLE : out std_logic;     -- for x in 0 to X-1

    K_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    K_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    K_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    D_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    D_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    D_OUT_M_ENABLE : out std_logic;     -- for s in 0 to M-1

    U_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    U_OUT_P_ENABLE : out std_logic;     -- for p in 0 to L-1

    V_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    V_OUT_S_ENABLE : out std_logic;     -- for s in 0 to S-1

    B_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1

    -- DATA
    SIZE_T_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_X_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_W_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_L_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_R_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_S_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_M_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    X_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);
    R_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);
    RHO_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    XI_IN  : in std_logic_vector(DATA_SIZE-1 downto 0);
    H_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);

    A_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    I_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    S_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    W_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    D_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    K_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    U_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    V_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    B_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_activation_trainer_architecture of accelerator_activation_trainer is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Accumulate parameter gradients from the activation differences.
  -- Use unit time steps, zero initial derivative and the previous hidden state for dU.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  constant MAX_DIM : positive := 2**CONTROL_SIZE-1;
  type controller_fsm is (
    STARTER_STATE,
    INPUT_STATE,
    DERIVATIVE_DIFFERENCE_STATE,
    DERIVATIVE_GATE_STATE,
    WEIGHT_START_STATE,
    WEIGHT_SUM_STATE,
    WEIGHT_STORE_STATE,
    READ_START_STATE,
    READ_SUM_STATE,
    READ_STORE_STATE,
    INTERFACE_START_STATE,
    INTERFACE_SUM_STATE,
    INTERFACE_STORE_STATE,
    CONTEXT_START_STATE,
    CONTEXT_SUM_STATE,
    CONTEXT_STORE_STATE,
    BIAS_START_STATE,
    BIAS_SUM_STATE,
    BIAS_STORE_STATE,
    RECURRENT_START_STATE,
    RECURRENT_SUM_STATE,
    RECURRENT_STORE_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_t : natural range 0 to MAX_DIM;
  signal len_x : natural range 0 to MAX_DIM;
  signal len_w : natural range 0 to MAX_DIM;
  signal len_l : natural range 0 to MAX_DIM;
  signal len_r : natural range 0 to MAX_DIM;
  signal len_s : natural range 0 to MAX_DIM;
  signal len_m : natural range 0 to MAX_DIM;
  signal idx_i : natural range 0 to MAX_DIM;
  signal idx_k : natural range 0 to MAX_DIM;
  signal idx_l : natural range 0 to MAX_DIM;
  signal idx_m : natural range 0 to MAX_DIM;
  signal idx_p : natural range 0 to MAX_DIM;
  signal idx_s : natural range 0 to MAX_DIM;
  signal idx_t : natural range 0 to MAX_DIM;
  signal idx_x : natural range 0 to MAX_DIM;
  signal count_x : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_x_1 : natural range 0 to MAX_DIM;
  signal count_r : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_r_1 : natural range 0 to MAX_DIM;
  signal pos_r_2 : natural range 0 to MAX_DIM;
  signal count_rho : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_rho_1 : natural range 0 to MAX_DIM;
  signal pos_rho_2 : natural range 0 to MAX_DIM;
  signal count_xi : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_xi_1 : natural range 0 to MAX_DIM;
  signal count_h : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_h_1 : natural range 0 to MAX_DIM;
  signal count_a : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_a_1 : natural range 0 to MAX_DIM;
  signal count_i : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_i_1 : natural range 0 to MAX_DIM;
  signal count_s : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_s_1 : natural range 0 to MAX_DIM;

  signal change : ann_word;
  signal acc_weight : ann_word;
  signal acc_read : ann_word;
  signal acc_interface : ann_word;
  signal acc_context : ann_word;
  signal acc_bias : ann_word;
  signal acc_recurrent : ann_word;
  signal x_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal r_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal rho_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal xi_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal h_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal a_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal i_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal s_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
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
      R_OUT_T_ENABLE <= '0';
      R_OUT_I_ENABLE <= '0';
      R_OUT_K_ENABLE <= '0';
      RHO_OUT_T_ENABLE <= '0';
      RHO_OUT_I_ENABLE <= '0';
      RHO_OUT_M_ENABLE <= '0';
      XI_OUT_T_ENABLE <= '0';
      XI_OUT_S_ENABLE <= '0';
      H_OUT_T_ENABLE <= '0';
      H_OUT_L_ENABLE <= '0';
      A_OUT_T_ENABLE <= '0';
      A_OUT_L_ENABLE <= '0';
      I_OUT_T_ENABLE <= '0';
      I_OUT_L_ENABLE <= '0';
      S_OUT_T_ENABLE <= '0';
      S_OUT_L_ENABLE <= '0';
      W_OUT_L_ENABLE <= '0';
      W_OUT_X_ENABLE <= '0';
      K_OUT_L_ENABLE <= '0';
      K_OUT_I_ENABLE <= '0';
      K_OUT_K_ENABLE <= '0';
      D_OUT_L_ENABLE <= '0';
      D_OUT_I_ENABLE <= '0';
      D_OUT_M_ENABLE <= '0';
      U_OUT_L_ENABLE <= '0';
      U_OUT_P_ENABLE <= '0';
      V_OUT_L_ENABLE <= '0';
      V_OUT_S_ENABLE <= '0';
      B_OUT_L_ENABLE <= '0';
      W_OUT <= ZERO_DATA;
      D_OUT <= ZERO_DATA;
      K_OUT <= ZERO_DATA;
      U_OUT <= ZERO_DATA;
      V_OUT <= ZERO_DATA;
      B_OUT <= ZERO_DATA;
      idx_i <= 0;
      idx_k <= 0;
      idx_l <= 0;
      idx_m <= 0;
      idx_p <= 0;
      idx_s <= 0;
      idx_t <= 0;
      idx_x <= 0;
      len_t <= 0;
      len_x <= 0;
      len_w <= 0;
      len_l <= 0;
      len_r <= 0;
      len_s <= 0;
      len_m <= 0;
      count_x <= 0;
      pos_x_1 <= 0;
      count_r <= 0;
      pos_r_1 <= 0;
      pos_r_2 <= 0;
      count_rho <= 0;
      pos_rho_1 <= 0;
      pos_rho_2 <= 0;
      count_xi <= 0;
      pos_xi_1 <= 0;
      count_h <= 0;
      pos_h_1 <= 0;
      count_a <= 0;
      pos_a_1 <= 0;
      count_i <= 0;
      pos_i_1 <= 0;
      count_s <= 0;
      pos_s_1 <= 0;
    elsif rising_edge(CLK) then
      READY <= '0';
      X_OUT_T_ENABLE <= '0';
      X_OUT_X_ENABLE <= '0';
      R_OUT_T_ENABLE <= '0';
      R_OUT_I_ENABLE <= '0';
      R_OUT_K_ENABLE <= '0';
      RHO_OUT_T_ENABLE <= '0';
      RHO_OUT_I_ENABLE <= '0';
      RHO_OUT_M_ENABLE <= '0';
      XI_OUT_T_ENABLE <= '0';
      XI_OUT_S_ENABLE <= '0';
      H_OUT_T_ENABLE <= '0';
      H_OUT_L_ENABLE <= '0';
      A_OUT_T_ENABLE <= '0';
      A_OUT_L_ENABLE <= '0';
      I_OUT_T_ENABLE <= '0';
      I_OUT_L_ENABLE <= '0';
      S_OUT_T_ENABLE <= '0';
      S_OUT_L_ENABLE <= '0';
      W_OUT_L_ENABLE <= '0';
      W_OUT_X_ENABLE <= '0';
      K_OUT_L_ENABLE <= '0';
      K_OUT_I_ENABLE <= '0';
      K_OUT_K_ENABLE <= '0';
      D_OUT_L_ENABLE <= '0';
      D_OUT_I_ENABLE <= '0';
      D_OUT_M_ENABLE <= '0';
      U_OUT_L_ENABLE <= '0';
      U_OUT_P_ENABLE <= '0';
      V_OUT_L_ENABLE <= '0';
      V_OUT_S_ENABLE <= '0';
      B_OUT_L_ENABLE <= '0';
      case state is

        when STARTER_STATE =>
          if (START = '1') then
            len_t <= to_integer(unsigned(SIZE_T_IN));
            len_x <= to_integer(unsigned(SIZE_X_IN));
            len_w <= to_integer(unsigned(SIZE_W_IN));
            len_l <= to_integer(unsigned(SIZE_L_IN));
            len_r <= to_integer(unsigned(SIZE_R_IN));
            len_s <= to_integer(unsigned(SIZE_S_IN));
            len_m <= to_integer(unsigned(SIZE_M_IN));
            idx_i <= 0;
            idx_k <= 0;
            idx_l <= 0;
            idx_m <= 0;
            idx_p <= 0;
            idx_s <= 0;
            idx_t <= 0;
            idx_x <= 0;
            if (to_integer(unsigned(SIZE_T_IN)) = 0 or to_integer(unsigned(SIZE_X_IN)) = 0 or to_integer(unsigned(SIZE_W_IN)) = 0 or to_integer(unsigned(SIZE_L_IN)) = 0 or to_integer(unsigned(SIZE_R_IN)) = 0 or to_integer(unsigned(SIZE_S_IN)) = 0 or to_integer(unsigned(SIZE_M_IN)) = 0) then
              READY <= '1';
            else
              count_x <= 0;
              pos_x_1 <= 0;
              X_OUT_T_ENABLE <= '1';
              X_OUT_X_ENABLE <= '1';
              count_r <= 0;
              pos_r_1 <= 0;
              pos_r_2 <= 0;
              R_OUT_T_ENABLE <= '1';
              R_OUT_I_ENABLE <= '1';
              R_OUT_K_ENABLE <= '1';
              count_rho <= 0;
              pos_rho_1 <= 0;
              pos_rho_2 <= 0;
              RHO_OUT_T_ENABLE <= '1';
              RHO_OUT_I_ENABLE <= '1';
              RHO_OUT_M_ENABLE <= '1';
              count_xi <= 0;
              pos_xi_1 <= 0;
              XI_OUT_T_ENABLE <= '1';
              XI_OUT_S_ENABLE <= '1';
              count_h <= 0;
              pos_h_1 <= 0;
              H_OUT_T_ENABLE <= '1';
              H_OUT_L_ENABLE <= '1';
              count_a <= 0;
              pos_a_1 <= 0;
              A_OUT_T_ENABLE <= '1';
              A_OUT_L_ENABLE <= '1';
              count_i <= 0;
              pos_i_1 <= 0;
              I_OUT_T_ENABLE <= '1';
              I_OUT_L_ENABLE <= '1';
              count_s <= 0;
              pos_s_1 <= 0;
              S_OUT_T_ENABLE <= '1';
              S_OUT_L_ENABLE <= '1';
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
          if (count_r < len_t*len_r*len_w and R_IN_K_ENABLE = '1' and (R_IN_T_ENABLE = '1' or pos_r_1 /= 0 or pos_r_2 /= 0) and (R_IN_I_ENABLE = '1' or pos_r_2 /= 0)) then
            r_buf(count_r) <= R_IN;
            count_r <= count_r + 1;
            if (count_r + 1 < len_t*len_r*len_w) then
              if (pos_r_1 + 1 = len_r and pos_r_2 + 1 = len_w) then
                R_OUT_T_ENABLE <= '1';
              end if;
              if (pos_r_2 + 1 = len_w) then
                R_OUT_I_ENABLE <= '1';
              end if;
              R_OUT_K_ENABLE <= '1';
            end if;
            if (pos_r_2 + 1 = len_w) then
              pos_r_2 <= 0;
              if (pos_r_1 + 1 = len_r) then
                pos_r_1 <= 0;
              else
                pos_r_1 <= pos_r_1 + 1;
              end if;
            else
              pos_r_2 <= pos_r_2 + 1;
            end if;
          end if;
          if (count_rho < len_t*len_r*len_m and RHO_IN_M_ENABLE = '1' and (RHO_IN_T_ENABLE = '1' or pos_rho_1 /= 0 or pos_rho_2 /= 0) and (RHO_IN_I_ENABLE = '1' or pos_rho_2 /= 0)) then
            rho_buf(count_rho) <= RHO_IN;
            count_rho <= count_rho + 1;
            if (count_rho + 1 < len_t*len_r*len_m) then
              if (pos_rho_1 + 1 = len_r and pos_rho_2 + 1 = len_m) then
                RHO_OUT_T_ENABLE <= '1';
              end if;
              if (pos_rho_2 + 1 = len_m) then
                RHO_OUT_I_ENABLE <= '1';
              end if;
              RHO_OUT_M_ENABLE <= '1';
            end if;
            if (pos_rho_2 + 1 = len_m) then
              pos_rho_2 <= 0;
              if (pos_rho_1 + 1 = len_r) then
                pos_rho_1 <= 0;
              else
                pos_rho_1 <= pos_rho_1 + 1;
              end if;
            else
              pos_rho_2 <= pos_rho_2 + 1;
            end if;
          end if;
          if (count_xi < len_t*len_s and XI_IN_S_ENABLE = '1' and (XI_IN_T_ENABLE = '1' or pos_xi_1 /= 0)) then
            xi_buf(count_xi) <= XI_IN;
            count_xi <= count_xi + 1;
            if (count_xi + 1 < len_t*len_s) then
              if (pos_xi_1 + 1 = len_s) then
                XI_OUT_T_ENABLE <= '1';
              end if;
              XI_OUT_S_ENABLE <= '1';
            end if;
            if (pos_xi_1 + 1 = len_s) then
              pos_xi_1 <= 0;
            else
              pos_xi_1 <= pos_xi_1 + 1;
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
          if (count_a < len_t*len_l and A_IN_L_ENABLE = '1' and (A_IN_T_ENABLE = '1' or pos_a_1 /= 0)) then
            a_buf(count_a) <= A_IN;
            count_a <= count_a + 1;
            if (count_a + 1 < len_t*len_l) then
              if (pos_a_1 + 1 = len_l) then
                A_OUT_T_ENABLE <= '1';
              end if;
              A_OUT_L_ENABLE <= '1';
            end if;
            if (pos_a_1 + 1 = len_l) then
              pos_a_1 <= 0;
            else
              pos_a_1 <= pos_a_1 + 1;
            end if;
          end if;
          if (count_i < len_t*len_l and I_IN_L_ENABLE = '1' and (I_IN_T_ENABLE = '1' or pos_i_1 /= 0)) then
            i_buf(count_i) <= I_IN;
            count_i <= count_i + 1;
            if (count_i + 1 < len_t*len_l) then
              if (pos_i_1 + 1 = len_l) then
                I_OUT_T_ENABLE <= '1';
              end if;
              I_OUT_L_ENABLE <= '1';
            end if;
            if (pos_i_1 + 1 = len_l) then
              pos_i_1 <= 0;
            else
              pos_i_1 <= pos_i_1 + 1;
            end if;
          end if;
          if (count_s < len_t*len_l and S_IN_L_ENABLE = '1' and (S_IN_T_ENABLE = '1' or pos_s_1 /= 0)) then
            s_buf(count_s) <= S_IN;
            count_s <= count_s + 1;
            if (count_s + 1 < len_t*len_l) then
              if (pos_s_1 + 1 = len_l) then
                S_OUT_T_ENABLE <= '1';
              end if;
              S_OUT_L_ENABLE <= '1';
            end if;
            if (pos_s_1 + 1 = len_l) then
              pos_s_1 <= 0;
            else
              pos_s_1 <= pos_s_1 + 1;
            end if;
          end if;
          if (count_x = len_t*len_x and count_r = len_t*len_r*len_w and count_rho = len_t*len_r*len_m and count_xi = len_t*len_s and count_h = len_t*len_l and count_a = len_t*len_l and count_i = len_t*len_l and count_s = len_t*len_l) then
            state <= DERIVATIVE_DIFFERENCE_STATE;
          end if;

        when DERIVATIVE_DIFFERENCE_STATE =>
          if (idx_t = 0) then
            change <= ZERO_DATA;
          else
            change <= fp_sub(s_buf((idx_t*len_l + idx_l)), s_buf(((idx_t - 1)*len_l + idx_l)));
          end if;
          state <= DERIVATIVE_GATE_STATE;

        when DERIVATIVE_GATE_STATE =>
          if (idx_t = 0) then
            delta_buf((idx_t*len_l + idx_l)) <= ZERO_DATA;
          else
            delta_buf((idx_t*len_l + idx_l)) <= fp_mul(fp_mul(change, i_buf((idx_t*len_l + idx_l))), fp_sub(ONE_DATA, fp_mul(a_buf((idx_t*len_l + idx_l)), a_buf((idx_t*len_l + idx_l)))));
          end if;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_t + 1 = len_t) then
              idx_t <= 0;
              state <= WEIGHT_START_STATE;
            else
              idx_t <= idx_t + 1;
              state <= DERIVATIVE_DIFFERENCE_STATE;
            end if;
          else
            idx_l <= idx_l + 1;
            state <= DERIVATIVE_DIFFERENCE_STATE;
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
              state <= READ_START_STATE;
            else
              idx_l <= idx_l + 1;
              state <= WEIGHT_START_STATE;
            end if;
          else
            idx_x <= idx_x + 1;
            state <= WEIGHT_START_STATE;
          end if;

        when READ_START_STATE =>
          acc_read <= ZERO_DATA;
          state <= READ_SUM_STATE;

        when READ_SUM_STATE =>
          acc_read <= fp_add(acc_read, fp_mul(delta_buf((idx_t*len_l + idx_l)), r_buf(((idx_t*len_r + idx_i)*len_w + idx_k))));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= READ_STORE_STATE;
          else
            idx_t <= idx_t + 1;
          end if;

        when READ_STORE_STATE =>
          K_OUT <= acc_read;
          if (idx_i = 0 and idx_k = 0) then
            K_OUT_L_ENABLE <= '1';
          end if;
          if (idx_k = 0) then
            K_OUT_I_ENABLE <= '1';
          end if;
          K_OUT_K_ENABLE <= '1';
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              if (idx_l + 1 = len_l) then
                idx_l <= 0;
                state <= INTERFACE_START_STATE;
              else
                idx_l <= idx_l + 1;
                state <= READ_START_STATE;
              end if;
            else
              idx_i <= idx_i + 1;
              state <= READ_START_STATE;
            end if;
          else
            idx_k <= idx_k + 1;
            state <= READ_START_STATE;
          end if;

        when INTERFACE_START_STATE =>
          acc_interface <= ZERO_DATA;
          state <= INTERFACE_SUM_STATE;

        when INTERFACE_SUM_STATE =>
          acc_interface <= fp_add(acc_interface, fp_mul(delta_buf((idx_t*len_l + idx_l)), rho_buf(((idx_t*len_r + idx_i)*len_m + idx_m))));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= INTERFACE_STORE_STATE;
          else
            idx_t <= idx_t + 1;
          end if;

        when INTERFACE_STORE_STATE =>
          D_OUT <= acc_interface;
          if (idx_i = 0 and idx_m = 0) then
            D_OUT_L_ENABLE <= '1';
          end if;
          if (idx_m = 0) then
            D_OUT_I_ENABLE <= '1';
          end if;
          D_OUT_M_ENABLE <= '1';
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              if (idx_l + 1 = len_l) then
                idx_l <= 0;
                state <= CONTEXT_START_STATE;
              else
                idx_l <= idx_l + 1;
                state <= INTERFACE_START_STATE;
              end if;
            else
              idx_i <= idx_i + 1;
              state <= INTERFACE_START_STATE;
            end if;
          else
            idx_m <= idx_m + 1;
            state <= INTERFACE_START_STATE;
          end if;

        when CONTEXT_START_STATE =>
          acc_context <= ZERO_DATA;
          state <= CONTEXT_SUM_STATE;

        when CONTEXT_SUM_STATE =>
          acc_context <= fp_add(acc_context, fp_mul(delta_buf((idx_t*len_l + idx_l)), xi_buf((idx_t*len_s + idx_s))));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= CONTEXT_STORE_STATE;
          else
            idx_t <= idx_t + 1;
          end if;

        when CONTEXT_STORE_STATE =>
          V_OUT <= acc_context;
          if (idx_s = 0) then
            V_OUT_L_ENABLE <= '1';
          end if;
          V_OUT_S_ENABLE <= '1';
          if (idx_s + 1 = len_s) then
            idx_s <= 0;
            if (idx_l + 1 = len_l) then
              idx_l <= 0;
              state <= BIAS_START_STATE;
            else
              idx_l <= idx_l + 1;
              state <= CONTEXT_START_STATE;
            end if;
          else
            idx_s <= idx_s + 1;
            state <= CONTEXT_START_STATE;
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
            state <= RECURRENT_START_STATE;
          else
            idx_l <= idx_l + 1;
            state <= BIAS_START_STATE;
          end if;

        when RECURRENT_START_STATE =>
          acc_recurrent <= ZERO_DATA;
          state <= RECURRENT_SUM_STATE;

        when RECURRENT_SUM_STATE =>
          if (idx_t > 0) then
            acc_recurrent <= fp_add(acc_recurrent, fp_mul(delta_buf((idx_t*len_l + idx_l)), h_buf(((idx_t - 1)*len_l + idx_p))));
          end if;
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= RECURRENT_STORE_STATE;
          else
            idx_t <= idx_t + 1;
          end if;

        when RECURRENT_STORE_STATE =>
          U_OUT <= acc_recurrent;
          if (idx_p = 0) then
            U_OUT_L_ENABLE <= '1';
          end if;
          U_OUT_P_ENABLE <= '1';
          if (idx_p + 1 = len_l) then
            idx_p <= 0;
            if (idx_l + 1 = len_l) then
              idx_l <= 0;
              state <= STARTER_STATE;
              READY <= '1';
            else
              idx_l <= idx_l + 1;
              state <= RECURRENT_START_STATE;
            end if;
          else
            idx_p <= idx_p + 1;
            state <= RECURRENT_START_STATE;
          end if;

        when others => state <= STARTER_STATE;
      end case;
    end if;
  end process;

end architecture;
