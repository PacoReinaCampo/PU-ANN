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

-- Coordinate sample transfers for the attention network inputs vector.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_inputs_vector is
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
end entity accelerator_inputs_vector;

-- Buffer incoming samples and sequence computation and result transfers.

architecture accelerator_inputs_vector_architecture of accelerator_inputs_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Input embedding. H_OUT = W_IN * X_IN + B_IN.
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
    STATE_EMBED_START,
    STATE_EMBED_SUM,
    STATE_EMBED_STORE
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state   : controller_fsm_t;
  signal len_x   : natural range 0 to MAX_DIM;
  signal len_l   : natural range 0 to MAX_DIM;
  signal idx_j   : natural range 0 to MAX_DIM;
  signal idx_l   : natural range 0 to MAX_DIM;
  signal count_w : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_w_1 : natural range 0 to MAX_DIM;
  signal count_x : natural range 0 to MAX_DIM;
  signal count_b : natural range 0 to MAX_DIM;

  -- Partial embedding and buffered input terms.
  signal acc_embed : ann_word_t;
  signal w_buf     : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal x_buf     : ann_buffer_t(0 to MAX_DIM - 1);
  signal b_buf     : ann_buffer_t(0 to MAX_DIM - 1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Unused projections on the common controller interface.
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
      w_out            <= ZERO_DATA;
      b_out            <= ZERO_DATA;
      h_out            <= ZERO_DATA;
      idx_j            <= 0;
      idx_l            <= 0;
      len_x            <= 0;
      len_l            <= 0;
      count_w          <= 0;
      pos_w_1          <= 0;
      count_x          <= 0;
      count_b          <= 0;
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
            len_x <= to_integer(unsigned(size_x_in));
            len_l <= to_integer(unsigned(size_l_in));
            idx_j <= 0;
            idx_l <= 0;
            if (to_integer(unsigned(size_x_in)) = 0 or to_integer(unsigned(size_l_in)) = 0) then
              ready <= '1';
            else
              count_w        <= 0;
              pos_w_1        <= 0;
              w_out_l_enable <= '1';
              w_out_x_enable <= '1';
              count_x        <= 0;
              x_out_enable   <= '1';
              count_b        <= 0;
              b_out_enable   <= '1';
              state          <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if (count_w < len_l * len_x and w_in_x_enable = '1' and (w_in_l_enable = '1' or pos_w_1 /= 0)) then
            w_buf(count_w) <= w_in;
            count_w        <= count_w + 1;
            w_out          <= w_in;
            if (count_w + 1 < len_l * len_x) then
              if (pos_w_1 + 1 = len_x) then
                w_out_l_enable <= '1';
              end if;
              w_out_x_enable <= '1';
            end if;
            if (pos_w_1 + 1 = len_x) then
              pos_w_1 <= 0;
            else
              pos_w_1 <= pos_w_1 + 1;
            end if;
          end if;
          if (count_x < len_x and x_in_enable = '1') then
            x_buf(count_x) <= x_in;
            count_x        <= count_x + 1;
            if (count_x + 1 < len_x) then
              x_out_enable <= '1';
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
          if (count_w = len_l * len_x and count_x = len_x and count_b = len_l) then
            state <= STATE_EMBED_START;
          end if;

        when STATE_EMBED_START =>

          acc_embed <= ZERO_DATA;
          state     <= STATE_EMBED_SUM;

        when STATE_EMBED_SUM =>

          acc_embed <= fp_add(acc_embed, fp_mul(w_buf((idx_l * len_x + idx_j)), x_buf(idx_j)));
          if (idx_j + 1 = len_x) then
            idx_j <= 0;
            state <= STATE_EMBED_STORE;
          else
            idx_j <= idx_j + 1;
          end if;

        when STATE_EMBED_STORE =>

          h_out        <= fp_add(acc_embed, b_buf(idx_l));
          h_out_enable <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STATE_STARTER;
            ready <= '1';
          else
            idx_l <= idx_l + 1;
            state <= STATE_EMBED_START;
          end if;

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_inputs_vector_architecture;
