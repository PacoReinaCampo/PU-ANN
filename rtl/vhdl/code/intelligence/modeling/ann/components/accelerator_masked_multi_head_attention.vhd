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

entity accelerator_masked_multi_head_attention is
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

architecture accelerator_masked_multi_head_attention_architecture of accelerator_masked_multi_head_attention is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- K[R,L,W] holds keys, R[R,W] queries and D[R,L,M] values.
  -- W projects the concatenated heads. Supply L rows of R*M weights on W_IN.
  -- A zero B_IN masks the corresponding token in every head.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  constant MAX_DIM : positive := 2**CONTROL_SIZE-1;
  type controller_fsm is (
    STARTER_STATE,
    INPUT_STATE,
    CLEAR_STATE,
    WIDTH_STATE,
    SCALE_STATE,
    SCORE_START_STATE,
    SCORE_SUM_STATE,
    SCORE_STORE_STATE,
    SOFTMAX_INIT_STATE,
    SOFTMAX_MAX_STATE,
    SOFTMAX_EXP_STATE,
    SOFTMAX_SUM_STATE,
    SOFTMAX_NORMALIZE_STATE,
    SOFTMAX_NEXT_STATE,
    WEIGHTED_START_STATE,
    WEIGHTED_SUM_STATE,
    WEIGHTED_STORE_STATE,
    PROJECT_START_STATE,
    PROJECT_SUM_STATE,
    PROJECT_STORE_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_w : natural range 0 to MAX_DIM;
  signal len_l : natural range 0 to MAX_DIM;
  signal len_r : natural range 0 to MAX_DIM;
  signal len_m : natural range 0 to MAX_DIM;
  signal idx_i : natural range 0 to MAX_DIM;
  signal idx_k : natural range 0 to MAX_DIM;
  signal idx_l : natural range 0 to MAX_DIM;
  signal idx_m : natural range 0 to MAX_DIM;
  signal count_k : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_k_1 : natural range 0 to MAX_DIM;
  signal pos_k_2 : natural range 0 to MAX_DIM;
  signal count_r : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_r_1 : natural range 0 to MAX_DIM;
  signal count_d : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_d_1 : natural range 0 to MAX_DIM;
  signal pos_d_2 : natural range 0 to MAX_DIM;
  signal count_b : natural range 0 to MAX_DIM;
  signal count_w : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_w_1 : natural range 0 to MAX_DIM;
  signal pos_w_2 : natural range 0 to MAX_DIM;

  signal width_fp : ann_word;
  signal scale_factor : ann_word;
  signal max_score : ann_word;
  signal normalizer : ann_word;
  signal acc_score : ann_word;
  signal acc_weighted : ann_word;
  signal acc_project : ann_word;
  signal seen : std_logic;
  signal k_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal r_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal d_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal b_buf : ann_buffer(0 to MAX_DIM-1);
  signal w_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal scores_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal context_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Unused projections on the common controller interface.
  U_OUT <= (others => '0');
  V_OUT <= (others => '0');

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
      B_OUT <= ZERO_DATA;
      H_OUT <= ZERO_DATA;
      idx_i <= 0;
      idx_k <= 0;
      idx_l <= 0;
      idx_m <= 0;
      seen <= '0';
      len_w <= 0;
      len_l <= 0;
      len_r <= 0;
      len_m <= 0;
      count_k <= 0;
      pos_k_1 <= 0;
      pos_k_2 <= 0;
      count_r <= 0;
      pos_r_1 <= 0;
      count_d <= 0;
      pos_d_1 <= 0;
      pos_d_2 <= 0;
      count_b <= 0;
      count_w <= 0;
      pos_w_1 <= 0;
      pos_w_2 <= 0;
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
            len_w <= to_integer(unsigned(SIZE_W_IN));
            len_l <= to_integer(unsigned(SIZE_L_IN));
            len_r <= to_integer(unsigned(SIZE_R_IN));
            len_m <= to_integer(unsigned(SIZE_M_IN));
            idx_i <= 0;
            idx_k <= 0;
            idx_l <= 0;
            idx_m <= 0;
            if (to_integer(unsigned(SIZE_W_IN)) = 0 or to_integer(unsigned(SIZE_L_IN)) = 0 or to_integer(unsigned(SIZE_R_IN)) = 0 or to_integer(unsigned(SIZE_M_IN)) = 0) then
              READY <= '1';
            else
              count_k <= 0;
              pos_k_1 <= 0;
              pos_k_2 <= 0;
              K_OUT_I_ENABLE <= '1';
              K_OUT_L_ENABLE <= '1';
              K_OUT_K_ENABLE <= '1';
              count_r <= 0;
              pos_r_1 <= 0;
              R_OUT_I_ENABLE <= '1';
              R_OUT_K_ENABLE <= '1';
              count_d <= 0;
              pos_d_1 <= 0;
              pos_d_2 <= 0;
              D_OUT_I_ENABLE <= '1';
              D_OUT_L_ENABLE <= '1';
              D_OUT_M_ENABLE <= '1';
              count_b <= 0;
              B_OUT_ENABLE <= '1';
              count_w <= 0;
              pos_w_1 <= 0;
              pos_w_2 <= 0;
              W_OUT_L_ENABLE <= '1';
              W_OUT_X_ENABLE <= '1';
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if (count_k < len_r*len_l*len_w and K_IN_K_ENABLE = '1' and (K_IN_I_ENABLE = '1' or pos_k_1 /= 0 or pos_k_2 /= 0) and (K_IN_L_ENABLE = '1' or pos_k_2 /= 0)) then
            k_buf(count_k) <= K_IN;
            count_k <= count_k + 1;
            K_OUT <= K_IN;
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
          if (count_d < len_r*len_l*len_m and D_IN_M_ENABLE = '1' and (D_IN_I_ENABLE = '1' or pos_d_1 /= 0 or pos_d_2 /= 0) and (D_IN_L_ENABLE = '1' or pos_d_2 /= 0)) then
            d_buf(count_d) <= D_IN;
            count_d <= count_d + 1;
            D_OUT <= D_IN;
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
          if (count_b < len_l and B_IN_ENABLE = '1') then
            b_buf(count_b) <= B_IN;
            count_b <= count_b + 1;
            B_OUT <= B_IN;
            if (count_b + 1 < len_l) then
              B_OUT_ENABLE <= '1';
            end if;
          end if;
          if (count_w < len_l*len_r*len_m and W_IN_X_ENABLE = '1' and (W_IN_L_ENABLE = '1' or pos_w_1 /= 0 or pos_w_2 /= 0)) then
            w_buf(count_w) <= W_IN;
            count_w <= count_w + 1;
            W_OUT <= W_IN;
            if (count_w + 1 < len_l*len_r*len_m) then
              if (pos_w_1 + 1 = len_r and pos_w_2 + 1 = len_m) then
                W_OUT_L_ENABLE <= '1';
              end if;
              W_OUT_X_ENABLE <= '1';
            end if;
            if (pos_w_2 + 1 = len_m) then
              pos_w_2 <= 0;
              if (pos_w_1 + 1 = len_r) then
                pos_w_1 <= 0;
              else
                pos_w_1 <= pos_w_1 + 1;
              end if;
            else
              pos_w_2 <= pos_w_2 + 1;
            end if;
          end if;
          if (count_k = len_r*len_l*len_w and count_r = len_r*len_w and count_d = len_r*len_l*len_m and count_b = len_l and count_w = len_l*len_r*len_m) then
            state <= CLEAR_STATE;
          end if;

        when CLEAR_STATE =>
          width_fp <= ZERO_DATA;
          state <= WIDTH_STATE;

        when WIDTH_STATE =>
          width_fp <= fp_add(width_fp, ONE_DATA);
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            state <= SCALE_STATE;
          else
            idx_k <= idx_k + 1;
          end if;

        when SCALE_STATE =>
          scale_factor <= fp_div(ONE_DATA, fp_sqrt(width_fp));
          state <= SCORE_START_STATE;

        when SCORE_START_STATE =>
          -- Dot product of each key and the query of the same head, scaled by sqrt(W).
          acc_score <= ZERO_DATA;
          state <= SCORE_SUM_STATE;

        when SCORE_SUM_STATE =>
          acc_score <= fp_add(acc_score, fp_mul(k_buf(((idx_i*len_l + idx_l)*len_w + idx_k)), r_buf((idx_i*len_w + idx_k))));
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            state <= SCORE_STORE_STATE;
          else
            idx_k <= idx_k + 1;
          end if;

        when SCORE_STORE_STATE =>
          scores_buf((idx_i*len_l + idx_l)) <= fp_mul(acc_score, scale_factor);
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              state <= SOFTMAX_INIT_STATE;
            else
              idx_i <= idx_i + 1;
              state <= SCORE_START_STATE;
            end if;
          else
            idx_l <= idx_l + 1;
            state <= SCORE_START_STATE;
          end if;

        when SOFTMAX_INIT_STATE =>
          -- Subtract the maximum before exponentiation. An empty mask yields zero weights.
          max_score <= scores_buf((idx_i*len_l + 0));
          normalizer <= ZERO_DATA;
          seen <= '0';
          state <= SOFTMAX_MAX_STATE;

        when SOFTMAX_MAX_STATE =>
          if (b_buf(idx_l) /= ZERO_DATA and (seen = '0' or fp_less(max_score, scores_buf((idx_i*len_l + idx_l))))) then
            seen <= '1';
            max_score <= scores_buf((idx_i*len_l + idx_l));
          end if;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= SOFTMAX_EXP_STATE;
          else
            idx_l <= idx_l + 1;
          end if;

        when SOFTMAX_EXP_STATE =>
          if (b_buf(idx_l) = ZERO_DATA) then
            scores_buf((idx_i*len_l + idx_l)) <= ZERO_DATA;
          else
            scores_buf((idx_i*len_l + idx_l)) <= exp_negative(fp_sub(max_score, scores_buf((idx_i*len_l + idx_l))));
          end if;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= SOFTMAX_SUM_STATE;
          else
            idx_l <= idx_l + 1;
          end if;

        when SOFTMAX_SUM_STATE =>
          normalizer <= fp_add(normalizer, scores_buf((idx_i*len_l + idx_l)));
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= SOFTMAX_NORMALIZE_STATE;
          else
            idx_l <= idx_l + 1;
          end if;

        when SOFTMAX_NORMALIZE_STATE =>
          scores_buf((idx_i*len_l + idx_l)) <= fp_div(scores_buf((idx_i*len_l + idx_l)), normalizer);
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= SOFTMAX_NEXT_STATE;
          else
            idx_l <= idx_l + 1;
          end if;

        when SOFTMAX_NEXT_STATE =>
          if (idx_i + 1 = len_r) then
            idx_i <= 0;
            state <= WEIGHTED_START_STATE;
          else
            idx_i <= idx_i + 1;
            state <= SOFTMAX_INIT_STATE;
          end if;

        when WEIGHTED_START_STATE =>
          acc_weighted <= ZERO_DATA;
          state <= WEIGHTED_SUM_STATE;

        when WEIGHTED_SUM_STATE =>
          acc_weighted <= fp_add(acc_weighted, fp_mul(scores_buf((idx_i*len_l + idx_l)), d_buf(((idx_i*len_l + idx_l)*len_m + idx_m))));
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= WEIGHTED_STORE_STATE;
          else
            idx_l <= idx_l + 1;
          end if;

        when WEIGHTED_STORE_STATE =>
          context_buf((idx_i*len_m + idx_m)) <= acc_weighted;
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              state <= PROJECT_START_STATE;
            else
              idx_i <= idx_i + 1;
              state <= WEIGHTED_START_STATE;
            end if;
          else
            idx_m <= idx_m + 1;
            state <= WEIGHTED_START_STATE;
          end if;

        when PROJECT_START_STATE =>
          acc_project <= ZERO_DATA;
          state <= PROJECT_SUM_STATE;

        when PROJECT_SUM_STATE =>
          acc_project <= fp_add(acc_project, fp_mul(w_buf(((idx_l*len_r + idx_i)*len_m + idx_m)), context_buf((idx_i*len_m + idx_m))));
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              state <= PROJECT_STORE_STATE;
            else
              idx_i <= idx_i + 1;
            end if;
          else
            idx_m <= idx_m + 1;
          end if;

        when PROJECT_STORE_STATE =>
          H_OUT <= acc_project;
          H_OUT_ENABLE <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STARTER_STATE;
            READY <= '1';
          else
            idx_l <= idx_l + 1;
            state <= PROJECT_START_STATE;
          end if;

        when others => state <= STARTER_STATE;
      end case;
    end if;
  end process;

end architecture;
