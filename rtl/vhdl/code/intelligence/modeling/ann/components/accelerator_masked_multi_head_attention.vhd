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

-- Coordinate sample transfers for the attention network masked multi head attention.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_masked_multi_head_attention is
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

    w_in_l_enable : in    std_logic; -- for l in 0 to L-1
    w_in_x_enable : in    std_logic; -- for x in 0 to X-1

    w_out_l_enable : out   std_logic; -- for l in 0 to L-1
    w_out_x_enable : out   std_logic; -- for x in 0 to X-1

    k_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    k_in_l_enable : in    std_logic; -- for l in 0 to L-1
    k_in_k_enable : in    std_logic; -- for k in 0 to W-1

    k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    k_out_l_enable : out   std_logic; -- for l in 0 to L-1
    k_out_k_enable : out   std_logic; -- for k in 0 to W-1

    d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    d_in_l_enable : in    std_logic; -- for l in 0 to L-1
    d_in_m_enable : in    std_logic; -- for m in 0 to M-1

    d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    d_out_l_enable : out   std_logic; -- for l in 0 to L-1
    d_out_m_enable : out   std_logic; -- for m in 0 to M-1

    u_in_l_enable : in    std_logic; -- for l in 0 to L-1
    u_in_p_enable : in    std_logic; -- for p in 0 to L-1

    u_out_l_enable : out   std_logic; -- for l in 0 to L-1
    u_out_p_enable : out   std_logic; -- for p in 0 to L-1

    v_in_l_enable : in    std_logic; -- for l in 0 to L-1
    v_in_s_enable : in    std_logic; -- for s in 0 to S-1

    v_out_l_enable : out   std_logic; -- for l in 0 to L-1
    v_out_s_enable : out   std_logic; -- for s in 0 to S-1

    b_in_enable : in    std_logic; -- for l in 0 to L-1

    b_out_enable : out   std_logic; -- for l in 0 to L-1

    x_in_enable : in    std_logic; -- for x in 0 to X-1

    x_out_enable : out   std_logic; -- for x in 0 to X-1

    r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    r_in_k_enable : in    std_logic; -- for k in 0 to W-1

    r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    r_out_k_enable : out   std_logic; -- for k in 0 to W-1

    rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

    rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

    xi_in_enable : in    std_logic; -- for s in 0 to S-1

    xi_out_enable : out   std_logic; -- for s in 0 to S-1

    h_in_enable : in    std_logic; -- for l in 0 to L-1

    h_out_enable : out   std_logic; -- for l in 0 to L-1

    -- Active dimension lengths.
    size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Incoming weight and parameter words.
    w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input sample and associated state words.
    x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Updated weight and parameter words.
    w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Hidden state result word.
    h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_masked_multi_head_attention;

