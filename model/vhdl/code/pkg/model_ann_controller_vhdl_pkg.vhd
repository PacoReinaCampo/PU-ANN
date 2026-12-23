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

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use ieee.math_real.all;
  use ieee.float_pkg.all;
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;

-- Group the ANN controller interface declarations for use by dependent design units.
package model_ann_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- COMPONENTS
  ------------------------------------------------------------------------------

  component model_masked_multi_head_attention is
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
  end component;

  component model_masked_scaled_dot_product_attention is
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
  end component;

  component model_multi_head_attention is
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
  end component;

  component model_scaled_dot_product_attention is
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
  end component;

  ------------------------------------------------------------------------------
  -- INPUTS
  ------------------------------------------------------------------------------

  component model_inputs_vector is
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
  end component;

  component model_keys_vector is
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
  end component;

  component model_queries_vector is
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
  end component;

  component model_values_vector is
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
  end component;

  ------------------------------------------------------------------------------
  -- FUNCTIONS
  ------------------------------------------------------------------------------

  component model_layer_norm is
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
  end component;

  component model_positional_encoding is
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
  end component;

  ------------------------------------------------------------------------------
  -- CONTROLLER
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- FNN
  ------------------------------------------------------------------------------

  component model_fnn is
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
  end component;

  ------------------------------------------------------------------------------
  -- LSTM
  ------------------------------------------------------------------------------

  component model_lstm is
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
  end component;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  component model_controller is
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
  end component;

  component model_decoder is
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
  end component;

  component model_encoder is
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
  end component;

  component model_trainer_vector_differentiation is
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

      x_in_t_enable : in    std_logic; -- for t in 0 to T-1
      x_in_l_enable : in    std_logic; -- for l in 0 to L-1

      x_out_t_enable : out   std_logic; -- for t in 0 to T-1
      x_out_l_enable : out   std_logic; -- for l in 0 to L-1

      y_out_t_enable : out   std_logic; -- for l in 0 to T-1
      y_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- Active dimension lengths.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Length parameter at the datapath width.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input sample for the current step.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Network output sample.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_trainer_matrix_differentiation is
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

      x_in_t_enable : in    std_logic; -- for t in 0 to T-1
      x_in_i_enable : in    std_logic; -- for i in 0 to R-1
      x_in_l_enable : in    std_logic; -- for l in 0 to L-1

      x_out_t_enable : out   std_logic; -- for t in 0 to T-1
      x_out_i_enable : out   std_logic; -- for i in 0 to R-1
      x_out_l_enable : out   std_logic; -- for l in 0 to L-1

      y_out_t_enable : out   std_logic; -- for l in 0 to T-1
      y_out_i_enable : out   std_logic; -- for i in 0 to R-1
      y_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- Active dimension lengths.
      size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Length parameter at the datapath width.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input sample for the current step.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Network output sample.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- Binary64 arithmetic for the ANN streams.

  subtype ann_word_t is std_logic_vector(63 downto 0);

  -- Contiguous binary64 words with bounds supplied by the caller.

  type ann_buffer_t is array(natural range <>) of ann_word_t;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- COMPONENTS
  ------------------------------------------------------------------------------

  -- Combine projected attention heads using the supplied mask.

  function function_model_masked_multi_head_attention (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- M matrix entries for the active range.
    matrix_m_input : matrix_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- X matrix entries for the active range.
    matrix_x_input : matrix_buffer
  ) return matrix_buffer;

  -- Apply the additive mask before normalizing the scaled scores.

  function function_model_masked_scaled_dot_product_attention (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Keys and associated addressing or attention data.
    matrix_k_input : matrix_buffer;
    matrix_q_input : matrix_buffer;
    matrix_v_input : matrix_buffer;

    -- M matrix entries for the active range.
    matrix_m_input : matrix_buffer;

    -- X matrix entries for the active range.
    matrix_x_input : matrix_buffer
  ) return matrix_buffer;

  -- Combine projected attention heads without an input mask.

  function function_model_multi_head_attention (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- X matrix entries for the active range.
    matrix_x_input : matrix_buffer
  ) return matrix_buffer;

  -- Use scaled query and key products to weight the values.

  function function_model_scaled_dot_product_attention (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- X matrix entries for the active range.
    matrix_x_input : matrix_buffer
  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- INPUTS
  ------------------------------------------------------------------------------

  -- Combine input and context contributions into the embedding.

  function function_model_inputs_vector (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_p_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;

    -- Input samples and associated context arrays.
    tensor_x_input   : tensor_buffer;
    array4_r_input   : array4_buffer_t;
    tensor_xi_input  : tensor_buffer;
    array4_rho_input : array4_buffer_t
  ) return tensor_buffer;

  -- Project the input features into keys.

  function function_model_keys_vector (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Keys and associated addressing or attention data.
    matrix_k_input : matrix_buffer;
    matrix_x_input : matrix_buffer
  ) return matrix_buffer;

  -- Project the input features into queries.

  function function_model_queries_vector (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    matrix_x_input : matrix_buffer;
    matrix_q_input : matrix_buffer
  ) return matrix_buffer;

  -- Project the input features into values.

  function function_model_values_vector (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    matrix_x_input : matrix_buffer;
    matrix_v_input : matrix_buffer
  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- FUNCTIONS
  ------------------------------------------------------------------------------

  -- Normalize layer activations with the supplied scale and offset.

  function function_model_layer_norm (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Activations and normalization parameters.
    matrix_z_input     : matrix_buffer;
    matrix_gamma_input : matrix_buffer;
    matrix_beta_input  : matrix_buffer
  ) return matrix_buffer;

  -- Generate paired sine and cosine channels from the position tensor.

  function function_model_positional_encoding (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input samples and associated context arrays.
    tensor_x_input  : tensor_buffer;
    tensor_pe_input : tensor_buffer
  ) return tensor_buffer;

  ------------------------------------------------------------------------------
  -- FNN
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Evaluate the convolutional FNN controller for one update.

  function function_model_fnn_convolutional_controller (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer
  ) return vector_buffer;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Evaluate the standard FNN controller for one update.

  function function_model_fnn_standard_controller (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer
  ) return vector_buffer;

  ------------------------------------------------------------------------------
  -- LSTM
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Evaluate the convolutional LSTM controller for one update.

  function function_model_lstm_convolutional_controller (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer
  ) return vector_buffer;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Evaluate the standard LSTM controller for one update.

  function function_model_lstm_standard_controller (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer
  ) return vector_buffer;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  -- Transform the decoder sequence using the supplied attention operands.

  function function_model_decoder (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- Input samples and associated context arrays.
    tensor_x_input : tensor_buffer;
    tensor_z_input : tensor_buffer
  ) return tensor_buffer;

  -- Transform the input sequence through the encoder layers.

  function function_model_encoder (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X tensor entries for the active range.
    tensor_x_input : tensor_buffer
  ) return tensor_buffer;

  -- Evaluate the attention controller for the active sequence.

  function function_model_controller (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_p_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- Input-side projection weights.
    matrix_w_i_input : matrix_buffer;
    tensor_k_i_input : tensor_buffer;
    matrix_v_i_input : matrix_buffer;
    tensor_d_i_input : tensor_buffer;

    -- Input-side sample and context streams.
    tensor_x_i_input   : tensor_buffer;
    array4_r_i_input   : array4_buffer_t;
    tensor_xi_i_input  : tensor_buffer;
    array4_rho_i_input : array4_buffer_t;

    -- Output-side projection weights.
    matrix_w_o_input : matrix_buffer;
    tensor_k_o_input : tensor_buffer;
    matrix_v_o_input : matrix_buffer;
    tensor_d_o_input : tensor_buffer;

    -- Output-side sample and context streams.
    tensor_x_o_input   : tensor_buffer;
    array4_r_o_input   : array4_buffer_t;
    tensor_xi_o_input  : tensor_buffer;
    array4_rho_o_input : array4_buffer_t;

    -- Input coordinates for positional encoding.
    tensor_pe_input : tensor_buffer
  ) return tensor_buffer;

  -- Compare the two floating-point operands in argument order.

  function fp_less (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return boolean;

  -- Compute the floating-point sum.

  function fp_add (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return ann_word_t;

  -- Subtract the second floating-point operand from the first.

  function fp_sub (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return ann_word_t;

  -- Compute the floating-point product.

  function fp_mul (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return ann_word_t;

  -- Divide the first floating-point operand by the second.

  function fp_div (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return ann_word_t;

  -- Compute the square root of a floating-point word.

  function fp_sqrt (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t;

  -- Evaluate the exponential of the negated absolute value.

  function exp_negative (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t;

  -- Evaluate the sigmoid activation.

  function logistic (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t;

  -- Evaluate the hyperbolic tangent activation.

  function fp_tanh (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t;

end package model_ann_controller_vhdl_pkg;

-- Implement the ann controller functions declared above.

package body model_ann_controller_vhdl_pkg is

  -- Convert a packed binary64 word to a real value.

  function decode (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return real is
  begin

    return to_real(to_float(a, float64'high, -float64'low));

  end function;

  -- Encode a real value as a binary64 word.

  function encode (
    -- Real operand before conversion.
    a : real
  ) return ann_word_t is
  begin

    return to_slv(to_float(a, float64'high, -float64'low));

  end function;

  -- Compare the two floating-point operands in argument order.

  function fp_less (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return boolean is
  begin

    return decode(a) < decode(b);

  end function;

  -- Compute the floating-point sum.

  function fp_add (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return ann_word_t is
  begin

    return encode(decode(a) + decode(b));

  end function;

  -- Subtract the second floating-point operand from the first.

  function fp_sub (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return ann_word_t is
  begin

    return encode(decode(a) - decode(b));

  end function;

  -- Compute the floating-point product.

  function fp_mul (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return ann_word_t is
  begin

    return encode(decode(a) * decode(b));

  end function;

  -- Divide the first floating-point operand by the second.

  function fp_div (
    -- Binary64 operands in packed form.
    a : ann_word_t;
    b : ann_word_t
  ) return ann_word_t is
  begin

    if b(62 downto 0) = (62 downto 0 => '0') then return ZERO_DATA; end if;

    return encode(decode(a) / decode(b));

  end function;

  -- Compute the square root of a floating-point word.

  function fp_sqrt (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t is
  begin

    return encode(sqrt(decode(a)));

  end function;

  -- Evaluate gates with a nonpositive exponent to avoid overflow.

  function exp_negative (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t is
  begin

    return encode(exp(-abs(decode(a))));

  end function;

  -- Evaluate the sigmoid activation.

  function logistic (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t is
  begin

    return function_scalar_logistic(a);

  end function;

  -- Evaluate the hyperbolic tangent activation.

  function fp_tanh (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t is
  begin

    return function_scalar_tanh(a);

  end function;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- COMPONENTS
  ------------------------------------------------------------------------------

  -- Buffers hold up to CONTROL_SIZE columns, including concatenated heads.

  function attention_head (
    -- Active extents, projection data and additive mask for attention.
    rows : natural;
    keys : natural;
    vals : natural;
    matrix_query : matrix_buffer;
    matrix_key : matrix_buffer;
    matrix_value : matrix_buffer;
    matrix_mask : matrix_buffer
  ) return matrix_buffer is

    -- Output rows and temporary values for normalization.
    variable matrix_result : matrix_buffer;
    variable vector_score  : vector_buffer;
    variable score         : real;
    variable peak          : real;
    variable total         : real;
    variable weight        : real;

  begin

    matrix_result := (others => (others => ZERO_DATA));
    vector_score  := (others => ZERO_DATA);

    -- The mask is additive. Negative infinity excludes a key from the row.
    if keys = 0 then
      return matrix_result;
    end if;

    for i in 0 to rows - 1 loop

      peak := -1.0e300;

      for j in 0 to rows - 1 loop

        score := 0.0;

        for k in 0 to keys - 1 loop

          score := score + decode(matrix_query(i, k)) * decode(matrix_key(j, k));

        end loop;

        score           := score / sqrt(real(keys)) + decode(matrix_mask(i, j));
        vector_score(j) := encode(score);

        if score > peak then
          peak := score;
        end if;

      end loop;

      -- Subtract the row maximum before exponentiation.
      total := 0.0;

      for j in 0 to rows - 1 loop

        weight          := exp(decode(vector_score(j)) - peak);
        vector_score(j) := encode(weight);
        total           := total + weight;

      end loop;

      if total > 0.0 then

        for v in 0 to vals - 1 loop

          score := 0.0;

          for j in 0 to rows - 1 loop

            score := score + decode(vector_score(j)) * decode(matrix_value(j, v));

          end loop;

          matrix_result(i, v) := encode(score / total);

        end loop;

      end if;

    end loop;

    return matrix_result;

  end function attention_head;

  -- Project keys, queries and values and combine the attention heads.

  function attention_heads (
    -- Active extents, projection data and additive mask for attention.
    rows : natural;
    keys : natural;
    vals : natural;
    features : natural;
    heads : natural;
    tensor_k : tensor_buffer;
    tensor_q : tensor_buffer;
    tensor_v : tensor_buffer;
    matrix_x : matrix_buffer;
    matrix_memory : matrix_buffer;
    matrix_mask : matrix_buffer
  ) return matrix_buffer is

    -- Projected keys, queries and values for the active head.
    variable matrix_key    : matrix_buffer;
    variable matrix_query  : matrix_buffer;
    variable matrix_value  : matrix_buffer;
    variable matrix_head   : matrix_buffer;
    variable matrix_result : matrix_buffer;
    variable q_sum         : real;
    variable k_sum         : real;
    variable v_sum         : real;

  begin

    matrix_key    := (others => (others => ZERO_DATA));
    matrix_query  := (others => (others => ZERO_DATA));
    matrix_value  := (others => (others => ZERO_DATA));
    matrix_head   := (others => (others => ZERO_DATA));
    matrix_result := (others => (others => ZERO_DATA));

    -- Concatenate the projected heads along the last dimension.
    if heads * vals > CONTROL_SIZE then
      return matrix_result;
    end if;

    for h in 0 to heads - 1 loop

      for i in 0 to rows - 1 loop

        for k in 0 to keys - 1 loop

          q_sum := 0.0;
          k_sum := 0.0;

          for d in 0 to features - 1 loop

            q_sum := q_sum + decode(matrix_x(i, d)) * decode(tensor_q(h, d, k));
            k_sum := k_sum + decode(matrix_memory(i, d)) * decode(tensor_k(h, d, k));

          end loop;

          matrix_query(i, k) := encode(q_sum);
          matrix_key(i, k)   := encode(k_sum);

        end loop;

        for v in 0 to vals - 1 loop

          v_sum := 0.0;

          for d in 0 to features - 1 loop

            v_sum := v_sum + decode(matrix_memory(i, d)) * decode(tensor_v(h, d, v));

          end loop;

          matrix_value(i, v) := encode(v_sum);

        end loop;

      end loop;

      matrix_head := attention_head(rows, keys, vals, matrix_query, matrix_key, matrix_value, matrix_mask);

      for i in 0 to rows - 1 loop

        for v in 0 to vals - 1 loop

          matrix_result(i, h * vals + v) := matrix_head(i, v);

        end loop;

      end loop;

    end loop;

    return matrix_result;

  end function attention_heads;

  -- Combine projected attention heads using the supplied mask.

  function function_model_masked_multi_head_attention (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- M matrix entries for the active range.
    matrix_m_input : matrix_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- X matrix entries for the active range.
    matrix_x_input : matrix_buffer
  ) return matrix_buffer is

    -- Concatenated head values and projection workspace.
    variable matrix_heads : matrix_buffer;
    variable width        : natural;

  begin

    matrix_heads := (others => (others => ZERO_DATA));

    width := to_integer(unsigned(size_h_in)) * to_integer(unsigned(size_v_in));

    if width > CONTROL_SIZE then
      return matrix_heads;
    end if;

    matrix_heads := attention_heads(to_integer(unsigned(size_n_in)), to_integer(unsigned(size_k_in)), to_integer(unsigned(size_v_in)),
                                    to_integer(unsigned(size_d_in)), to_integer(unsigned(size_h_in)), tensor_k_input, tensor_q_input, tensor_v_input,
                                    matrix_x_input, matrix_x_input, matrix_m_input);
    return function_matrix_product(size_n_in, std_logic_vector(to_unsigned(width, CONTROL_SIZE)), std_logic_vector(to_unsigned(width, CONTROL_SIZE)), size_d_in, matrix_heads, matrix_w_oh_input);

  end function function_model_masked_multi_head_attention;

  -- Apply the additive mask before normalizing the scaled scores.

  function function_model_masked_scaled_dot_product_attention (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Keys and associated addressing or attention data.
    matrix_k_input : matrix_buffer;
    matrix_q_input : matrix_buffer;
    matrix_v_input : matrix_buffer;

    -- M matrix entries for the active range.
    matrix_m_input : matrix_buffer;

    -- X matrix entries for the active range.
    matrix_x_input : matrix_buffer
  ) return matrix_buffer is

    -- Projected keys, queries and values for the active head.
    variable matrix_key   : matrix_buffer;
    variable matrix_query : matrix_buffer;
    variable matrix_value : matrix_buffer;

  begin

    matrix_key   := (others => (others => ZERO_DATA));
    matrix_query := (others => (others => ZERO_DATA));
    matrix_value := (others => (others => ZERO_DATA));

    matrix_key   := function_model_keys_vector(size_n_in, size_d_in, size_k_in, matrix_k_input, matrix_x_input);
    matrix_query := function_model_queries_vector(size_n_in, size_d_in, size_k_in, matrix_x_input, matrix_q_input);
    matrix_value := function_model_values_vector(size_n_in, size_d_in, size_v_in, matrix_x_input, matrix_v_input);
    return attention_head(to_integer(unsigned(size_n_in)), to_integer(unsigned(size_k_in)), to_integer(unsigned(size_v_in)),
      matrix_query, matrix_key, matrix_value, matrix_m_input);

  end function function_model_masked_scaled_dot_product_attention;

  -- Combine projected attention heads without an input mask.

  function function_model_multi_head_attention (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- X matrix entries for the active range.
    matrix_x_input : matrix_buffer
  ) return matrix_buffer is

    -- Additive mask for the active attention scores.
    variable matrix_mask : matrix_buffer;

  begin

    matrix_mask := (others => (others => ZERO_DATA));

    return function_model_masked_multi_head_attention(size_n_in, size_d_in, size_k_in, size_v_in,
      size_h_in, tensor_k_input, tensor_q_input, tensor_v_input, matrix_mask, matrix_w_oh_input, matrix_x_input);

  end function function_model_multi_head_attention;

  -- Use scaled query and key products to weight the values.

  function function_model_scaled_dot_product_attention (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- X matrix entries for the active range.
    matrix_x_input : matrix_buffer
  ) return matrix_buffer is

    -- Additive mask for the active attention scores.
    variable matrix_mask : matrix_buffer;

  begin

    matrix_mask := (others => (others => ZERO_DATA));

    return attention_heads(to_integer(unsigned(size_n_in)), to_integer(unsigned(size_k_in)), to_integer(unsigned(size_v_in)),
      to_integer(unsigned(size_d_in)), to_integer(unsigned(size_h_in)), tensor_k_input, tensor_q_input, tensor_v_input,
      matrix_x_input, matrix_x_input, matrix_mask);

  end function function_model_scaled_dot_product_attention;

  ------------------------------------------------------------------------------
  -- INPUTS
  ------------------------------------------------------------------------------

  -- Combine input and context contributions into the embedding.

  function function_model_inputs_vector (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_p_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;

    -- Input samples and associated context arrays.
    tensor_x_input   : tensor_buffer;
    array4_r_input   : array4_buffer_t;
    tensor_xi_input  : tensor_buffer;
    array4_rho_input : array4_buffer_t
  ) return tensor_buffer is

    -- Output tensor and workspace for the current sequence.
    variable tensor_result : tensor_buffer;
    variable accumulator   : real;

  begin

    tensor_result := (others => (others => (others => ZERO_DATA)));

    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          accumulator := 0.0;

          for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

            accumulator := accumulator + decode(matrix_w_input(d, x)) * decode(tensor_x_input(l, n, x));

          end loop;

          for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

            for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

              accumulator := accumulator + decode(tensor_k_input(i, d, k)) * decode(array4_r_input(l, n, i, k));

            end loop;

            for p in 0 to to_integer(unsigned(size_p_in)) - 1 loop

              accumulator := accumulator + decode(tensor_d_input(i, d, p)) * decode(array4_rho_input(l, n, i, p));

            end loop;

          end loop;

          for j in 0 to to_integer(unsigned(size_s_in)) - 1 loop

            accumulator := accumulator + decode(matrix_v_input(d, j)) * decode(tensor_xi_input(l, n, j));

          end loop;

          tensor_result(l, n, d) := encode(accumulator);

        end loop;

      end loop;

    end loop;

    return tensor_result;

  end function function_model_inputs_vector;

  -- Project the input features into keys.

  function function_model_keys_vector (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Keys and associated addressing or attention data.
    matrix_k_input : matrix_buffer;
    matrix_x_input : matrix_buffer
  ) return matrix_buffer is

    -- Buffered K values returned by the calculation.
    variable matrix_k_output : matrix_buffer;

  begin

    -- K(n;k) = X(n;d)·K(d;k)
    matrix_k_output := function_matrix_product (
                                                size_a_i_in => size_n_in,
                                                size_a_j_in => size_d_in,
                                                size_b_i_in => size_d_in,
                                                size_b_j_in => size_k_in,

                                                matrix_a_input => matrix_x_input,
                                                matrix_b_input => matrix_k_input
                                              );

    return matrix_k_output;

  end function function_model_keys_vector;

  -- Project the input features into queries.

  function function_model_queries_vector (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    matrix_x_input : matrix_buffer;
    matrix_q_input : matrix_buffer
  ) return matrix_buffer is

    -- Buffered Q values returned by the calculation.
    variable matrix_q_output : matrix_buffer;

  begin

    -- Q(n;k) = X(n;d)·Q(d;k)
    matrix_q_output := function_matrix_product (
                                                size_a_i_in => size_n_in,
                                                size_a_j_in => size_d_in,
                                                size_b_i_in => size_d_in,
                                                size_b_j_in => size_k_in,

                                                matrix_a_input => matrix_x_input,
                                                matrix_b_input => matrix_q_input
                                              );

    return matrix_q_output;

  end function function_model_queries_vector;

  -- Project the input features into values.

  function function_model_values_vector (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    matrix_x_input : matrix_buffer;
    matrix_v_input : matrix_buffer
  ) return matrix_buffer is

    -- Buffered V values returned by the calculation.
    variable matrix_v_output : matrix_buffer;

  begin

    -- V(n;v) = X(n;d)·V(d;v)
    matrix_v_output := function_matrix_product (
                                                size_a_i_in => size_n_in,
                                                size_a_j_in => size_d_in,
                                                size_b_i_in => size_d_in,
                                                size_b_j_in => size_v_in,

                                                matrix_a_input => matrix_x_input,
                                                matrix_b_input => matrix_v_input
                                              );

    return matrix_v_output;

  end function function_model_values_vector;

  ------------------------------------------------------------------------------
  -- FUNCTIONS
  ------------------------------------------------------------------------------

  -- Normalize layer activations with the supplied scale and offset.

  function function_model_layer_norm (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Activations and normalization parameters.
    matrix_z_input     : matrix_buffer;
    matrix_gamma_input : matrix_buffer;
    matrix_beta_input  : matrix_buffer
  ) return matrix_buffer is

    -- Output rows and temporary values for normalization.
    variable matrix_result : matrix_buffer;
    variable features      : natural;
    variable mean          : real;
    variable variance      : real;
    variable delta_x       : real;
    variable inverse_std   : real;

  begin

    matrix_result := (others => (others => ZERO_DATA));

    features := to_integer(unsigned(size_d_in));

    if features = 0 then
      return matrix_result;
    end if;

    for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      mean := 0.0;

      for d in 0 to features - 1 loop

        mean := mean + decode(matrix_z_input(n, d));

      end loop;

      mean     := mean / real(features);
      variance := 0.0;

      for d in 0 to features - 1 loop

        delta_x  := decode(matrix_z_input(n, d)) - mean;
        variance := variance + delta_x * delta_x;

      end loop;

      inverse_std := 1.0 / sqrt(variance / real(features) + 1.0e-5);

      for d in 0 to features - 1 loop

        delta_x             := decode(matrix_z_input(n, d)) - mean;
        matrix_result(n, d) := encode(delta_x * inverse_std * decode(matrix_gamma_input(n, d)) + decode(matrix_beta_input(n, d)));

      end loop;

    end loop;

    return matrix_result;

  end function function_model_layer_norm;

  -- Some math_real implementations round sin and cos to single precision.
  -- Reduce to [-pi/2, pi/2] and accumulate the series at binary64 precision.

  function position_wave (
    -- Phase in radians and parity of the positional channel.
    angle : real;
    even_channel : boolean
  ) return real is

    -- Real-valued workspace for the function evaluation.
    variable x     : real;
    variable term  : real;
    variable total : real;
    variable order : natural;

  begin

    x := angle - MATH_2_PI * floor((angle + MATH_PI) / MATH_2_PI);

    if even_channel then
      if x > MATH_PI_OVER_2 then
        x := MATH_PI - x;
      elsif x < -MATH_PI_OVER_2 then
        x := -MATH_PI - x;
      end if;
      term  := x;
      order := 1;
    else
      x    := abs(x);
      term := 1.0;
      if x > MATH_PI_OVER_2 then
        x    := MATH_PI - x;
        term := -1.0;
      end if;
      order := 0;
    end if;

    total := term;

    for i in 1 to 12 loop

      order := order + 2;
      term  := -term * x * x / real(order * (order - 1));
      exit when total + term = total;
      total := total + term;

    end loop;

    return total;

  end function position_wave;

  -- Generate paired sine and cosine channels from the position tensor.

  function function_model_positional_encoding (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input samples and associated context arrays.
    tensor_x_input  : tensor_buffer;
    tensor_pe_input : tensor_buffer
  ) return tensor_buffer is

    -- Output tensor and workspace for the current sequence.
    variable tensor_result : tensor_buffer;
    variable angle         : real;

  begin

    tensor_result := (others => (others => (others => ZERO_DATA)));

    -- Adjacent sine and cosine channels share the same frequency.
    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          angle                  := decode(tensor_pe_input(l, n, d)) / 10000.0 ** (2.0 * real(d / 2) / real(to_integer(unsigned(size_d_in))));
          tensor_result(l, n, d) := encode(position_wave(angle, d mod 2 = 0));

        end loop;

      end loop;

    end loop;

    return tensor_result;

  end function function_model_positional_encoding;

  ------------------------------------------------------------------------------
  -- CONTROLLER
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- FNN
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Evaluate the convolutional FNN controller for one update.

  function function_model_fnn_convolutional_controller (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate vector values between arithmetic steps.
    variable vector_operation_int : vector_buffer;

    -- Buffered Y values returned by the calculation.
    variable vector_y_output : vector_buffer;

  begin

    -- y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    -- W1(m;d)*x(n;d)
    vector_operation_int := function_matrix_vector_convolution (
                                                                size_a_i_in => size_m_in,
                                                                size_a_j_in => size_d_in,
                                                                size_b_in   => size_d_in,

                                                                matrix_a_input => matrix_w1_input,
                                                                vector_b_input => vector_x_input
                                                              );

    -- b1(m)
    vector_operation_int := function_vector_float_adder (
                                                         operation => '0',

                                                         size_in => size_m_in,

                                                         vector_a_input => vector_operation_int,
                                                         vector_b_input => vector_b1_input
                                                       );

    -- sigmoid(.)
    vector_operation_int := function_vector_logistic (
                                                      size_in => size_m_in,

                                                      vector_input => vector_operation_int
                                                    );

    -- W2(d;m)*sigmoid(.)
    vector_operation_int := function_matrix_vector_convolution (
                                                                size_a_i_in => size_d_in,
                                                                size_a_j_in => size_m_in,
                                                                size_b_in   => size_m_in,

                                                                matrix_a_input => matrix_w2_input,
                                                                vector_b_input => vector_operation_int
                                                              );

    -- b2(d)
    vector_y_output := function_vector_float_adder (
                                                    operation => '0',

                                                    size_in => size_d_in,

                                                    vector_a_input => vector_operation_int,
                                                    vector_b_input => vector_b2_input
                                                  );

    return vector_y_output;

  end function function_model_fnn_convolutional_controller;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Evaluate the standard FNN controller for one update.

  function function_model_fnn_standard_controller (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate vector values between arithmetic steps.
    variable vector_operation_int : vector_buffer;

    -- Buffered Y values returned by the calculation.
    variable vector_y_output : vector_buffer;

  begin

    -- y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    -- W1(m;d)·x(n;d)
    vector_operation_int := function_matrix_vector_product (
                                                            size_a_i_in => size_m_in,
                                                            size_a_j_in => size_d_in,
                                                            size_b_in   => size_d_in,

                                                            matrix_a_input => matrix_w1_input,
                                                            vector_b_input => vector_x_input
                                                          );

    -- b1(m)
    vector_operation_int := function_vector_float_adder (
                                                         operation => '0',

                                                         size_in => size_m_in,

                                                         vector_a_input => vector_operation_int,
                                                         vector_b_input => vector_b1_input
                                                       );

    -- sigmoid(.)
    vector_operation_int := function_vector_logistic (
                                                      size_in => size_m_in,

                                                      vector_input => vector_operation_int
                                                    );

    -- W2(d;m)·sigmoid(.)
    vector_operation_int := function_matrix_vector_product (
                                                            size_a_i_in => size_d_in,
                                                            size_a_j_in => size_m_in,
                                                            size_b_in   => size_m_in,

                                                            matrix_a_input => matrix_w2_input,
                                                            vector_b_input => vector_operation_int
                                                          );

    -- b2(d)
    vector_y_output := function_vector_float_adder (
                                                    operation => '0',

                                                    size_in => size_d_in,

                                                    vector_a_input => vector_operation_int,
                                                    vector_b_input => vector_b2_input
                                                  );

    return vector_y_output;

  end function function_model_fnn_standard_controller;

  ------------------------------------------------------------------------------
  -- LSTM
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Evaluate the convolutional LSTM controller for one update.

  function function_model_lstm_convolutional_controller (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate vector values between arithmetic steps.
    variable vector_operation_int : vector_buffer;

    -- Buffered Y values returned by the calculation.
    variable vector_y_output : vector_buffer;

  begin

    -- y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    -- W1(m;d)*x(n;d)
    vector_operation_int := function_matrix_vector_convolution (
                                                                size_a_i_in => size_m_in,
                                                                size_a_j_in => size_d_in,
                                                                size_b_in   => size_d_in,

                                                                matrix_a_input => matrix_w1_input,
                                                                vector_b_input => vector_x_input
                                                              );

    -- b1(m)
    vector_operation_int := function_vector_float_adder (
                                                         operation => '0',

                                                         size_in => size_m_in,

                                                         vector_a_input => vector_operation_int,
                                                         vector_b_input => vector_b1_input
                                                       );

    -- sigmoid(.)
    vector_operation_int := function_vector_logistic (
                                                      size_in => size_m_in,

                                                      vector_input => vector_operation_int
                                                    );

    -- W2(d;m)*sigmoid(.)
    vector_operation_int := function_matrix_vector_convolution (
                                                                size_a_i_in => size_d_in,
                                                                size_a_j_in => size_m_in,
                                                                size_b_in   => size_m_in,

                                                                matrix_a_input => matrix_w2_input,
                                                                vector_b_input => vector_operation_int
                                                              );

    -- b2(d)
    vector_y_output := function_vector_float_adder (
                                                    operation => '0',

                                                    size_in => size_d_in,

                                                    vector_a_input => vector_operation_int,
                                                    vector_b_input => vector_b2_input
                                                  );

    return vector_y_output;

  end function function_model_lstm_convolutional_controller;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Evaluate the standard LSTM controller for one update.

  function function_model_lstm_standard_controller (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate vector values between arithmetic steps.
    variable vector_operation_int : vector_buffer;

    -- Buffered Y values returned by the calculation.
    variable vector_y_output : vector_buffer;

  begin

    -- y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    -- W1(m;d)·x(n;d)
    vector_operation_int := function_matrix_vector_product (
                                                            size_a_i_in => size_m_in,
                                                            size_a_j_in => size_d_in,
                                                            size_b_in   => size_d_in,

                                                            matrix_a_input => matrix_w1_input,
                                                            vector_b_input => vector_x_input
                                                          );

    -- b1(m)
    vector_operation_int := function_vector_float_adder (
                                                         operation => '0',

                                                         size_in => size_m_in,

                                                         vector_a_input => vector_operation_int,
                                                         vector_b_input => vector_b1_input
                                                       );

    -- sigmoid(.)
    vector_operation_int := function_vector_logistic (
                                                      size_in => size_m_in,

                                                      vector_input => vector_operation_int
                                                    );

    -- W2(d;m)·sigmoid(.)
    vector_operation_int := function_matrix_vector_product (
                                                            size_a_i_in => size_d_in,
                                                            size_a_j_in => size_m_in,
                                                            size_b_in   => size_m_in,

                                                            matrix_a_input => matrix_w2_input,
                                                            vector_b_input => vector_operation_int
                                                          );

    -- b2(d)
    vector_y_output := function_vector_float_adder (
                                                    operation => '0',

                                                    size_in => size_d_in,

                                                    vector_a_input => vector_operation_int,
                                                    vector_b_input => vector_b2_input
                                                  );

    return vector_y_output;

  end function function_model_lstm_standard_controller;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  -- Transform the decoder sequence using the supplied attention operands.

  function function_model_decoder (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- Input samples and associated context arrays.
    tensor_x_input : tensor_buffer;
    tensor_z_input : tensor_buffer
  ) return tensor_buffer is

    -- Output tensor and workspace for the current sequence.
    variable tensor_result : tensor_buffer;
    variable matrix_x      : matrix_buffer;
    variable matrix_y      : matrix_buffer;
    variable matrix_gamma  : matrix_buffer;
    variable matrix_beta   : matrix_buffer;
    variable matrix_mask   : matrix_buffer;
    variable vector_x      : vector_buffer;
    variable vector_y      : vector_buffer;
    variable matrix_memory : matrix_buffer;
    variable matrix_zero   : matrix_buffer;
    variable matrix_heads  : matrix_buffer;
    variable width         : natural;

  begin

    tensor_result := (others => (others => (others => ZERO_DATA)));
    matrix_x      := (others => (others => ZERO_DATA));
    matrix_y      := (others => (others => ZERO_DATA));
    matrix_gamma  := (others => (others => ZERO_DATA));
    matrix_beta   := (others => (others => ZERO_DATA));
    matrix_mask   := (others => (others => ZERO_DATA));
    vector_x      := (others => ZERO_DATA);
    vector_y      := (others => ZERO_DATA);
    matrix_memory := (others => (others => ZERO_DATA));
    matrix_zero   := (others => (others => ZERO_DATA));
    matrix_heads  := (others => (others => ZERO_DATA));

    for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

        matrix_gamma(n, d) := ONE_DATA;

      end loop;

    end loop;

    -- Causal self-attention, followed by attention to the encoder output.
    width := to_integer(unsigned(size_h_in)) * to_integer(unsigned(size_v_in));

    if width > CONTROL_SIZE then
      return tensor_result;
    end if;

    for i in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        if j > i then
          matrix_mask(i, j) := encode(-1.0e30);
        end if;

      end loop;

    end loop;

    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          matrix_x(n, d)      := tensor_x_input(l, n, d);
          matrix_memory(n, d) := tensor_z_input(l, n, d);

        end loop;

      end loop;

      matrix_y     := function_model_masked_multi_head_attention(size_n_in, size_d_in, size_k_in, size_v_in,
                                                                 size_h_in, tensor_k_input, tensor_q_input, tensor_v_input, matrix_mask, matrix_w_oh_input, matrix_x);
      matrix_y     := function_matrix_float_adder('0', size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x     := function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);
      matrix_heads := attention_heads(to_integer(unsigned(size_n_in)), to_integer(unsigned(size_k_in)), to_integer(unsigned(size_v_in)),
                                      to_integer(unsigned(size_d_in)), to_integer(unsigned(size_h_in)), tensor_k_input, tensor_q_input, tensor_v_input,
                                      matrix_x, matrix_memory, matrix_zero);
      matrix_y     := function_matrix_product(size_n_in, std_logic_vector(to_unsigned(width, CONTROL_SIZE)), std_logic_vector(to_unsigned(width, CONTROL_SIZE)), size_d_in,
                                              matrix_heads, matrix_w_oh_input);
      matrix_y     := function_matrix_float_adder('0', size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x     := function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);

      -- Apply the feed-forward layer independently to each token.
      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          vector_x(d) := matrix_x(n, d);

        end loop;

        vector_y := function_model_fnn_standard_controller(size_n_in, size_d_in, size_m_in,
                                                           matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, vector_x);

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          matrix_y(n, d) := vector_y(d);

        end loop;

      end loop;

      matrix_y := function_matrix_float_adder('0', size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x := function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          tensor_result(l, n, d) := matrix_x(n, d);

        end loop;

      end loop;

    end loop;

    return tensor_result;

  end function function_model_decoder;

  -- Transform the input sequence through the encoder layers.

  function function_model_encoder (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- X tensor entries for the active range.
    tensor_x_input : tensor_buffer
  ) return tensor_buffer is

    -- Output tensor and workspace for the current sequence.
    variable tensor_result : tensor_buffer;
    variable matrix_x      : matrix_buffer;
    variable matrix_y      : matrix_buffer;
    variable matrix_gamma  : matrix_buffer;
    variable matrix_beta   : matrix_buffer;
    variable matrix_mask   : matrix_buffer;
    variable vector_x      : vector_buffer;
    variable vector_y      : vector_buffer;

  begin

    tensor_result := (others => (others => (others => ZERO_DATA)));
    matrix_x      := (others => (others => ZERO_DATA));
    matrix_y      := (others => (others => ZERO_DATA));
    matrix_gamma  := (others => (others => ZERO_DATA));
    matrix_beta   := (others => (others => ZERO_DATA));
    matrix_mask   := (others => (others => ZERO_DATA));
    vector_x      := (others => ZERO_DATA);
    vector_y      := (others => ZERO_DATA);

    for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

        matrix_gamma(n, d) := ONE_DATA;

      end loop;

    end loop;

    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          matrix_x(n, d) := tensor_x_input(l, n, d);

        end loop;

      end loop;

      matrix_y := function_model_masked_multi_head_attention(size_n_in, size_d_in, size_k_in, size_v_in,
                                                             size_h_in, tensor_k_input, tensor_q_input, tensor_v_input, matrix_mask, matrix_w_oh_input, matrix_x);
      matrix_y := function_matrix_float_adder('0', size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x := function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);

      -- Apply the feed-forward layer independently to each token.
      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          vector_x(d) := matrix_x(n, d);

        end loop;

        vector_y := function_model_fnn_standard_controller(size_n_in, size_d_in, size_m_in,
                                                           matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, vector_x);

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          matrix_y(n, d) := vector_y(d);

        end loop;

      end loop;

      matrix_y := function_matrix_float_adder('0', size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x := function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);

      for n in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        for d in 0 to to_integer(unsigned(size_d_in)) - 1 loop

          tensor_result(l, n, d) := matrix_x(n, d);

        end loop;

      end loop;

    end loop;

    return tensor_result;

  end function function_model_encoder;

  -- Evaluate the attention controller for the active sequence.

  function function_model_controller (
    -- Active dimension lengths for the operation.
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_v_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_h_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_p_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Key, query and value projection tensors.
    tensor_k_input : tensor_buffer;
    tensor_q_input : tensor_buffer;
    tensor_v_input : tensor_buffer;

    -- Output weights for combining attention heads.
    matrix_w_oh_input : matrix_buffer;

    -- Weights and biases for the first layer.
    matrix_w1_input : matrix_buffer;
    vector_b1_input : vector_buffer;

    -- Weights and biases for the second layer.
    matrix_w2_input : matrix_buffer;
    vector_b2_input : vector_buffer;

    -- Input-side projection weights.
    matrix_w_i_input : matrix_buffer;
    tensor_k_i_input : tensor_buffer;
    matrix_v_i_input : matrix_buffer;
    tensor_d_i_input : tensor_buffer;

    -- Input-side sample and context streams.
    tensor_x_i_input   : tensor_buffer;
    array4_r_i_input   : array4_buffer_t;
    tensor_xi_i_input  : tensor_buffer;
    array4_rho_i_input : array4_buffer_t;

    -- Output-side projection weights.
    matrix_w_o_input : matrix_buffer;
    tensor_k_o_input : tensor_buffer;
    matrix_v_o_input : matrix_buffer;
    tensor_d_o_input : tensor_buffer;

    -- Output-side sample and context streams.
    tensor_x_o_input   : tensor_buffer;
    array4_r_o_input   : array4_buffer_t;
    tensor_xi_o_input  : tensor_buffer;
    array4_rho_o_input : array4_buffer_t;

    -- Input coordinates for positional encoding.
    tensor_pe_input : tensor_buffer
  ) return tensor_buffer is

    -- Intermediate tensors for the encoder and decoder.
    variable tensor_i  : tensor_buffer;
    variable tensor_o  : tensor_buffer;
    variable tensor_pe : tensor_buffer;
    variable tensor_z  : tensor_buffer;

  begin

    tensor_i  := (others => (others => (others => ZERO_DATA)));
    tensor_o  := (others => (others => (others => ZERO_DATA)));
    tensor_pe := (others => (others => (others => ZERO_DATA)));
    tensor_z  := (others => (others => (others => ZERO_DATA)));

    tensor_i  := function_model_inputs_vector(size_l_in, size_n_in, size_d_in, size_k_in, size_v_in,
                                              size_x_in, size_w_in, size_r_in, size_p_in, size_s_in, matrix_w_i_input, tensor_k_i_input,
                                              matrix_v_i_input, tensor_d_i_input, tensor_x_i_input, array4_r_i_input, tensor_xi_i_input, array4_rho_i_input);
    tensor_pe := function_model_positional_encoding(size_l_in, size_n_in, size_d_in, tensor_i, tensor_pe_input);
    tensor_i  := function_tensor_float_adder('0', size_l_in, size_n_in, size_d_in, tensor_i, tensor_pe);

    tensor_o  := function_model_inputs_vector(size_l_in, size_n_in, size_d_in, size_k_in, size_v_in,
                                              size_x_in, size_w_in, size_r_in, size_p_in, size_s_in, matrix_w_o_input, tensor_k_o_input,
                                              matrix_v_o_input, tensor_d_o_input, tensor_x_o_input, array4_r_o_input, tensor_xi_o_input, array4_rho_o_input);
    tensor_pe := function_model_positional_encoding(size_l_in, size_n_in, size_d_in, tensor_o, tensor_pe_input);
    tensor_o  := function_tensor_float_adder('0', size_l_in, size_n_in, size_d_in, tensor_o, tensor_pe);

    tensor_z := function_model_encoder(size_l_in, size_n_in, size_d_in, size_m_in, size_k_in, size_v_in,
                                       size_h_in, tensor_k_input, tensor_q_input, tensor_v_input, matrix_w_oh_input,
                                       matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, tensor_i);
    return function_model_decoder(size_l_in, size_n_in, size_d_in, size_m_in, size_k_in, size_v_in,
      size_h_in, tensor_k_input, tensor_q_input, tensor_v_input, matrix_w_oh_input,
      matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, tensor_o, tensor_z);

  end function function_model_controller;

end package body model_ann_controller_vhdl_pkg;
