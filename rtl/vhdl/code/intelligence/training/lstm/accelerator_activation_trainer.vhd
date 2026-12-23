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

-- Accumulate LSTM parameter gradients for the activation gate across the input sequence.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_activation_trainer is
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

    x_in_t_enable : in    std_logic; -- for t in 0 to X-1
    x_in_x_enable : in    std_logic; -- for x in 0 to X-1

    x_out_t_enable : out   std_logic; -- for t in 0 to X-1
    x_out_x_enable : out   std_logic; -- for x in 0 to X-1

    r_in_t_enable : in    std_logic; -- for t in 0 to T-1
    r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    r_in_k_enable : in    std_logic; -- for k in 0 to W-1

    r_out_t_enable : out   std_logic; -- for t in 0 to T-1
    r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    r_out_k_enable : out   std_logic; -- for k in 0 to W-1

    rho_in_t_enable : in    std_logic; -- for t in 0 to T-1
    rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

    rho_out_t_enable : out   std_logic; -- for t in 0 to T-1
    rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

    xi_in_t_enable : in    std_logic; -- for t in 0 to T-1
    xi_in_s_enable : in    std_logic; -- for s in 0 to S-1

    xi_out_t_enable : out   std_logic; -- for t in 0 to T-1
    xi_out_s_enable : out   std_logic; -- for s in 0 to S-1

    h_in_t_enable : in    std_logic; -- for t in 0 to T-1
    h_in_l_enable : in    std_logic; -- for l in 0 to L-1

    h_out_t_enable : out   std_logic; -- for t in 0 to T-1
    h_out_l_enable : out   std_logic; -- for l in 0 to L-1

    a_in_t_enable : in    std_logic; -- for t in 0 to T-1
    a_in_l_enable : in    std_logic; -- for l in 0 to L-1

    a_out_t_enable : out   std_logic; -- for t in 0 to T-1
    a_out_l_enable : out   std_logic; -- for l in 0 to L-1

    i_in_t_enable : in    std_logic; -- for t in 0 to T-1
    i_in_l_enable : in    std_logic; -- for l in 0 to L-1

    i_out_t_enable : out   std_logic; -- for t in 0 to T-1
    i_out_l_enable : out   std_logic; -- for l in 0 to L-1

    s_in_t_enable : in    std_logic; -- for t in 0 to T-1
    s_in_l_enable : in    std_logic; -- for l in 0 to L-1

    s_out_t_enable : out   std_logic; -- for t in 0 to T-1
    s_out_l_enable : out   std_logic; -- for l in 0 to L-1

    w_out_l_enable : out   std_logic; -- for l in 0 to L-1
    w_out_x_enable : out   std_logic; -- for x in 0 to X-1

    k_out_l_enable : out   std_logic; -- for l in 0 to L-1
    k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    k_out_k_enable : out   std_logic; -- for k in 0 to W-1

    d_out_l_enable : out   std_logic; -- for l in 0 to L-1
    d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    d_out_m_enable : out   std_logic; -- for s in 0 to M-1

    u_out_l_enable : out   std_logic; -- for l in 0 to L-1
    u_out_p_enable : out   std_logic; -- for p in 0 to L-1

    v_out_l_enable : out   std_logic; -- for l in 0 to L-1
    v_out_s_enable : out   std_logic; -- for s in 0 to S-1

    b_out_l_enable : out   std_logic; -- for l in 0 to L-1

    -- Active dimension lengths.
    size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input sample and associated state words.
    x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Activation and gate operands.
    a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Updated weight and parameter words.
    w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_activation_trainer;