-- Buffer incoming samples and sequence computation and result transfers.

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

  -- Maximum dimension representable by the control field.
  constant MAX_DIM : positive := 2 ** CONTROL_SIZE - 1;

  -- Control phases for accepting requests and producing results.

  type controller_fsm_t is (
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAR,
    STATE_WIDTH,
    STATE_SCALE,
    STATE_SCORE_START,
    STATE_SCORE_SUM,
    STATE_SCORE_STORE,
    STATE_SOFTMAX_INIT,
    STATE_SOFTMAX_MAX,
    STATE_SOFTMAX_EXP,
    STATE_SOFTMAX_SUM,
    STATE_SOFTMAX_NORMALIZE,
    STATE_SOFTMAX_NEXT,
    STATE_WEIGHTED_START,
    STATE_WEIGHTED_SUM,
    STATE_WEIGHTED_STORE,
    STATE_PROJECT_START,
    STATE_PROJECT_SUM,
    STATE_PROJECT_STORE
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state   : controller_fsm_t;
  signal len_w   : natural range 0 to MAX_DIM;
  signal len_l   : natural range 0 to MAX_DIM;
  signal len_r   : natural range 0 to MAX_DIM;
  signal len_m   : natural range 0 to MAX_DIM;
  signal idx_i   : natural range 0 to MAX_DIM;
  signal idx_k   : natural range 0 to MAX_DIM;
  signal idx_l   : natural range 0 to MAX_DIM;
  signal idx_m   : natural range 0 to MAX_DIM;
  signal count_k : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_k_1 : natural range 0 to MAX_DIM;
  signal pos_k_2 : natural range 0 to MAX_DIM;
  signal count_r : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_r_1 : natural range 0 to MAX_DIM;
  signal count_d : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_d_1 : natural range 0 to MAX_DIM;
  signal pos_d_2 : natural range 0 to MAX_DIM;
  signal count_b : natural range 0 to MAX_DIM;
  signal count_w : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_w_1 : natural range 0 to MAX_DIM;
  signal pos_w_2 : natural range 0 to MAX_DIM;

  -- Attention scaling and storage for the active operands.
  signal width_fp     : ann_word_t;
  signal scale_factor : ann_word_t;
  signal max_score    : ann_word_t;
  signal normalizer   : ann_word_t;
  signal acc_score    : ann_word_t;
  signal acc_weighted : ann_word_t;
  signal acc_project  : ann_word_t;
  signal seen         : std_logic;
  signal k_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);
  signal r_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal d_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);
  signal b_buf        : ann_buffer_t(0 to MAX_DIM - 1);
  signal w_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);
  signal scores_buf   : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal context_buf  : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Unused projections on the common controller interface.
  u_out <= (others => '0');
  v_out <= (others => '0');

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      state            <= STATE_STARTER;
      ready            <= '0';
      w_out_l_enable   <= '0';
      w_out_x_enable   <= '0';
      k_out_i_enable   <= '0';
      k_out_l_enable   <= '0';
      k_out_k_enable   <= '0';
      d_out_i_enable   <= '0';
      d_out_l_enable   <= '0';
      d_out_m_enable   <= '0';
      u_out_l_enable   <= '0';
      u_out_p_enable   <= '0';
      v_out_l_enable   <= '0';
      v_out_s_enable   <= '0';
      b_out_enable     <= '0';
      x_out_enable     <= '0';
      r_out_i_enable   <= '0';
      r_out_k_enable   <= '0';
      rho_out_i_enable <= '0';
      rho_out_m_enable <= '0';
      xi_out_enable    <= '0';
      h_out_enable     <= '0';
      w_out            <= ZERO_DATA;
      d_out            <= ZERO_DATA;
      k_out            <= ZERO_DATA;
      b_out            <= ZERO_DATA;
      h_out            <= ZERO_DATA;
      idx_i            <= 0;
      idx_k            <= 0;
      idx_l            <= 0;
      idx_m            <= 0;
      seen             <= '0';
      len_w            <= 0;
      len_l            <= 0;
      len_r            <= 0;
      len_m            <= 0;
      count_k          <= 0;
      pos_k_1          <= 0;
      pos_k_2          <= 0;
      count_r          <= 0;
      pos_r_1          <= 0;
      count_d          <= 0;
      pos_d_1          <= 0;
      pos_d_2          <= 0;
      count_b          <= 0;
      count_w          <= 0;
      pos_w_1          <= 0;
      pos_w_2          <= 0;
    elsif rising_edge(clk) then
      ready            <= '0';
      w_out_l_enable   <= '0';
      w_out_x_enable   <= '0';
      k_out_i_enable   <= '0';
      k_out_l_enable   <= '0';
      k_out_k_enable   <= '0';
      d_out_i_enable   <= '0';
      d_out_l_enable   <= '0';
      d_out_m_enable   <= '0';
      u_out_l_enable   <= '0';
      u_out_p_enable   <= '0';
      v_out_l_enable   <= '0';
      v_out_s_enable   <= '0';
      b_out_enable     <= '0';
      x_out_enable     <= '0';
      r_out_i_enable   <= '0';
      r_out_k_enable   <= '0';
      rho_out_i_enable <= '0';
      rho_out_m_enable <= '0';
      xi_out_enable    <= '0';
      h_out_enable     <= '0';

      case state is

        when STATE_STARTER =>

          if (start = '1') then
            len_w <= to_integer(unsigned(size_w_in));
            len_l <= to_integer(unsigned(size_l_in));
            len_r <= to_integer(unsigned(size_r_in));
            len_m <= to_integer(unsigned(size_m_in));
            idx_i <= 0;
            idx_k <= 0;
            idx_l <= 0;
            idx_m <= 0;
            if (to_integer(unsigned(size_w_in)) = 0 or to_integer(unsigned(size_l_in)) = 0 or to_integer(unsigned(size_r_in)) = 0 or to_integer(unsigned(size_m_in)) = 0) then
              ready <= '1';
            else
              count_k        <= 0;
              pos_k_1        <= 0;
              pos_k_2        <= 0;
              k_out_i_enable <= '1';
              k_out_l_enable <= '1';
              k_out_k_enable <= '1';
              count_r        <= 0;
              pos_r_1        <= 0;
              r_out_i_enable <= '1';
              r_out_k_enable <= '1';
              count_d        <= 0;
              pos_d_1        <= 0;
              pos_d_2        <= 0;
              d_out_i_enable <= '1';
              d_out_l_enable <= '1';
              d_out_m_enable <= '1';
              count_b        <= 0;
              b_out_enable   <= '1';
              count_w        <= 0;
              pos_w_1        <= 0;
              pos_w_2        <= 0;
              w_out_l_enable <= '1';
              w_out_x_enable <= '1';
              state          <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if (count_k < len_r * len_l * len_w and k_in_k_enable = '1' and (k_in_i_enable = '1' or pos_k_1 /= 0 or pos_k_2 /= 0) and (k_in_l_enable = '1' or pos_k_2 /= 0)) then
            k_buf(count_k) <= k_in;
            count_k        <= count_k + 1;
            k_out          <= k_in;
            if (count_k + 1 < len_r * len_l * len_w) then
              if (pos_k_1 + 1 = len_l and pos_k_2 + 1 = len_w) then
                k_out_i_enable <= '1';
              end if;
              if (pos_k_2 + 1 = len_w) then
                k_out_l_enable <= '1';
              end if;
              k_out_k_enable <= '1';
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
          if (count_r < len_r * len_w and r_in_k_enable = '1' and (r_in_i_enable = '1' or pos_r_1 /= 0)) then
            r_buf(count_r) <= r_in;
            count_r        <= count_r + 1;
            if (count_r + 1 < len_r * len_w) then
              if (pos_r_1 + 1 = len_w) then
                r_out_i_enable <= '1';
              end if;
              r_out_k_enable <= '1';
            end if;
            if (pos_r_1 + 1 = len_w) then
              pos_r_1 <= 0;
            else
              pos_r_1 <= pos_r_1 + 1;
            end if;
          end if;
          if (count_d < len_r * len_l * len_m and d_in_m_enable = '1' and (d_in_i_enable = '1' or pos_d_1 /= 0 or pos_d_2 /= 0) and (d_in_l_enable = '1' or pos_d_2 /= 0)) then
            d_buf(count_d) <= d_in;
            count_d        <= count_d + 1;
            d_out          <= d_in;
            if (count_d + 1 < len_r * len_l * len_m) then
              if (pos_d_1 + 1 = len_l and pos_d_2 + 1 = len_m) then
                d_out_i_enable <= '1';
              end if;
              if (pos_d_2 + 1 = len_m) then
                d_out_l_enable <= '1';
              end if;
              d_out_m_enable <= '1';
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
          if (count_b < len_l and b_in_enable = '1') then
            b_buf(count_b) <= b_in;
            count_b        <= count_b + 1;
            b_out          <= b_in;
            if (count_b + 1 < len_l) then
              b_out_enable <= '1';
            end if;
          end if;
          if (count_w < len_l * len_r * len_m and w_in_x_enable = '1' and (w_in_l_enable = '1' or pos_w_1 /= 0 or pos_w_2 /= 0)) then
            w_buf(count_w) <= w_in;
            count_w        <= count_w + 1;
            w_out          <= w_in;
            if (count_w + 1 < len_l * len_r * len_m) then
              if (pos_w_1 + 1 = len_r and pos_w_2 + 1 = len_m) then
                w_out_l_enable <= '1';
              end if;
              w_out_x_enable <= '1';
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
          if (count_k = len_r * len_l * len_w and count_r = len_r * len_w and count_d = len_r * len_l * len_m and count_b = len_l and count_w = len_l * len_r * len_m) then
            state <= STATE_CLEAR;
          end if;

        when STATE_CLEAR =>

          width_fp <= ZERO_DATA;
          state    <= STATE_WIDTH;

        when STATE_WIDTH =>

          width_fp <= fp_add(width_fp, ONE_DATA);
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            state <= STATE_SCALE;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_SCALE =>

          scale_factor <= fp_div(ONE_DATA, fp_sqrt(width_fp));
          state        <= STATE_SCORE_START;

        when STATE_SCORE_START =>

          -- Dot product of each key and the query of the same head, scaled by sqrt(W).
          acc_score <= ZERO_DATA;
          state     <= STATE_SCORE_SUM;

        when STATE_SCORE_SUM =>

          acc_score <= fp_add(acc_score, fp_mul(k_buf(((idx_i * len_l + idx_l) * len_w + idx_k)), r_buf((idx_i * len_w + idx_k))));
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            state <= STATE_SCORE_STORE;
          else
            idx_k <= idx_k + 1;
          end if;

        when STATE_SCORE_STORE =>

          scores_buf((idx_i * len_l + idx_l)) <= fp_mul(acc_score, scale_factor);
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              state <= STATE_SOFTMAX_INIT;
            else
              idx_i <= idx_i + 1;
              state <= STATE_SCORE_START;
            end if;
          else
            idx_l <= idx_l + 1;
            state <= STATE_SCORE_START;
          end if;

        when STATE_SOFTMAX_INIT =>

          -- Subtract the maximum before exponentiation. An empty mask yields zero weights.
          max_score  <= scores_buf((idx_i * len_l + 0));
          normalizer <= ZERO_DATA;
          seen       <= '0';
          state      <= STATE_SOFTMAX_MAX;

        when STATE_SOFTMAX_MAX =>

          if (b_buf(idx_l) /= ZERO_DATA and (seen = '0' or fp_less(max_score, scores_buf((idx_i * len_l + idx_l))))) then
            seen      <= '1';
            max_score <= scores_buf((idx_i * len_l + idx_l));
          end if;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_SOFTMAX_EXP;
          else
            idx_l <= idx_l + 1;
          end if;

        when STATE_SOFTMAX_EXP =>

          if (b_buf(idx_l) = ZERO_DATA) then
            scores_buf((idx_i * len_l + idx_l)) <= ZERO_DATA;
          else
            scores_buf((idx_i * len_l + idx_l)) <= exp_negative(fp_sub(max_score, scores_buf((idx_i * len_l + idx_l))));
          end if;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_SOFTMAX_SUM;
          else
            idx_l <= idx_l + 1;
          end if;

        when STATE_SOFTMAX_SUM =>

          normalizer <= fp_add(normalizer, scores_buf((idx_i * len_l + idx_l)));
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_SOFTMAX_NORMALIZE;
          else
            idx_l <= idx_l + 1;
          end if;

        when STATE_SOFTMAX_NORMALIZE =>

          scores_buf((idx_i * len_l + idx_l)) <= fp_div(scores_buf((idx_i * len_l + idx_l)), normalizer);
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_SOFTMAX_NEXT;
          else
            idx_l <= idx_l + 1;
          end if;

        when STATE_SOFTMAX_NEXT =>

          if (idx_i + 1 = len_r) then
            idx_i <= 0;
            state <= STATE_WEIGHTED_START;
          else
            idx_i <= idx_i + 1;
            state <= STATE_SOFTMAX_INIT;
          end if;

        when STATE_WEIGHTED_START =>

          acc_weighted <= ZERO_DATA;
          state        <= STATE_WEIGHTED_SUM;

        when STATE_WEIGHTED_SUM =>

          acc_weighted <= fp_add(acc_weighted, fp_mul(scores_buf((idx_i * len_l + idx_l)), d_buf(((idx_i * len_l + idx_l) * len_m + idx_m))));
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_WEIGHTED_STORE;
          else
            idx_l <= idx_l + 1;
          end if;

        when STATE_WEIGHTED_STORE =>

          context_buf((idx_i * len_m + idx_m)) <= acc_weighted;
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              state <= STATE_PROJECT_START;
            else
              idx_i <= idx_i + 1;
              state <= STATE_WEIGHTED_START;
            end if;
          else
            idx_m <= idx_m + 1;
            state <= STATE_WEIGHTED_START;
          end if;

        when STATE_PROJECT_START =>

          acc_project <= ZERO_DATA;
          state       <= STATE_PROJECT_SUM;

        when STATE_PROJECT_SUM =>

          acc_project <= fp_add(acc_project, fp_mul(w_buf(((idx_l * len_r + idx_i) * len_m + idx_m)), context_buf((idx_i * len_m + idx_m))));
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              state <= STATE_PROJECT_STORE;
            else
              idx_i <= idx_i + 1;
            end if;
          else
            idx_m <= idx_m + 1;
          end if;

        when STATE_PROJECT_STORE =>

          h_out        <= acc_project;
          h_out_enable <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_STARTER;
            ready <= '1';
          else
            idx_l <= idx_l + 1;
            state <= STATE_PROJECT_START;
          end if;

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_masked_multi_head_attention_architecture;
