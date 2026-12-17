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

entity accelerator_lstm is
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

    W_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    W_IN_X_ENABLE : in std_logic;       -- for x in 0 to X-1

    W_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    W_OUT_X_ENABLE : out std_logic;     -- for x in 0 to X-1

    K_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    K_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    K_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    K_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    K_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    K_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    D_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    D_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    D_IN_M_ENABLE : in std_logic;       -- for m in 0 to M-1

    D_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    D_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    D_OUT_M_ENABLE : out std_logic;     -- for m in 0 to M-1

    U_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    U_IN_P_ENABLE : in std_logic;       -- for p in 0 to L-1

    U_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    U_OUT_P_ENABLE : out std_logic;     -- for p in 0 to L-1

    V_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    V_IN_S_ENABLE : in std_logic;       -- for s in 0 to S-1

    V_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    V_OUT_S_ENABLE : out std_logic;     -- for s in 0 to S-1

    B_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    B_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    X_IN_ENABLE : in std_logic;         -- for x in 0 to X-1

    X_OUT_ENABLE : out std_logic;       -- for x in 0 to X-1

    R_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    R_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    R_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    R_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    RHO_IN_I_ENABLE : in std_logic;     -- for i in 0 to R-1 (read heads flow)
    RHO_IN_M_ENABLE : in std_logic;     -- for m in 0 to M-1

    RHO_OUT_I_ENABLE : out std_logic;   -- for i in 0 to R-1 (read heads flow)
    RHO_OUT_M_ENABLE : out std_logic;   -- for m in 0 to M-1

    XI_IN_ENABLE : in std_logic;        -- for s in 0 to S-1

    XI_OUT_ENABLE : out std_logic;      -- for s in 0 to S-1

    H_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    H_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    -- DATA
    SIZE_X_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_W_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_L_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_R_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_S_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_M_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    W_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    D_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    K_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    U_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    V_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    X_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);
    R_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);
    RHO_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    XI_IN  : in std_logic_vector(DATA_SIZE-1 downto 0);
    H_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);

    W_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    D_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    K_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    U_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    V_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    B_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    H_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_lstm_architecture of accelerator_lstm is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Accumulate input, read, interface and recurrent contributions for each neuron.
  -- Causal convolution over leading axes, with zero padding and a sum over channels.
  -- The four gates share the supplied weights. Retain the cell until reset or a size change.
  -- H_OUT_ENABLE qualifies the new hidden state.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  constant MAX_DIM : positive := 2**CONTROL_SIZE-1;
  type controller_fsm is (
    STARTER_STATE,
    INPUT_STATE,
    NEURON_BIAS_STATE,
    NEURON_INPUT_STATE,
    NEURON_READ_STATE,
    NEURON_RHO_STATE,
    NEURON_XI_STATE,
    NEURON_RECURRENT_STATE,
    NEURON_GATES_STATE,
    NEURON_CELL_STATE,
    NEURON_RESULT_STATE,
    COMMIT_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_x : natural range 0 to MAX_DIM;
  signal len_w : natural range 0 to MAX_DIM;
  signal len_l : natural range 0 to MAX_DIM;
  signal len_r : natural range 0 to MAX_DIM;
  signal len_s : natural range 0 to MAX_DIM;
  signal len_m : natural range 0 to MAX_DIM;
  signal idx_g : natural range 0 to MAX_DIM;
  signal idx_i : natural range 0 to MAX_DIM;
  signal idx_j : natural range 0 to MAX_DIM;
  signal idx_l : natural range 0 to MAX_DIM;
  signal idx_m : natural range 0 to MAX_DIM;
  signal idx_p : natural range 0 to MAX_DIM;
  signal idx_s : natural range 0 to MAX_DIM;
  signal idx_w : natural range 0 to MAX_DIM;
  signal idx_x : natural range 0 to MAX_DIM;
  signal count_w : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_w_1 : natural range 0 to MAX_DIM;
  signal count_k : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_k_1 : natural range 0 to MAX_DIM;
  signal pos_k_2 : natural range 0 to MAX_DIM;
  signal count_d : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_d_1 : natural range 0 to MAX_DIM;
  signal pos_d_2 : natural range 0 to MAX_DIM;
  signal count_u : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_u_1 : natural range 0 to MAX_DIM;
  signal count_v : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_v_1 : natural range 0 to MAX_DIM;
  signal count_b : natural range 0 to MAX_DIM;
  signal count_x : natural range 0 to MAX_DIM;
  signal count_r : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_r_1 : natural range 0 to MAX_DIM;
  signal count_rho : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_rho_1 : natural range 0 to MAX_DIM;
  signal count_xi : natural range 0 to MAX_DIM;
  signal count_h : natural range 0 to MAX_DIM;

  signal activation : ann_word;
  signal previous : ann_word;
  signal gate : ann_word;
  signal candidate : ann_word;
  signal initialized : std_logic;
  signal w_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal k_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal d_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal u_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal v_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal b_buf : ann_buffer(0 to MAX_DIM-1);
  signal x_buf : ann_buffer(0 to MAX_DIM-1);
  signal r_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal rho_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal xi_buf : ann_buffer(0 to MAX_DIM-1);
  signal h_buf : ann_buffer(0 to MAX_DIM-1);
  signal cell_buf : ann_buffer(0 to MAX_DIM-1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  ctrl_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      state <= STARTER_STATE;
      READY <= '0';
      W_OUT_L_ENABLE <= '0';
      W_OUT_X_ENABLE <= '0';
      K_OUT_I_ENABLE <= '0';
      K_OUT_L_ENABLE <= '0';
      K_OUT_K_ENABLE <= '0';
      D_OUT_I_ENABLE <= '0';
      D_OUT_L_ENABLE <= '0';
      D_OUT_M_ENABLE <= '0';
      U_OUT_L_ENABLE <= '0';
      U_OUT_P_ENABLE <= '0';
      V_OUT_L_ENABLE <= '0';
      V_OUT_S_ENABLE <= '0';
      B_OUT_ENABLE <= '0';
      X_OUT_ENABLE <= '0';
      R_OUT_I_ENABLE <= '0';
      R_OUT_K_ENABLE <= '0';
      RHO_OUT_I_ENABLE <= '0';
      RHO_OUT_M_ENABLE <= '0';
      XI_OUT_ENABLE <= '0';
      H_OUT_ENABLE <= '0';
      W_OUT <= ZERO_DATA;
      D_OUT <= ZERO_DATA;
      K_OUT <= ZERO_DATA;
      U_OUT <= ZERO_DATA;
      V_OUT <= ZERO_DATA;
      B_OUT <= ZERO_DATA;
      H_OUT <= ZERO_DATA;
      idx_g <= 0;
      idx_i <= 0;
      idx_j <= 0;
      idx_l <= 0;
      idx_m <= 0;
      idx_p <= 0;
      idx_s <= 0;
      idx_w <= 0;
      idx_x <= 0;
      initialized <= '0';
      len_x <= 0;
      len_w <= 0;
      len_l <= 0;
      len_r <= 0;
      len_s <= 0;
      len_m <= 0;
      count_w <= 0;
      pos_w_1 <= 0;
      count_k <= 0;
      pos_k_1 <= 0;
      pos_k_2 <= 0;
      count_d <= 0;
      pos_d_1 <= 0;
      pos_d_2 <= 0;
      count_u <= 0;
      pos_u_1 <= 0;
      count_v <= 0;
      pos_v_1 <= 0;
      count_b <= 0;
      count_x <= 0;
      count_r <= 0;
      pos_r_1 <= 0;
      count_rho <= 0;
      pos_rho_1 <= 0;
      count_xi <= 0;
      count_h <= 0;
    elsif rising_edge(CLK) then
      READY <= '0';
      W_OUT_L_ENABLE <= '0';
      W_OUT_X_ENABLE <= '0';
      K_OUT_I_ENABLE <= '0';
      K_OUT_L_ENABLE <= '0';
      K_OUT_K_ENABLE <= '0';
      D_OUT_I_ENABLE <= '0';
      D_OUT_L_ENABLE <= '0';
      D_OUT_M_ENABLE <= '0';
      U_OUT_L_ENABLE <= '0';
      U_OUT_P_ENABLE <= '0';
      V_OUT_L_ENABLE <= '0';
      V_OUT_S_ENABLE <= '0';
      B_OUT_ENABLE <= '0';
      X_OUT_ENABLE <= '0';
      R_OUT_I_ENABLE <= '0';
      R_OUT_K_ENABLE <= '0';
      RHO_OUT_I_ENABLE <= '0';
      RHO_OUT_M_ENABLE <= '0';
      XI_OUT_ENABLE <= '0';
      H_OUT_ENABLE <= '0';
      case state is

        when STARTER_STATE =>
          if (START = '1') then
            len_x <= to_integer(unsigned(SIZE_X_IN));
            len_w <= to_integer(unsigned(SIZE_W_IN));
            len_l <= to_integer(unsigned(SIZE_L_IN));
            len_r <= to_integer(unsigned(SIZE_R_IN));
            len_s <= to_integer(unsigned(SIZE_S_IN));
            len_m <= to_integer(unsigned(SIZE_M_IN));
            idx_g <= 0;
            idx_i <= 0;
            idx_j <= 0;
            idx_l <= 0;
            idx_m <= 0;
            idx_p <= 0;
            idx_s <= 0;
            idx_w <= 0;
            idx_x <= 0;
            if (len_x /= to_integer(unsigned(SIZE_X_IN)) or len_w /= to_integer(unsigned(SIZE_W_IN)) or len_l /= to_integer(unsigned(SIZE_L_IN)) or len_r /= to_integer(unsigned(SIZE_R_IN)) or len_s /= to_integer(unsigned(SIZE_S_IN)) or len_m /= to_integer(unsigned(SIZE_M_IN))) then
              initialized <= '0';
            end if;
            if (to_integer(unsigned(SIZE_X_IN)) = 0 or to_integer(unsigned(SIZE_W_IN)) = 0 or to_integer(unsigned(SIZE_L_IN)) = 0 or to_integer(unsigned(SIZE_R_IN)) = 0 or to_integer(unsigned(SIZE_S_IN)) = 0 or to_integer(unsigned(SIZE_M_IN)) = 0) then
              READY <= '1';
            else
              count_w <= 0;
              pos_w_1 <= 0;
              W_OUT_L_ENABLE <= '1';
              W_OUT_X_ENABLE <= '1';
              count_k <= 0;
              pos_k_1 <= 0;
              pos_k_2 <= 0;
              K_OUT_I_ENABLE <= '1';
              K_OUT_L_ENABLE <= '1';
              K_OUT_K_ENABLE <= '1';
              count_d <= 0;
              pos_d_1 <= 0;
              pos_d_2 <= 0;
              D_OUT_I_ENABLE <= '1';
              D_OUT_L_ENABLE <= '1';
              D_OUT_M_ENABLE <= '1';
              count_u <= 0;
              pos_u_1 <= 0;
              U_OUT_L_ENABLE <= '1';
              U_OUT_P_ENABLE <= '1';
              count_v <= 0;
              pos_v_1 <= 0;
              V_OUT_L_ENABLE <= '1';
              V_OUT_S_ENABLE <= '1';
              count_b <= 0;
              B_OUT_ENABLE <= '1';
              count_x <= 0;
              X_OUT_ENABLE <= '1';
              count_r <= 0;
              pos_r_1 <= 0;
              R_OUT_I_ENABLE <= '1';
              R_OUT_K_ENABLE <= '1';
              count_rho <= 0;
              pos_rho_1 <= 0;
              RHO_OUT_I_ENABLE <= '1';
              RHO_OUT_M_ENABLE <= '1';
              count_xi <= 0;
              XI_OUT_ENABLE <= '1';
              count_h <= 0;
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if (count_w < len_l*len_x and W_IN_X_ENABLE = '1' and (W_IN_L_ENABLE = '1' or pos_w_1 /= 0)) then
            W_OUT <= W_IN;
            w_buf(count_w) <= W_IN;
            count_w <= count_w + 1;
            if (count_w + 1 < len_l*len_x) then
              if (pos_w_1 + 1 = len_x) then
                W_OUT_L_ENABLE <= '1';
              end if;
              W_OUT_X_ENABLE <= '1';
            end if;
            if (pos_w_1 + 1 = len_x) then
              pos_w_1 <= 0;
            else
              pos_w_1 <= pos_w_1 + 1;
            end if;
          end if;
          if (count_k < len_r*len_l*len_w and K_IN_K_ENABLE = '1' and (K_IN_I_ENABLE = '1' or pos_k_1 /= 0 or pos_k_2 /= 0) and (K_IN_L_ENABLE = '1' or pos_k_2 /= 0)) then
            K_OUT <= K_IN;
            k_buf(count_k) <= K_IN;
            count_k <= count_k + 1;
            if (count_k + 1 < len_r*len_l*len_w) then
              if (pos_k_1 + 1 = len_l and pos_k_2 + 1 = len_w) then
                K_OUT_I_ENABLE <= '1';
              end if;
              if (pos_k_2 + 1 = len_w) then
                K_OUT_L_ENABLE <= '1';
              end if;
              K_OUT_K_ENABLE <= '1';
            end if;
            if (pos_k_2 + 1 = len_w) then
              pos_k_2 <= 0;
              if (pos_k_1 + 1 = len_l) then
                pos_k_1 <= 0;
              else
                pos_k_1 <= pos_k_1 + 1;
              end if;
            else
              pos_k_2 <= pos_k_2 + 1;
            end if;
          end if;
          if (count_d < len_r*len_l*len_m and D_IN_M_ENABLE = '1' and (D_IN_I_ENABLE = '1' or pos_d_1 /= 0 or pos_d_2 /= 0) and (D_IN_L_ENABLE = '1' or pos_d_2 /= 0)) then
            D_OUT <= D_IN;
            d_buf(count_d) <= D_IN;
            count_d <= count_d + 1;
            if (count_d + 1 < len_r*len_l*len_m) then
              if (pos_d_1 + 1 = len_l and pos_d_2 + 1 = len_m) then
                D_OUT_I_ENABLE <= '1';
              end if;
              if (pos_d_2 + 1 = len_m) then
                D_OUT_L_ENABLE <= '1';
              end if;
              D_OUT_M_ENABLE <= '1';
            end if;
            if (pos_d_2 + 1 = len_m) then
              pos_d_2 <= 0;
              if (pos_d_1 + 1 = len_l) then
                pos_d_1 <= 0;
              else
                pos_d_1 <= pos_d_1 + 1;
              end if;
            else
              pos_d_2 <= pos_d_2 + 1;
            end if;
          end if;
          if (count_u < len_l*len_l and U_IN_P_ENABLE = '1' and (U_IN_L_ENABLE = '1' or pos_u_1 /= 0)) then
            U_OUT <= U_IN;
            u_buf(count_u) <= U_IN;
            count_u <= count_u + 1;
            if (count_u + 1 < len_l*len_l) then
              if (pos_u_1 + 1 = len_l) then
                U_OUT_L_ENABLE <= '1';
              end if;
              U_OUT_P_ENABLE <= '1';
            end if;
            if (pos_u_1 + 1 = len_l) then
              pos_u_1 <= 0;
            else
              pos_u_1 <= pos_u_1 + 1;
            end if;
          end if;
          if (count_v < len_l*len_s and V_IN_S_ENABLE = '1' and (V_IN_L_ENABLE = '1' or pos_v_1 /= 0)) then
            V_OUT <= V_IN;
            v_buf(count_v) <= V_IN;
            count_v <= count_v + 1;
            if (count_v + 1 < len_l*len_s) then
              if (pos_v_1 + 1 = len_s) then
                V_OUT_L_ENABLE <= '1';
              end if;
              V_OUT_S_ENABLE <= '1';
            end if;
            if (pos_v_1 + 1 = len_s) then
              pos_v_1 <= 0;
            else
              pos_v_1 <= pos_v_1 + 1;
            end if;
          end if;
          if (count_b < len_l and B_IN_ENABLE = '1') then
            B_OUT <= B_IN;
            b_buf(count_b) <= B_IN;
            count_b <= count_b + 1;
            if (count_b + 1 < len_l) then
              B_OUT_ENABLE <= '1';
            end if;
          end if;
          if (count_x < len_x and X_IN_ENABLE = '1') then
            x_buf(count_x) <= X_IN;
            count_x <= count_x + 1;
            if (count_x + 1 < len_x) then
              X_OUT_ENABLE <= '1';
            end if;
          end if;
          if (count_r < len_r*len_w and R_IN_K_ENABLE = '1' and (R_IN_I_ENABLE = '1' or pos_r_1 /= 0)) then
            r_buf(count_r) <= R_IN;
            count_r <= count_r + 1;
            if (count_r + 1 < len_r*len_w) then
              if (pos_r_1 + 1 = len_w) then
                R_OUT_I_ENABLE <= '1';
              end if;
              R_OUT_K_ENABLE <= '1';
            end if;
            if (pos_r_1 + 1 = len_w) then
              pos_r_1 <= 0;
            else
              pos_r_1 <= pos_r_1 + 1;
            end if;
          end if;
          if (count_rho < len_r*len_m and RHO_IN_M_ENABLE = '1' and (RHO_IN_I_ENABLE = '1' or pos_rho_1 /= 0)) then
            rho_buf(count_rho) <= RHO_IN;
            count_rho <= count_rho + 1;
            if (count_rho + 1 < len_r*len_m) then
              if (pos_rho_1 + 1 = len_m) then
                RHO_OUT_I_ENABLE <= '1';
              end if;
              RHO_OUT_M_ENABLE <= '1';
            end if;
            if (pos_rho_1 + 1 = len_m) then
              pos_rho_1 <= 0;
            else
              pos_rho_1 <= pos_rho_1 + 1;
            end if;
          end if;
          if (count_xi < len_s and XI_IN_ENABLE = '1') then
            xi_buf(count_xi) <= XI_IN;
            count_xi <= count_xi + 1;
            if (count_xi + 1 < len_s) then
              XI_OUT_ENABLE <= '1';
            end if;
          end if;
          if (count_h < len_l and H_IN_ENABLE = '1') then
            h_buf(count_h) <= H_IN;
            count_h <= count_h + 1;
          end if;
          if (count_w = len_l*len_x and count_k = len_r*len_l*len_w and count_d = len_r*len_l*len_m and count_u = len_l*len_l and count_v = len_l*len_s and count_b = len_l and count_x = len_x and count_r = len_r*len_w and count_rho = len_r*len_m and count_xi = len_s and count_h = len_l) then
            state <= NEURON_BIAS_STATE;
          end if;

        when NEURON_BIAS_STATE =>
          activation <= b_buf(idx_l);
          state <= NEURON_INPUT_STATE;

        when NEURON_INPUT_STATE =>
          if (idx_j <= idx_l and idx_l - idx_j < len_x) then
            activation <= fp_add(activation, fp_mul(w_buf((idx_j*len_x + idx_x)), x_buf(idx_l - idx_j)));
          end if;
          if (idx_x + 1 = len_x) then
            idx_x <= 0;
            if (idx_j + 1 = len_l) then
              idx_j <= 0;
              state <= NEURON_READ_STATE;
            else
              idx_j <= idx_j + 1;
            end if;
          else
            idx_x <= idx_x + 1;
          end if;

        when NEURON_READ_STATE =>
          if (idx_g <= idx_i and idx_j <= idx_l and idx_l - idx_j < len_w) then
            activation <= fp_add(activation, fp_mul(k_buf(((idx_g*len_l + idx_j)*len_w + idx_w)), r_buf(((idx_i - idx_g)*len_w + idx_l - idx_j))));
          end if;
          if (idx_w + 1 = len_w) then
            idx_w <= 0;
            if (idx_j + 1 = len_l) then
              idx_j <= 0;
              if (idx_g + 1 = len_r) then
                idx_g <= 0;
                if (idx_i + 1 = len_r) then
                  idx_i <= 0;
                  state <= NEURON_RHO_STATE;
                else
                  idx_i <= idx_i + 1;
                end if;
              else
                idx_g <= idx_g + 1;
              end if;
            else
              idx_j <= idx_j + 1;
            end if;
          else
            idx_w <= idx_w + 1;
          end if;

        when NEURON_RHO_STATE =>
          if (idx_g <= idx_i and idx_j <= idx_l and idx_l - idx_j < len_m) then
            activation <= fp_add(activation, fp_mul(d_buf(((idx_g*len_l + idx_j)*len_m + idx_m)), rho_buf(((idx_i - idx_g)*len_m + idx_l - idx_j))));
          end if;
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_j + 1 = len_l) then
              idx_j <= 0;
              if (idx_g + 1 = len_r) then
                idx_g <= 0;
                if (idx_i + 1 = len_r) then
                  idx_i <= 0;
                  state <= NEURON_XI_STATE;
                else
                  idx_i <= idx_i + 1;
                end if;
              else
                idx_g <= idx_g + 1;
              end if;
            else
              idx_j <= idx_j + 1;
            end if;
          else
            idx_m <= idx_m + 1;
          end if;

        when NEURON_XI_STATE =>
          if (idx_j <= idx_l and idx_l - idx_j < len_s) then
            activation <= fp_add(activation, fp_mul(v_buf((idx_j*len_s + idx_s)), xi_buf(idx_l - idx_j)));
          end if;
          if (idx_s + 1 = len_s) then
            idx_s <= 0;
            if (idx_j + 1 = len_l) then
              idx_j <= 0;
              state <= NEURON_RECURRENT_STATE;
            else
              idx_j <= idx_j + 1;
            end if;
          else
            idx_s <= idx_s + 1;
          end if;

        when NEURON_RECURRENT_STATE =>
          if (idx_j <= idx_l and idx_l - idx_j < len_l) then
            activation <= fp_add(activation, fp_mul(u_buf((idx_j*len_l + idx_p)), h_buf(idx_l - idx_j)));
          end if;
          if (idx_p + 1 = len_l) then
            idx_p <= 0;
            if (idx_j + 1 = len_l) then
              idx_j <= 0;
              state <= NEURON_GATES_STATE;
            else
              idx_j <= idx_j + 1;
            end if;
          else
            idx_p <= idx_p + 1;
          end if;

        when NEURON_GATES_STATE =>
          if (initialized = '0') then
            previous <= ZERO_DATA;
          else
            previous <= cell_buf(idx_l);
          end if;
          gate <= logistic(activation);
          candidate <= fp_tanh(activation);
          state <= NEURON_CELL_STATE;

        when NEURON_CELL_STATE =>
          cell_buf(idx_l) <= fp_add(fp_mul(gate, previous), fp_mul(gate, candidate));
          state <= NEURON_RESULT_STATE;

        when NEURON_RESULT_STATE =>
          H_OUT <= fp_mul(gate, fp_tanh(cell_buf(idx_l)));
          H_OUT_ENABLE <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= COMMIT_STATE;
          else
            idx_l <= idx_l + 1;
            state <= NEURON_BIAS_STATE;
          end if;

        when COMMIT_STATE =>
          initialized <= '1';
          state <= STARTER_STATE;
          READY <= '1';

        when others => state <= STARTER_STATE;
      end case;
    end if;
  end process;

end architecture;
