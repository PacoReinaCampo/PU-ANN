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

-- Coordinate sample transfers for the attention network layer norm.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_layer_norm is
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
end entity accelerator_layer_norm;

-- Buffer incoming samples and sequence computation and result transfers.

architecture accelerator_layer_norm_architecture of accelerator_layer_norm is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Normalize H_IN over L features. XI_IN and B_IN carry L scale and offset samples.
  -- Use population variance and epsilon = 1e-5.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.
  -- Stream L samples on H_IN after START. H_OUT_ENABLE only qualifies results.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Maximum dimension representable by the control field.
  constant MAX_DIM : positive := 2 ** CONTROL_SIZE - 1;

  -- Small offset added to the variance before normalization.
  constant EPSILON : ann_word_t := x"3EE4F8B588E368F1";

  -- Control phases for accepting requests and producing results.

  type controller_fsm_t is (
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAR,
    STATE_SUM,
    STATE_MEAN,
    STATE_VARIANCE,
    STATE_SCALE,
    STATE_OUTPUT
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state    : controller_fsm_t;
  signal len_l    : natural range 0 to MAX_DIM;
  signal idx_l    : natural range 0 to MAX_DIM;
  signal count_h  : natural range 0 to MAX_DIM;
  signal count_b  : natural range 0 to MAX_DIM;
  signal count_xi : natural range 0 to MAX_DIM;

  -- Reduction accumulators and buffered samples for normalization.
  signal total       : ann_word_t;
  signal length_fp   : ann_word_t;
  signal mean        : ann_word_t;
  signal square_sum  : ann_word_t;
  signal inverse_std : ann_word_t;
  signal h_buf       : ann_buffer_t(0 to MAX_DIM - 1);
  signal b_buf       : ann_buffer_t(0 to MAX_DIM - 1);
  signal xi_buf      : ann_buffer_t(0 to MAX_DIM - 1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Unused projections on the common controller interface.
  w_out <= (others => '0');
  d_out <= (others => '0');
  k_out <= (others => '0');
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
      b_out            <= ZERO_DATA;
      h_out            <= ZERO_DATA;
      idx_l            <= 0;
      len_l            <= 0;
      count_h          <= 0;
      count_b          <= 0;
      count_xi         <= 0;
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
            len_l <= to_integer(unsigned(size_l_in));
            idx_l <= 0;
            if (to_integer(unsigned(size_l_in)) = 0) then
              ready <= '1';
            else
              count_h       <= 0;
              count_b       <= 0;
              b_out_enable  <= '1';
              count_xi      <= 0;
              xi_out_enable <= '1';
              state         <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if (count_h < len_l and h_in_enable = '1') then
            h_buf(count_h) <= h_in;
            count_h        <= count_h + 1;
          end if;
          if (count_b < len_l and b_in_enable = '1') then
            b_buf(count_b) <= b_in;
            count_b        <= count_b + 1;
            b_out          <= b_in;
            if (count_b + 1 < len_l) then
              b_out_enable <= '1';
            end if;
          end if;
          if (count_xi < len_l and xi_in_enable = '1') then
            xi_buf(count_xi) <= xi_in;
            count_xi         <= count_xi + 1;
            if (count_xi + 1 < len_l) then
              xi_out_enable <= '1';
            end if;
          end if;
          if (count_h = len_l and count_b = len_l and count_xi = len_l) then
            state <= STATE_CLEAR;
          end if;

        when STATE_CLEAR =>

          total      <= ZERO_DATA;
          length_fp  <= ZERO_DATA;
          square_sum <= ZERO_DATA;
          state      <= STATE_SUM;

        when STATE_SUM =>

          total     <= fp_add(total, h_buf(idx_l));
          length_fp <= fp_add(length_fp, ONE_DATA);
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_MEAN;
          else
            idx_l <= idx_l + 1;
          end if;

        when STATE_MEAN =>

          mean  <= fp_div(total, length_fp);
          state <= STATE_VARIANCE;

        when STATE_VARIANCE =>

          square_sum <= fp_add(square_sum, fp_mul(fp_sub(h_buf(idx_l), mean), fp_sub(h_buf(idx_l), mean)));
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_SCALE;
          else
            idx_l <= idx_l + 1;
          end if;

        when STATE_SCALE =>

          inverse_std <= fp_div(ONE_DATA, fp_sqrt(fp_add(fp_div(square_sum, length_fp), EPSILON)));
          state       <= STATE_OUTPUT;

        when STATE_OUTPUT =>

          h_out        <= fp_add(fp_mul(fp_mul(fp_sub(h_buf(idx_l), mean), inverse_std), xi_buf(idx_l)), b_buf(idx_l));
          h_out_enable <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_STARTER;
            ready <= '1';
          else
            idx_l <= idx_l + 1;
          end if;

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_layer_norm_architecture;