-- Buffer incoming samples and sequence computation and result transfers.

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

  -- Maximum dimension representable by the control field.
  constant MAX_DIM : positive := 2 ** CONTROL_SIZE - 1;

  -- Control phases for accepting requests and producing results.

  type controller_fsm_t is (
    STATE_STARTER,
    STATE_INPUT,
    STATE_DERIVATIVE_DIFFERENCE,
    STATE_DERIVATIVE_GATE,
    STATE_WEIGHT_START,
    STATE_WEIGHT_SUM,
    STATE_WEIGHT_STORE,
    STATE_READ_START,
    STATE_READ_SUM,
    STATE_READ_STORE,
    STATE_INTERFACE_START,
    STATE_INTERFACE_SUM,
    STATE_INTERFACE_STORE,
    STATE_CONTEXT_START,
    STATE_CONTEXT_SUM,
    STATE_CONTEXT_STORE,
    STATE_BIAS_START,
    STATE_BIAS_SUM,
    STATE_BIAS_STORE,
    STATE_RECURRENT_START,
    STATE_RECURRENT_SUM,
    STATE_RECURRENT_STORE
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state     : controller_fsm_t;
  signal len_t     : natural range 0 to MAX_DIM;
  signal len_x     : natural range 0 to MAX_DIM;
  signal len_w     : natural range 0 to MAX_DIM;
  signal len_l     : natural range 0 to MAX_DIM;
  signal len_r     : natural range 0 to MAX_DIM;
  signal len_s     : natural range 0 to MAX_DIM;
  signal len_m     : natural range 0 to MAX_DIM;
  signal idx_i     : natural range 0 to MAX_DIM;
  signal idx_k     : natural range 0 to MAX_DIM;
  signal idx_l     : natural range 0 to MAX_DIM;
  signal idx_m     : natural range 0 to MAX_DIM;
  signal idx_p     : natural range 0 to MAX_DIM;
  signal idx_s     : natural range 0 to MAX_DIM;
  signal idx_t     : natural range 0 to MAX_DIM;
  signal idx_x     : natural range 0 to MAX_DIM;
  signal count_x   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_x_1   : natural range 0 to MAX_DIM;
  signal count_r   : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_r_1   : natural range 0 to MAX_DIM;
  signal pos_r_2   : natural range 0 to MAX_DIM;
  signal count_rho : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_rho_1 : natural range 0 to MAX_DIM;
  signal pos_rho_2 : natural range 0 to MAX_DIM;
  signal count_xi  : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_xi_1  : natural range 0 to MAX_DIM;
  signal count_h   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_h_1   : natural range 0 to MAX_DIM;
  signal count_a   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_a_1   : natural range 0 to MAX_DIM;
  signal count_i   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_i_1   : natural range 0 to MAX_DIM;
  signal count_s   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_s_1   : natural range 0 to MAX_DIM;

  -- Sample differences and buffered training values.
  signal change        : ann_word_t;
  signal acc_weight    : ann_word_t;
  signal acc_read      : ann_word_t;
  signal acc_interface : ann_word_t;
  signal acc_context   : ann_word_t;
  signal acc_bias      : ann_word_t;
  signal acc_recurrent : ann_word_t;
  signal x_buf         : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal r_buf         : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);
  signal rho_buf       : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);
  signal xi_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal h_buf         : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal a_buf         : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal i_buf         : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal s_buf         : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal delta_buf     : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      state            <= STATE_STARTER;
      ready            <= '0';
      x_out_t_enable   <= '0';
      x_out_x_enable   <= '0';
      r_out_t_enable   <= '0';
      r_out_i_enable   <= '0';
      r_out_k_enable   <= '0';
      rho_out_t_enable <= '0';
      rho_out_i_enable <= '0';
      rho_out_m_enable <= '0';
      xi_out_t_enable  <= '0';
      xi_out_s_enable  <= '0';
      h_out_t_enable   <= '0';
      h_out_l_enable   <= '0';
      a_out_t_enable   <= '0';
      a_out_l_enable   <= '0';
      i_out_t_enable   <= '0';
      i_out_l_enable   <= '0';
      s_out_t_enable   <= '0';
      s_out_l_enable   <= '0';
      w_out_l_enable   <= '0';
      w_out_x_enable   <= '0';
      k_out_l_enable   <= '0';
      k_out_i_enable   <= '0';
      k_out_k_enable   <= '0';
      d_out_l_enable   <= '0';
      d_out_i_enable   <= '0';
      d_out_m_enable   <= '0';
      u_out_l_enable   <= '0';
      u_out_p_enable   <= '0';
      v_out_l_enable   <= '0';
      v_out_s_enable   <= '0';
      b_out_l_enable   <= '0';
      w_out            <= ZERO_DATA;
      d_out            <= ZERO_DATA;
      k_out            <= ZERO_DATA;
      u_out            <= ZERO_DATA;
      v_out            <= ZERO_DATA;
      b_out            <= ZERO_DATA;
      idx_i            <= 0;
      idx_k            <= 0;
      idx_l            <= 0;
      idx_m            <= 0;
      idx_p            <= 0;
      idx_s            <= 0;
      idx_t            <= 0;
      idx_x            <= 0;
      len_t            <= 0;
      len_x            <= 0;
      len_w            <= 0;
      len_l            <= 0;
      len_r            <= 0;
      len_s            <= 0;
      len_m            <= 0;
      count_x          <= 0;
      pos_x_1          <= 0;
      count_r          <= 0;
      pos_r_1          <= 0;
      pos_r_2          <= 0;
      count_rho        <= 0;
      pos_rho_1        <= 0;
      pos_rho_2        <= 0;
      count_xi         <= 0;
      pos_xi_1         <= 0;
      count_h          <= 0;
      pos_h_1          <= 0;
      count_a          <= 0;
      pos_a_1          <= 0;
      count_i          <= 0;
      pos_i_1          <= 0;
      count_s          <= 0;
      pos_s_1          <= 0;
    elsif rising_edge(clk) then
      ready            <= '0';
      x_out_t_enable   <= '0';
      x_out_x_enable   <= '0';
      r_out_t_enable   <= '0';
      r_out_i_enable   <= '0';
      r_out_k_enable   <= '0';
      rho_out_t_enable <= '0';
      rho_out_i_enable <= '0';
      rho_out_m_enable <= '0';
      xi_out_t_enable  <= '0';
      xi_out_s_enable  <= '0';
      h_out_t_enable   <= '0';
      h_out_l_enable   <= '0';
      a_out_t_enable   <= '0';
      a_out_l_enable   <= '0';
      i_out_t_enable   <= '0';
      i_out_l_enable   <= '0';
      s_out_t_enable   <= '0';
      s_out_l_enable   <= '0';
      w_out_l_enable   <= '0';
      w_out_x_enable   <= '0';
      k_out_l_enable   <= '0';
      k_out_i_enable   <= '0';
      k_out_k_enable   <= '0';
      d_out_l_enable   <= '0';
      d_out_i_enable   <= '0';
      d_out_m_enable   <= '0';
      u_out_l_enable   <= '0';
      u_out_p_enable   <= '0';
      v_out_l_enable   <= '0';
      v_out_s_enable   <= '0';
      b_out_l_enable   <= '0';

      case state is

        when STATE_STARTER =>

          if (start = '1') then
            len_t <= to_integer(unsigned(size_t_in));
            len_x <= to_integer(unsigned(size_x_in));
            len_w <= to_integer(unsigned(size_w_in));
            len_l <= to_integer(unsigned(size_l_in));
            len_r <= to_integer(unsigned(size_r_in));
            len_s <= to_integer(unsigned(size_s_in));
            len_m <= to_integer(unsigned(size_m_in));
            idx_i <= 0;
            idx_k <= 0;
            idx_l <= 0;
            idx_m <= 0;
            idx_p <= 0;
            idx_s <= 0;
            idx_t <= 0;
            idx_x <= 0;
            if (to_integer(unsigned(size_t_in)) = 0 or to_integer(unsigned(size_x_in)) = 0 or to_integer(unsigned(size_w_in)) = 0 or to_integer(unsigned(size_l_in)) = 0 or to_integer(unsigned(size_r_in)) = 0 or to_integer(unsigned(size_s_in)) = 0 or to_integer(unsigned(size_m_in)) = 0) then
              ready <= '1';
            else
              count_x          <= 0;
              pos_x_1          <= 0;
              x_out_t_enable   <= '1';
              x_out_x_enable   <= '1';
              count_r          <= 0;
              pos_r_1          <= 0;
              pos_r_2          <= 0;
              r_out_t_enable   <= '1';
              r_out_i_enable   <= '1';
              r_out_k_enable   <= '1';
              count_rho        <= 0;
              pos_rho_1        <= 0;
              pos_rho_2        <= 0;
              rho_out_t_enable <= '1';
              rho_out_i_enable <= '1';
              rho_out_m_enable <= '1';
              count_xi         <= 0;
              pos_xi_1         <= 0;
              xi_out_t_enable  <= '1';
              xi_out_s_enable  <= '1';
              count_h          <= 0;
              pos_h_1          <= 0;
              h_out_t_enable   <= '1';
              h_out_l_enable   <= '1';
              count_a          <= 0;
              pos_a_1          <= 0;
              a_out_t_enable   <= '1';
              a_out_l_enable   <= '1';
              count_i          <= 0;
              pos_i_1          <= 0;
              i_out_t_enable   <= '1';
              i_out_l_enable   <= '1';
              count_s          <= 0;
              pos_s_1          <= 0;
              s_out_t_enable   <= '1';
              s_out_l_enable   <= '1';
              state            <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if (count_x < len_t * len_x and x_in_x_enable = '1' and (x_in_t_enable = '1' or pos_x_1 /= 0)) then
            x_buf(count_x) <= x_in;
            count_x        <= count_x + 1;
            if (count_x + 1 < len_t * len_x) then
              if (pos_x_1 + 1 = len_x) then
                x_out_t_enable <= '1';
              end if;
              x_out_x_enable <= '1';
            end if;
            if (pos_x_1 + 1 = len_x) then
              pos_x_1 <= 0;
            else
              pos_x_1 <= pos_x_1 + 1;
            end if;
          end if;
          if (count_r < len_t * len_r * len_w and r_in_k_enable = '1' and (r_in_t_enable = '1' or pos_r_1 /= 0 or pos_r_2 /= 0) and (r_in_i_enable = '1' or pos_r_2 /= 0)) then
            r_buf(count_r) <= r_in;
            count_r        <= count_r + 1;
            if (count_r + 1 < len_t * len_r * len_w) then
              if (pos_r_1 + 1 = len_r and pos_r_2 + 1 = len_w) then
                r_out_t_enable <= '1';
              end if;
              if (pos_r_2 + 1 = len_w) then
                r_out_i_enable <= '1';
              end if;
              r_out_k_enable <= '1';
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
          if (count_rho < len_t * len_r * len_m and rho_in_m_enable = '1' and (rho_in_t_enable = '1' or pos_rho_1 /= 0 or pos_rho_2 /= 0) and (rho_in_i_enable = '1' or pos_rho_2 /= 0)) then
            rho_buf(count_rho) <= rho_in;
            count_rho          <= count_rho + 1;
            if (count_rho + 1 < len_t * len_r * len_m) then
              if (pos_rho_1 + 1 = len_r and pos_rho_2 + 1 = len_m) then
                rho_out_t_enable <= '1';
              end if;
              if (pos_rho_2 + 1 = len_m) then
                rho_out_i_enable <= '1';
              end if;
              rho_out_m_enable <= '1';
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
          if (count_xi < len_t * len_s and xi_in_s_enable = '1' and (xi_in_t_enable = '1' or pos_xi_1 /= 0)) then
            xi_buf(count_xi) <= xi_in;
            count_xi         <= count_xi + 1;
            if (count_xi + 1 < len_t * len_s) then
              if (pos_xi_1 + 1 = len_s) then
                xi_out_t_enable <= '1';
              end if;
              xi_out_s_enable <= '1';
            end if;
            if (pos_xi_1 + 1 = len_s) then
              pos_xi_1 <= 0;
            else
              pos_xi_1 <= pos_xi_1 + 1;
            end if;
          end if;
          if (count_h < len_t * len_l and h_in_l_enable = '1' and (h_in_t_enable = '1' or pos_h_1 /= 0)) then
            h_buf(count_h) <= h_in;
            count_h        <= count_h + 1;
            if (count_h + 1 < len_t * len_l) then
              if (pos_h_1 + 1 = len_l) then
                h_out_t_enable <= '1';
              end if;
              h_out_l_enable <= '1';
            end if;
            if (pos_h_1 + 1 = len_l) then
              pos_h_1 <= 0;
            else
              pos_h_1 <= pos_h_1 + 1;
            end if;
          end if;
          if (count_a < len_t * len_l and a_in_l_enable = '1' and (a_in_t_enable = '1' or pos_a_1 /= 0)) then
            a_buf(count_a) <= a_in;
            count_a        <= count_a + 1;
            if (count_a + 1 < len_t * len_l) then
              if (pos_a_1 + 1 = len_l) then
                a_out_t_enable <= '1';
              end if;
              a_out_l_enable <= '1';
            end if;
            if (pos_a_1 + 1 = len_l) then
              pos_a_1 <= 0;
            else
              pos_a_1 <= pos_a_1 + 1;
            end if;
          end if;
          if (count_i < len_t * len_l and i_in_l_enable = '1' and (i_in_t_enable = '1' or pos_i_1 /= 0)) then
            i_buf(count_i) <= i_in;
            count_i        <= count_i + 1;
            if (count_i + 1 < len_t * len_l) then
              if (pos_i_1 + 1 = len_l) then
                i_out_t_enable <= '1';
              end if;
              i_out_l_enable <= '1';
            end if;
            if (pos_i_1 + 1 = len_l) then
              pos_i_1 <= 0;
            else
              pos_i_1 <= pos_i_1 + 1;
            end if;
          end if;
          if (count_s < len_t * len_l and s_in_l_enable = '1' and (s_in_t_enable = '1' or pos_s_1 /= 0)) then
            s_buf(count_s) <= s_in;
            count_s        <= count_s + 1;
            if (count_s + 1 < len_t * len_l) then
              if (pos_s_1 + 1 = len_l) then
                s_out_t_enable <= '1';
              end if;
              s_out_l_enable <= '1';
            end if;
            if (pos_s_1 + 1 = len_l) then
              pos_s_1 <= 0;
            else
              pos_s_1 <= pos_s_1 + 1;
            end if;
          end if;
          if (count_x = len_t * len_x and count_r = len_t * len_r * len_w and count_rho = len_t * len_r * len_m and count_xi = len_t * len_s and count_h = len_t * len_l and count_a = len_t * len_l and count_i = len_t * len_l and count_s = len_t * len_l) then
            state <= STATE_DERIVATIVE_DIFFERENCE;
          end if;

        when STATE_DERIVATIVE_DIFFERENCE =>

          if (idx_t = 0) then
            change <= ZERO_DATA;
          else
            change <= fp_sub(s_buf((idx_t * len_l + idx_l)), s_buf(((idx_t - 1) * len_l + idx_l)));
          end if;
          state <= STATE_DERIVATIVE_GATE;

        when STATE_DERIVATIVE_GATE =>

          if (idx_t = 0) then
            delta_buf((idx_t * len_l + idx_l)) <= ZERO_DATA;
          else
            delta_buf((idx_t * len_l + idx_l)) <= fp_mul(fp_mul(change, i_buf((idx_t * len_l + idx_l))), fp_sub(ONE_DATA, fp_mul(a_buf((idx_t * len_l + idx_l)), a_buf((idx_t * len_l + idx_l)))));
          end if;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_t + 1 = len_t) then
              idx_t <= 0;
              state <= STATE_WEIGHT_START;
            else
              idx_t <= idx_t + 1;
              state <= STATE_DERIVATIVE_DIFFERENCE;
            end if;
          else
            idx_l <= idx_l + 1;
            state <= STATE_DERIVATIVE_DIFFERENCE;
          end if;

        when STATE_WEIGHT_START =>

          acc_weight <= ZERO_DATA;
          state      <= STATE_WEIGHT_SUM;

        when STATE_WEIGHT_SUM =>

          acc_weight <= fp_add(acc_weight, fp_mul(delta_buf((idx_t * len_l + idx_l)), x_buf((idx_t * len_x + idx_x))));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= STATE_WEIGHT_STORE;
          else
            idx_t <= idx_t + 1;
          end if;

        when STATE_WEIGHT_STORE =>

          w_out <= acc_weight;
          if (idx_x = 0) then
            w_out_l_enable <= '1';
          end if;
          w_out_x_enable <= '1';
          if (idx_x + 1 = len_x) then
            idx_x <= 0;
            if (idx_l + 1 = len_l) then
              idx_l <= 0;
              state <= STATE_READ_START;
            else
              idx_l <= idx_l + 1;
              state <= STATE_WEIGHT_START;
            end if;
          else
            idx_x <= idx_x + 1;
            state <= STATE_WEIGHT_START;
          end if;

        when STATE_READ_START =>

          acc_read <= ZERO_DATA;
          state    <= STATE_READ_SUM;

        when STATE_READ_SUM =>

          acc_read <= fp_add(acc_read, fp_mul(delta_buf((idx_t * len_l + idx_l)), r_buf(((idx_t * len_r + idx_i) * len_w + idx_k))));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= STATE_READ_STORE;
          else
            idx_t <= idx_t + 1;
          end if;

        when STATE_READ_STORE =>

          k_out <= acc_read;
          if (idx_i = 0 and idx_k = 0) then
            k_out_l_enable <= '1';
          end if;
          if (idx_k = 0) then
            k_out_i_enable <= '1';
          end if;
          k_out_k_enable <= '1';
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              if (idx_l + 1 = len_l) then
                idx_l <= 0;
                state <= STATE_INTERFACE_START;
              else
                idx_l <= idx_l + 1;
                state <= STATE_READ_START;
              end if;
            else
              idx_i <= idx_i + 1;
              state <= STATE_READ_START;
            end if;
          else
            idx_k <= idx_k + 1;
            state <= STATE_READ_START;
          end if;

        when STATE_INTERFACE_START =>

          acc_interface <= ZERO_DATA;
          state         <= STATE_INTERFACE_SUM;

        when STATE_INTERFACE_SUM =>

          acc_interface <= fp_add(acc_interface, fp_mul(delta_buf((idx_t * len_l + idx_l)), rho_buf(((idx_t * len_r + idx_i) * len_m + idx_m))));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= STATE_INTERFACE_STORE;
          else
            idx_t <= idx_t + 1;
          end if;

        when STATE_INTERFACE_STORE =>

          d_out <= acc_interface;
          if (idx_i = 0 and idx_m = 0) then
            d_out_l_enable <= '1';
          end if;
          if (idx_m = 0) then
            d_out_i_enable <= '1';
          end if;
          d_out_m_enable <= '1';
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              if (idx_l + 1 = len_l) then
                idx_l <= 0;
                state <= STATE_CONTEXT_START;
              else
                idx_l <= idx_l + 1;
                state <= STATE_INTERFACE_START;
              end if;
            else
              idx_i <= idx_i + 1;
              state <= STATE_INTERFACE_START;
            end if;
          else
            idx_m <= idx_m + 1;
            state <= STATE_INTERFACE_START;
          end if;

        when STATE_CONTEXT_START =>

          acc_context <= ZERO_DATA;
          state       <= STATE_CONTEXT_SUM;

        when STATE_CONTEXT_SUM =>

          acc_context <= fp_add(acc_context, fp_mul(delta_buf((idx_t * len_l + idx_l)), xi_buf((idx_t * len_s + idx_s))));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= STATE_CONTEXT_STORE;
          else
            idx_t <= idx_t + 1;
          end if;

        when STATE_CONTEXT_STORE =>

          v_out <= acc_context;
          if (idx_s = 0) then
            v_out_l_enable <= '1';
          end if;
          v_out_s_enable <= '1';
          if (idx_s + 1 = len_s) then
            idx_s <= 0;
            if (idx_l + 1 = len_l) then
              idx_l <= 0;
              state <= STATE_BIAS_START;
            else
              idx_l <= idx_l + 1;
              state <= STATE_CONTEXT_START;
            end if;
          else
            idx_s <= idx_s + 1;
            state <= STATE_CONTEXT_START;
          end if;

        when STATE_BIAS_START =>

          acc_bias <= ZERO_DATA;
          state    <= STATE_BIAS_SUM;

        when STATE_BIAS_SUM =>

          acc_bias <= fp_add(acc_bias, delta_buf((idx_t * len_l + idx_l)));
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= STATE_BIAS_STORE;
          else
            idx_t <= idx_t + 1;
          end if;

        when STATE_BIAS_STORE =>

          b_out          <= acc_bias;
          b_out_l_enable <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_RECURRENT_START;
          else
            idx_l <= idx_l + 1;
            state <= STATE_BIAS_START;
          end if;

        when STATE_RECURRENT_START =>

          acc_recurrent <= ZERO_DATA;
          state         <= STATE_RECURRENT_SUM;

        when STATE_RECURRENT_SUM =>

          if (idx_t > 0) then
            acc_recurrent <= fp_add(acc_recurrent, fp_mul(delta_buf((idx_t * len_l + idx_l)), h_buf(((idx_t - 1) * len_l + idx_p))));
          end if;
          if (idx_t + 1 = len_t) then
            idx_t <= 0;
            state <= STATE_RECURRENT_STORE;
          else
            idx_t <= idx_t + 1;
          end if;

        when STATE_RECURRENT_STORE =>

          u_out <= acc_recurrent;
          if (idx_p = 0) then
            u_out_l_enable <= '1';
          end if;
          u_out_p_enable <= '1';
          if (idx_p + 1 = len_l) then
            idx_p <= 0;
            if (idx_l + 1 = len_l) then
              idx_l <= 0;
              state <= STATE_STARTER;
              ready <= '1';
            else
              idx_l <= idx_l + 1;
              state <= STATE_RECURRENT_START;
            end if;
          else
            idx_p <= idx_p + 1;
            state <= STATE_RECURRENT_START;
          end if;

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_activation_trainer_architecture;
