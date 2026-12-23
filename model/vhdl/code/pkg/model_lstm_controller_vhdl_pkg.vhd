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

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;

-- Group the LSTM controller interface declarations for use by dependent design units.
package model_lstm_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Return weight and bias updates together for one training operation.

  type trainer_output_t is record
    -- Weight and bias contributions returned by the trainer.
    matrix_w_output : matrix_buffer;
    tensor_k_output : tensor_buffer;
    matrix_v_output : matrix_buffer;
    tensor_d_output : tensor_buffer;
    matrix_u_output : matrix_buffer;
    vector_b_output : vector_buffer;
  end record trainer_output_t;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component model_activation_gate_vector is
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

      a_out_enable : out   std_logic; -- for l in 0 to L-1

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

      -- Activation result word.
      a_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_activation_trainer is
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
  end component;

  component model_input_gate_vector is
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

      i_out_enable : out   std_logic; -- for l in 0 to L-1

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

      -- Input gate result word.
      i_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_input_trainer is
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
  end component;

  component model_output_gate_vector is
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

      o_out_enable : out   std_logic; -- for l in 0 to L-1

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

      -- Output gate result word.
      o_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_output_trainer is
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

      o_in_t_enable : in    std_logic; -- for t in 0 to T-1
      o_in_l_enable : in    std_logic; -- for l in 0 to L-1

      o_out_t_enable : out   std_logic; -- for t in 0 to T-1
      o_out_l_enable : out   std_logic; -- for l in 0 to L-1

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
      o_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Updated weight and parameter words.
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_forget_gate_vector is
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

      f_out_enable : out   std_logic; -- for l in 0 to L-1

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

      -- Forget gate result word.
      f_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_forget_trainer is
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

      f_in_t_enable : in    std_logic; -- for t in 0 to T-1
      f_in_l_enable : in    std_logic; -- for l in 0 to L-1

      f_out_t_enable : out   std_logic; -- for t in 0 to T-1
      f_out_l_enable : out   std_logic; -- for l in 0 to L-1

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

      -- Forget gate and state operands.
      f_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Updated weight and parameter words.
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_gate_vector is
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

      i_in_enable : in    std_logic; -- for l in 0 to L-1
      f_in_enable : in    std_logic; -- for l in 0 to L-1
      a_in_enable : in    std_logic; -- for l in 0 to L-1

      i_out_enable : out   std_logic; -- for l in 0 to L-1
      f_out_enable : out   std_logic; -- for l in 0 to L-1
      a_out_enable : out   std_logic; -- for l in 0 to L-1

      s_in_enable : in    std_logic; -- for l in 0 to L-1

      s_out_enable : out   std_logic; -- for l in 0 to L-1

      -- Number of elements along the L axis.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Cell state and associated gate operands.
      s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      f_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Updated cell state word.
      s_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_hidden_gate_vector is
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

      s_in_enable : in    std_logic; -- for l in 0 to L-1
      o_in_enable : in    std_logic; -- for l in 0 to L-1

      s_out_enable : out   std_logic; -- for l in 0 to L-1
      o_out_enable : out   std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      -- Number of elements along the L axis.
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Cell state and associated gate operands.
      s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      o_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Hidden state result word.
      h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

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

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  -- Estimate vector changes from consecutive time samples.

  function function_trainer_vector_differentiation (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : matrix_buffer
  ) return matrix_buffer;

  -- Estimate matrix changes from consecutive time samples.

  function function_trainer_matrix_differentiation (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : tensor_buffer
  ) return tensor_buffer;

  ------------------------------------------------------------------------------
  -- Controller
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Compute the activation vector for the convolutional LSTM cell.

  function function_model_activation_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  -- Compute the input vector for the convolutional LSTM cell.

  function function_model_input_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  -- Compute the output vector for the convolutional LSTM cell.

  function function_model_output_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  -- Compute the forget vector for the convolutional LSTM cell.

  function function_model_forget_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  -- Compute the state vector for the convolutional LSTM cell.

  function function_model_state_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_s_input : vector_buffer;
    vector_i_input : vector_buffer;
    vector_f_input : vector_buffer;
    vector_a_input : vector_buffer
  ) return vector_buffer;

  -- Compute the hidden vector for the convolutional LSTM cell.

  function function_model_hidden_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_s_input : vector_buffer;
    vector_o_input : vector_buffer
  ) return vector_buffer;

  -- Evaluate the convolutional LSTM controller for one update.

  function function_model_lstm_convolutional_controller (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the activation vector for the standard LSTM cell.

  function function_model_activation_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  -- Compute the input vector for the standard LSTM cell.

  function function_model_input_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  -- Compute the output vector for the standard LSTM cell.

  function function_model_output_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  -- Compute the forget vector for the standard LSTM cell.

  function function_model_forget_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  -- Compute the state vector for the standard LSTM cell.

  function function_model_state_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_s_input : vector_buffer;
    vector_i_input : vector_buffer;
    vector_f_input : vector_buffer;
    vector_a_input : vector_buffer
  ) return vector_buffer;

  -- Compute the hidden vector for the standard LSTM cell.

  function function_model_hidden_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_s_input : vector_buffer;
    vector_o_input : vector_buffer
  ) return vector_buffer;

  -- Evaluate the standard LSTM controller for one update.

  function function_model_lstm_standard_controller (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer;

  ------------------------------------------------------------------------------
  -- Trainer
  ------------------------------------------------------------------------------

  -- Calculate the W update for the LSTM activation gate.

  function function_model_lstm_activation_w_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- X vector entries for the active range.
    vector_x_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the K update for the LSTM activation gate.

  function function_model_lstm_activation_k_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- R matrix entries for the active range.
    matrix_r_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer;

  -- Calculate the U update for the LSTM activation gate.

  function function_model_lstm_activation_u_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the V update for the LSTM activation gate.

  function function_model_lstm_activation_v_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- XI vector entries for the active range.
    vector_xi_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the D update for the LSTM activation gate.

  function function_model_lstm_activation_d_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- RHO matrix entries for the active range.
    matrix_rho_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer;

  -- Calculate the B update for the LSTM activation gate.

  function function_model_lstm_activation_b_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return vector_buffer;

  -- Collect weight and bias updates for the LSTM activation gate.

  function function_model_lstm_activation_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : matrix_buffer;
    matrix_r_input   : tensor_buffer;
    vector_xi_input  : matrix_buffer;
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return trainer_output_t;

  -- Calculate the W update for the LSTM forget gate.

  function function_model_lstm_forget_w_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- X vector entries for the active range.
    vector_x_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the K update for the LSTM forget gate.

  function function_model_lstm_forget_k_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- R matrix entries for the active range.
    matrix_r_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer;

  -- Calculate the U update for the LSTM forget gate.

  function function_model_lstm_forget_u_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the V update for the LSTM forget gate.

  function function_model_lstm_forget_v_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- XI vector entries for the active range.
    vector_xi_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the D update for the LSTM forget gate.

  function function_model_lstm_forget_d_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- RHO matrix entries for the active range.
    matrix_rho_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer;

  -- Calculate the B update for the LSTM forget gate.

  function function_model_lstm_forget_b_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return vector_buffer;

  -- Collect weight and bias updates for the LSTM forget gate.

  function function_model_lstm_forget_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : matrix_buffer;
    matrix_r_input   : tensor_buffer;
    vector_xi_input  : matrix_buffer;
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return trainer_output_t;

  -- Calculate the W update for the LSTM input gate.

  function function_model_lstm_input_w_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- X vector entries for the active range.
    vector_x_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the K update for the LSTM input gate.

  function function_model_lstm_input_k_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- R matrix entries for the active range.
    matrix_r_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer;

  -- Calculate the U update for the LSTM input gate.

  function function_model_lstm_input_u_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the V update for the LSTM input gate.

  function function_model_lstm_input_v_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- XI vector entries for the active range.
    vector_xi_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the D update for the LSTM input gate.

  function function_model_lstm_input_d_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- RHO matrix entries for the active range.
    matrix_rho_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer;

  -- Calculate the B update for the LSTM input gate.

  function function_model_lstm_input_b_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return vector_buffer;

  -- Collect weight and bias updates for the LSTM input gate.

  function function_model_lstm_input_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : matrix_buffer;
    matrix_r_input   : tensor_buffer;
    vector_xi_input  : matrix_buffer;
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return trainer_output_t;

  -- Calculate the W update for the LSTM output gate.

  function function_model_lstm_output_w_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input : matrix_buffer;
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the K update for the LSTM output gate.

  function function_model_lstm_output_k_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and state samples used in the update.
    matrix_r_input : tensor_buffer;
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return tensor_buffer;

  -- Calculate the U update for the LSTM output gate.

  function function_model_lstm_output_u_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the V update for the LSTM output gate.

  function function_model_lstm_output_v_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and state samples used in the update.
    vector_xi_input : matrix_buffer;
    vector_h_input  : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return matrix_buffer;

  -- Calculate the D update for the LSTM output gate.

  function function_model_lstm_output_d_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and state samples used in the update.
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return tensor_buffer;

  -- Calculate the B update for the LSTM output gate.

  function function_model_lstm_output_b_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return vector_buffer;

  -- Collect weight and bias updates for the LSTM output gate.

  function function_model_lstm_output_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : matrix_buffer;
    matrix_r_input   : tensor_buffer;
    vector_xi_input  : matrix_buffer;
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return trainer_output_t;

end package model_lstm_controller_vhdl_pkg;

-- Implement the lstm controller functions declared above.

package body model_lstm_controller_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  -- Estimate vector changes from consecutive time samples.

  function function_trainer_vector_differentiation (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active vector values.
    variable vector_output : matrix_buffer;

  begin

    -- Data Inputs
    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        if (t = 0) then
          vector_output(t, l) := ZERO_DATA;
        else
          scalar_operation_int := function_scalar_float_adder (
                                                               operation => '1',

                                                               scalar_a_input => vector_input(t, l),
                                                               scalar_b_input => vector_input(t - 1, l)
                                                             );

          vector_output(t, l) := function_scalar_float_multiplier (
                                                                   scalar_a_input => scalar_operation_int,
                                                                   scalar_b_input => length_in
                                                                 );
        end if;

      end loop;

    end loop;

    return vector_output;

  end function function_trainer_vector_differentiation;

  -- Estimate matrix changes from consecutive time samples.

  function function_trainer_matrix_differentiation (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : tensor_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active matrix values.
    variable matrix_output : tensor_buffer;

  begin

    -- Data Inputs
    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

        for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          if (t = 0) then
            matrix_output(t, i, l) := ZERO_DATA;
          else
            scalar_operation_int := function_scalar_float_adder (
                                                                 operation => '1',

                                                                 scalar_a_input => matrix_input(t, i, l),
                                                                 scalar_b_input => matrix_input(t - 1, i, l)
                                                               );

            matrix_output(t, i, l) := function_scalar_float_multiplier (
                                                                        scalar_a_input => scalar_operation_int,
                                                                        scalar_b_input => length_in
                                                                      );
          end if;

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_trainer_matrix_differentiation;

  ------------------------------------------------------------------------------
  -- Controller
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- CONVOLUTIONAL
  ------------------------------------------------------------------------------

  -- Compute the activation vector for the convolutional LSTM cell.

  function function_model_activation_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Convolution terms and partial sums for the gate calculation.
    variable tensor_convolution : matrix_buffer;
    variable matrix_convolution : vector_buffer;
    variable vector_adder       : vector_buffer;

    -- Buffered A values returned by the calculation.
    variable vector_a_output : vector_buffer;

  begin

    -- a(t;l) = tanh(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    -- K(i;l;k)*r(t;i;k)
    tensor_convolution := function_tensor_matrix_convolution (
                                                              size_a_i_in => size_r_in,
                                                              size_a_j_in => size_l_in,
                                                              size_a_k_in => size_w_in,
                                                              size_b_i_in => size_r_in,
                                                              size_b_j_in => size_w_in,

                                                              tensor_a_input => tensor_k_input,
                                                              matrix_b_input => matrix_r_input
                                                            );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_convolution
                                             );

    -- W(l;x)*x(t;x)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_x_in,
                                                              size_b_in   => size_x_in,

                                                              matrix_a_input => matrix_w_input,
                                                              vector_b_input => vector_x_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- V(l;s)*xi(t;s)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_s_in,
                                                              size_b_in   => size_s_in,

                                                              matrix_a_input => matrix_v_input,
                                                              vector_b_input => vector_xi_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- D(i;l;m)*rho(t;i;m)
    tensor_convolution := function_tensor_matrix_convolution (
                                                              size_a_i_in => size_r_in,
                                                              size_a_j_in => size_l_in,
                                                              size_a_k_in => size_m_in,
                                                              size_b_i_in => size_r_in,
                                                              size_b_j_in => size_m_in,

                                                              tensor_a_input => tensor_d_input,
                                                              matrix_b_input => matrix_rho_input
                                                            );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_convolution
                                             );

    -- U(l;l)*h(t-1;l)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_l_in,
                                                              size_b_in   => size_l_in,

                                                              matrix_a_input => matrix_u_input,
                                                              vector_b_input => vector_h_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- tanh(i(t;l))
    vector_a_output := function_vector_tanh (
                                             size_in => size_l_in,

                                             vector_input => vector_adder
                                           );

    return vector_a_output;

  end function function_model_activation_convolutional_gate_vector;

  -- Compute the input vector for the convolutional LSTM cell.

  function function_model_input_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Convolution terms and partial sums for the gate calculation.
    variable tensor_convolution : matrix_buffer;
    variable matrix_convolution : vector_buffer;
    variable vector_adder       : vector_buffer;

    -- Buffered I values returned by the calculation.
    variable vector_i_output : vector_buffer;

  begin

    -- i(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    -- K(i;l;k)*r(t;i;k)
    tensor_convolution := function_tensor_matrix_convolution (
                                                              size_a_i_in => size_r_in,
                                                              size_a_j_in => size_l_in,
                                                              size_a_k_in => size_w_in,
                                                              size_b_i_in => size_r_in,
                                                              size_b_j_in => size_w_in,

                                                              tensor_a_input => tensor_k_input,
                                                              matrix_b_input => matrix_r_input
                                                            );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_convolution
                                             );

    -- W(l;x)*x(t;x)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_x_in,
                                                              size_b_in   => size_x_in,

                                                              matrix_a_input => matrix_w_input,
                                                              vector_b_input => vector_x_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- V(l;s)*xi(t;s)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_s_in,
                                                              size_b_in   => size_s_in,

                                                              matrix_a_input => matrix_v_input,
                                                              vector_b_input => vector_xi_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- D(i;l;m)*rho(t;i;m)
    tensor_convolution := function_tensor_matrix_convolution (
                                                              size_a_i_in => size_r_in,
                                                              size_a_j_in => size_l_in,
                                                              size_a_k_in => size_m_in,
                                                              size_b_i_in => size_r_in,
                                                              size_b_j_in => size_m_in,

                                                              tensor_a_input => tensor_d_input,
                                                              matrix_b_input => matrix_rho_input
                                                            );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_convolution
                                             );

    -- U(l;l)*h(t-1;l)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_l_in,
                                                              size_b_in   => size_l_in,

                                                              matrix_a_input => matrix_u_input,
                                                              vector_b_input => vector_h_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- logistic(i(t;l))
    vector_i_output := function_vector_logistic (
                                                 size_in => size_l_in,

                                                 vector_input => vector_adder
                                               );

    return vector_i_output;

  end function function_model_input_convolutional_gate_vector;

  -- Compute the output vector for the convolutional LSTM cell.

  function function_model_output_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Convolution terms and partial sums for the gate calculation.
    variable tensor_convolution : matrix_buffer;
    variable matrix_convolution : vector_buffer;
    variable vector_adder       : vector_buffer;

    -- Buffered O values returned by the calculation.
    variable vector_o_output : vector_buffer;

  begin

    -- o(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    -- K(i;l;k)*r(t;i;k)
    tensor_convolution := function_tensor_matrix_convolution (
                                                              size_a_i_in => size_r_in,
                                                              size_a_j_in => size_l_in,
                                                              size_a_k_in => size_w_in,
                                                              size_b_i_in => size_r_in,
                                                              size_b_j_in => size_w_in,

                                                              tensor_a_input => tensor_k_input,
                                                              matrix_b_input => matrix_r_input
                                                            );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_convolution
                                             );

    -- W(l;x)*x(t;x)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_x_in,
                                                              size_b_in   => size_x_in,

                                                              matrix_a_input => matrix_w_input,
                                                              vector_b_input => vector_x_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- V(l;s)*xi(t;s)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_s_in,
                                                              size_b_in   => size_s_in,

                                                              matrix_a_input => matrix_v_input,
                                                              vector_b_input => vector_xi_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- D(i;l;m)*rho(t;i;m)
    tensor_convolution := function_tensor_matrix_convolution (
                                                              size_a_i_in => size_r_in,
                                                              size_a_j_in => size_l_in,
                                                              size_a_k_in => size_m_in,
                                                              size_b_i_in => size_r_in,
                                                              size_b_j_in => size_m_in,

                                                              tensor_a_input => tensor_d_input,
                                                              matrix_b_input => matrix_rho_input
                                                            );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_convolution
                                             );

    -- U(l;l)*h(t-1;l)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_l_in,
                                                              size_b_in   => size_l_in,

                                                              matrix_a_input => matrix_u_input,
                                                              vector_b_input => vector_h_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- logistic(o(t;l))
    vector_o_output := function_vector_logistic (
                                                 size_in => size_l_in,

                                                 vector_input => vector_adder
                                               );

    return vector_o_output;

  end function function_model_output_convolutional_gate_vector;

  -- Compute the forget vector for the convolutional LSTM cell.

  function function_model_forget_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Convolution terms and partial sums for the gate calculation.
    variable tensor_convolution : matrix_buffer;
    variable matrix_convolution : vector_buffer;
    variable vector_adder       : vector_buffer;

    -- Buffered F values returned by the calculation.
    variable vector_f_output : vector_buffer;

  begin

    -- f(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    -- K(i;l;k)*r(t;i;k)
    tensor_convolution := function_tensor_matrix_convolution (
                                                              size_a_i_in => size_r_in,
                                                              size_a_j_in => size_l_in,
                                                              size_a_k_in => size_w_in,
                                                              size_b_i_in => size_r_in,
                                                              size_b_j_in => size_w_in,

                                                              tensor_a_input => tensor_k_input,
                                                              matrix_b_input => matrix_r_input
                                                            );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_convolution
                                             );

    -- W(l;x)*x(t;x)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_x_in,
                                                              size_b_in   => size_x_in,

                                                              matrix_a_input => matrix_w_input,
                                                              vector_b_input => vector_x_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- V(l;s)*xi(t;s)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_s_in,
                                                              size_b_in   => size_s_in,

                                                              matrix_a_input => matrix_v_input,
                                                              vector_b_input => vector_xi_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- D(i;l;m)*rho(t;i;m)
    tensor_convolution := function_tensor_matrix_convolution (
                                                              size_a_i_in => size_r_in,
                                                              size_a_j_in => size_l_in,
                                                              size_a_k_in => size_m_in,
                                                              size_b_i_in => size_r_in,
                                                              size_b_j_in => size_m_in,

                                                              tensor_a_input => tensor_d_input,
                                                              matrix_b_input => matrix_rho_input
                                                            );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_convolution
                                             );

    -- U(l;l)*h(t-1;l)
    matrix_convolution := function_matrix_vector_convolution (
                                                              size_a_i_in => size_l_in,
                                                              size_a_j_in => size_l_in,
                                                              size_b_in   => size_l_in,

                                                              matrix_a_input => matrix_u_input,
                                                              vector_b_input => vector_h_input
                                                            );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_convolution
                                               );

    -- logistic(f(t;l))
    vector_f_output := function_vector_logistic (
                                                 size_in => size_l_in,

                                                 vector_input => vector_adder
                                               );

    return vector_f_output;

  end function function_model_forget_convolutional_gate_vector;

  -- Compute the state vector for the convolutional LSTM cell.

  function function_model_state_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_s_input : vector_buffer;
    vector_i_input : vector_buffer;
    vector_f_input : vector_buffer;
    vector_a_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_first_operation_int  : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_second_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Buffered S values returned by the calculation.
    variable vector_s_output : vector_buffer;

  begin

    -- s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

    -- s(t=0;l) = 0

    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      scalar_first_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_f_input(l),
                                                                      scalar_b_input => vector_s_input(l)
                                                                    );

      scalar_second_operation_int := function_scalar_float_multiplier (
                                                                       scalar_a_input => vector_i_input(l),
                                                                       scalar_b_input => vector_a_input(l)
                                                                     );

      vector_s_output(l) := function_scalar_float_adder (
                                                         operation => '1',

                                                         scalar_a_input => scalar_first_operation_int,
                                                         scalar_b_input => scalar_second_operation_int
                                                       );

    end loop;

    return vector_s_output;

  end function function_model_state_convolutional_gate_vector;

  -- Compute the hidden vector for the convolutional LSTM cell.

  function function_model_hidden_convolutional_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_s_input : vector_buffer;
    vector_o_input : vector_buffer
  ) return vector_buffer is

    -- Buffered H values returned by the calculation.
    variable vector_h_output : vector_buffer;

  begin

    -- h(t;l) = o(t;l) o tanh(s(t;l))

    -- h(t=0;l) = 0; h(t;l=0) = 0
    vector_h_output := function_vector_tanh (
                                             size_in => size_l_in,

                                             vector_input => vector_s_input
                                           );

    vector_h_output := function_vector_float_multiplier (
                                                         size_in => size_l_in,

                                                         vector_a_input => vector_o_input,
                                                         vector_b_input => vector_h_output
                                                       );

    return vector_h_output;

  end function function_model_hidden_convolutional_gate_vector;

  -- Evaluate the convolutional LSTM controller for one update.

  function function_model_lstm_convolutional_controller (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Temporary vector operands retained across calculation steps.
    variable vector_a_int : vector_buffer;
    variable vector_f_int : vector_buffer;
    variable vector_i_int : vector_buffer;
    variable vector_o_int : vector_buffer;

    -- Temporary vector operands retained across calculation steps.
    variable vector_s_in_int  : vector_buffer;
    variable vector_s_out_int : vector_buffer;

    -- Buffered H values returned by the calculation.
    variable vector_h_output : vector_buffer;

  begin

    -- VECTOR_ACTIVATION_STATE

    -- a(t;l) = tanh(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
    vector_a_int := function_model_activation_convolutional_gate_vector (
                                                                         size_x_in => size_x_in,
                                                                         size_w_in => size_w_in,
                                                                         size_l_in => size_l_in,
                                                                         size_r_in => size_r_in,
                                                                         size_s_in => size_s_in,
                                                                         size_m_in => size_m_in,

                                                                         matrix_w_input => matrix_w_input,
                                                                         tensor_k_input => tensor_k_input,
                                                                         matrix_u_input => matrix_u_input,
                                                                         matrix_v_input => matrix_v_input,
                                                                         tensor_d_input => tensor_d_input,
                                                                         vector_b_input => vector_b_input,

                                                                         vector_x_input   => vector_x_input,
                                                                         matrix_r_input   => matrix_r_input,
                                                                         vector_xi_input  => vector_xi_input,
                                                                         matrix_rho_input => matrix_rho_input,
                                                                         vector_h_input   => vector_h_input
                                                                       );

    -- VECTOR_FORGET_STATE

    -- f(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
    vector_f_int := function_model_forget_convolutional_gate_vector (
                                                                     size_x_in => size_x_in,
                                                                     size_w_in => size_w_in,
                                                                     size_l_in => size_l_in,
                                                                     size_r_in => size_r_in,
                                                                     size_s_in => size_s_in,
                                                                     size_m_in => size_m_in,

                                                                     matrix_w_input => matrix_w_input,
                                                                     tensor_k_input => tensor_k_input,
                                                                     matrix_u_input => matrix_u_input,
                                                                     matrix_v_input => matrix_v_input,
                                                                     tensor_d_input => tensor_d_input,
                                                                     vector_b_input => vector_b_input,

                                                                     vector_x_input   => vector_x_input,
                                                                     matrix_r_input   => matrix_r_input,
                                                                     vector_xi_input  => vector_xi_input,
                                                                     matrix_rho_input => matrix_rho_input,
                                                                     vector_h_input   => vector_h_input
                                                                   );

    -- VECTOR_INPUT_STATE

    -- i(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
    vector_i_int := function_model_input_convolutional_gate_vector (
                                                                    size_x_in => size_x_in,
                                                                    size_w_in => size_w_in,
                                                                    size_l_in => size_l_in,
                                                                    size_r_in => size_r_in,
                                                                    size_s_in => size_s_in,
                                                                    size_m_in => size_m_in,

                                                                    matrix_w_input => matrix_w_input,
                                                                    tensor_k_input => tensor_k_input,
                                                                    matrix_u_input => matrix_u_input,
                                                                    matrix_v_input => matrix_v_input,
                                                                    tensor_d_input => tensor_d_input,
                                                                    vector_b_input => vector_b_input,

                                                                    vector_x_input   => vector_x_input,
                                                                    matrix_r_input   => matrix_r_input,
                                                                    vector_xi_input  => vector_xi_input,
                                                                    matrix_rho_input => matrix_rho_input,
                                                                    vector_h_input   => vector_h_input
                                                                  );

    -- VECTOR_STATE_STATE

    -- s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)
    -- s(t=0;l) = 0
    vector_s_out_int := function_model_state_convolutional_gate_vector (
                                                                        size_x_in => size_x_in,
                                                                        size_w_in => size_w_in,
                                                                        size_l_in => size_l_in,
                                                                        size_r_in => size_r_in,
                                                                        size_s_in => size_s_in,
                                                                        size_m_in => size_m_in,

                                                                        vector_s_input => vector_s_in_int,
                                                                        vector_i_input => vector_i_int,
                                                                        vector_f_input => vector_f_int,
                                                                        vector_a_input => vector_a_int
                                                                      );

    -- VECTOR_OUTPUT_GATE

    -- o(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))
    vector_o_int := function_model_output_convolutional_gate_vector (
                                                                     size_x_in => size_x_in,
                                                                     size_w_in => size_w_in,
                                                                     size_l_in => size_l_in,
                                                                     size_r_in => size_r_in,
                                                                     size_s_in => size_s_in,
                                                                     size_m_in => size_m_in,

                                                                     matrix_w_input => matrix_w_input,
                                                                     tensor_k_input => tensor_k_input,
                                                                     matrix_u_input => matrix_u_input,
                                                                     matrix_v_input => matrix_v_input,
                                                                     tensor_d_input => tensor_d_input,
                                                                     vector_b_input => vector_b_input,

                                                                     vector_x_input   => vector_x_input,
                                                                     matrix_r_input   => matrix_r_input,
                                                                     vector_xi_input  => vector_xi_input,
                                                                     matrix_rho_input => matrix_rho_input,
                                                                     vector_h_input   => vector_h_input
                                                                   );

    -- VECTOR_HIDDEN_GATE

    -- h(t;l) = o(t;l) o tanh(s(t;l))
    -- h(t=0;l) = 0; h(t;l=0) = 0
    vector_h_output := function_model_hidden_convolutional_gate_vector (
                                                                        size_x_in => size_x_in,
                                                                        size_w_in => size_w_in,
                                                                        size_l_in => size_l_in,
                                                                        size_r_in => size_r_in,
                                                                        size_s_in => size_s_in,
                                                                        size_m_in => size_m_in,

                                                                        vector_s_input => vector_s_out_int,
                                                                        vector_o_input => vector_o_int
                                                                      );

    return vector_h_output;

  end function function_model_lstm_convolutional_controller;

  ------------------------------------------------------------------------------
  -- STANDARD
  ------------------------------------------------------------------------------

  -- Compute the activation vector for the standard LSTM cell.

  function function_model_activation_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Product terms and partial sums for the gate calculation.
    variable tensor_product : matrix_buffer;
    variable matrix_product : vector_buffer;
    variable vector_adder   : vector_buffer;

    -- Buffered A values returned by the calculation.
    variable vector_a_output : vector_buffer;

  begin

    -- a(t;l) = tanh(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    -- K(i;l;k)·r(t;i;k)
    tensor_product := function_tensor_matrix_product (
                                                      size_a_i_in => size_r_in,
                                                      size_a_j_in => size_l_in,
                                                      size_a_k_in => size_w_in,
                                                      size_b_i_in => size_r_in,
                                                      size_b_j_in => size_w_in,

                                                      tensor_a_input => tensor_k_input,
                                                      matrix_b_input => matrix_r_input
                                                    );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_product
                                             );

    -- W(l;x)·x(t;x)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_x_in,
                                                      size_b_in   => size_x_in,

                                                      matrix_a_input => matrix_w_input,
                                                      vector_b_input => vector_x_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- V(l;s)·xi(t;s)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_s_in,
                                                      size_b_in   => size_s_in,

                                                      matrix_a_input => matrix_v_input,
                                                      vector_b_input => vector_xi_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- D(i;l;m)·rho(t;i;m)
    tensor_product := function_tensor_matrix_product (
                                                      size_a_i_in => size_r_in,
                                                      size_a_j_in => size_l_in,
                                                      size_a_k_in => size_m_in,
                                                      size_b_i_in => size_r_in,
                                                      size_b_j_in => size_m_in,

                                                      tensor_a_input => tensor_d_input,
                                                      matrix_b_input => matrix_rho_input
                                                    );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_product
                                             );

    -- U(l;l)·h(t-1;l)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_l_in,
                                                      size_b_in   => size_l_in,

                                                      matrix_a_input => matrix_u_input,
                                                      vector_b_input => vector_h_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- tanh(i(t;l))
    vector_a_output := function_vector_tanh (
                                             size_in => size_l_in,

                                             vector_input => vector_adder
                                           );

    return vector_a_output;

  end function function_model_activation_standard_gate_vector;

  -- Compute the input vector for the standard LSTM cell.

  function function_model_input_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Product terms and partial sums for the gate calculation.
    variable tensor_product : matrix_buffer;
    variable matrix_product : vector_buffer;
    variable vector_adder   : vector_buffer;

    -- Buffered I values returned by the calculation.
    variable vector_i_output : vector_buffer;

  begin

    -- i(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    -- K(i;l;k)·r(t;i;k)
    tensor_product := function_tensor_matrix_product (
                                                      size_a_i_in => size_r_in,
                                                      size_a_j_in => size_l_in,
                                                      size_a_k_in => size_w_in,
                                                      size_b_i_in => size_r_in,
                                                      size_b_j_in => size_w_in,

                                                      tensor_a_input => tensor_k_input,
                                                      matrix_b_input => matrix_r_input
                                                    );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_product
                                             );

    -- W(l;x)·x(t;x)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_x_in,
                                                      size_b_in   => size_x_in,

                                                      matrix_a_input => matrix_w_input,
                                                      vector_b_input => vector_x_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- V(l;s)·xi(t;s)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_s_in,
                                                      size_b_in   => size_s_in,

                                                      matrix_a_input => matrix_v_input,
                                                      vector_b_input => vector_xi_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- D(i;l;m)·rho(t;i;m)
    tensor_product := function_tensor_matrix_product (
                                                      size_a_i_in => size_r_in,
                                                      size_a_j_in => size_l_in,
                                                      size_a_k_in => size_m_in,
                                                      size_b_i_in => size_r_in,
                                                      size_b_j_in => size_m_in,

                                                      tensor_a_input => tensor_d_input,
                                                      matrix_b_input => matrix_rho_input
                                                    );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_product
                                             );

    -- U(l;l)·h(t-1;l)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_l_in,
                                                      size_b_in   => size_l_in,

                                                      matrix_a_input => matrix_u_input,
                                                      vector_b_input => vector_h_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- logistic(i(t;l))
    vector_i_output := function_vector_logistic (
                                                 size_in => size_l_in,

                                                 vector_input => vector_adder
                                               );

    return vector_i_output;

  end function function_model_input_standard_gate_vector;

  -- Compute the output vector for the standard LSTM cell.

  function function_model_output_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Product terms and partial sums for the gate calculation.
    variable tensor_product : matrix_buffer;
    variable matrix_product : vector_buffer;
    variable vector_adder   : vector_buffer;

    -- Buffered O values returned by the calculation.
    variable vector_o_output : vector_buffer;

  begin

    -- o(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    -- K(i;l;k)·r(t;i;k)
    tensor_product := function_tensor_matrix_product (
                                                      size_a_i_in => size_r_in,
                                                      size_a_j_in => size_l_in,
                                                      size_a_k_in => size_w_in,
                                                      size_b_i_in => size_r_in,
                                                      size_b_j_in => size_w_in,

                                                      tensor_a_input => tensor_k_input,
                                                      matrix_b_input => matrix_r_input
                                                    );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_product
                                             );

    -- W(l;x)·x(t;x)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_x_in,
                                                      size_b_in   => size_x_in,

                                                      matrix_a_input => matrix_w_input,
                                                      vector_b_input => vector_x_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- V(l;s)·xi(t;s)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_s_in,
                                                      size_b_in   => size_s_in,

                                                      matrix_a_input => matrix_v_input,
                                                      vector_b_input => vector_xi_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- D(i;l;m)·rho(t;i;m)
    tensor_product := function_tensor_matrix_product (
                                                      size_a_i_in => size_r_in,
                                                      size_a_j_in => size_l_in,
                                                      size_a_k_in => size_m_in,
                                                      size_b_i_in => size_r_in,
                                                      size_b_j_in => size_m_in,

                                                      tensor_a_input => tensor_d_input,
                                                      matrix_b_input => matrix_rho_input
                                                    );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_product
                                             );

    -- U(l;l)·h(t-1;l)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_l_in,
                                                      size_b_in   => size_l_in,

                                                      matrix_a_input => matrix_u_input,
                                                      vector_b_input => vector_h_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- logistic(o(t;l))
    vector_o_output := function_vector_logistic (
                                                 size_in => size_l_in,

                                                 vector_input => vector_adder
                                               );

    return vector_o_output;

  end function function_model_output_standard_gate_vector;

  -- Compute the forget vector for the standard LSTM cell.

  function function_model_forget_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Product terms and partial sums for the gate calculation.
    variable tensor_product : matrix_buffer;
    variable matrix_product : vector_buffer;
    variable vector_adder   : vector_buffer;

    -- Buffered F values returned by the calculation.
    variable vector_f_output : vector_buffer;

  begin

    -- f(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    -- K(i;l;k)·r(t;i;k)
    tensor_product := function_tensor_matrix_product (
                                                      size_a_i_in => size_r_in,
                                                      size_a_j_in => size_l_in,
                                                      size_a_k_in => size_w_in,
                                                      size_b_i_in => size_r_in,
                                                      size_b_j_in => size_w_in,

                                                      tensor_a_input => tensor_k_input,
                                                      matrix_b_input => matrix_r_input
                                                    );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_product
                                             );

    -- W(l;x)·x(t;x)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_x_in,
                                                      size_b_in   => size_x_in,

                                                      matrix_a_input => matrix_w_input,
                                                      vector_b_input => vector_x_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- V(l;s)·xi(t;s)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_s_in,
                                                      size_b_in   => size_s_in,

                                                      matrix_a_input => matrix_v_input,
                                                      vector_b_input => vector_xi_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- D(i;l;m)·rho(t;i;m)
    tensor_product := function_tensor_matrix_product (
                                                      size_a_i_in => size_r_in,
                                                      size_a_j_in => size_l_in,
                                                      size_a_k_in => size_m_in,
                                                      size_b_i_in => size_r_in,
                                                      size_b_j_in => size_m_in,

                                                      tensor_a_input => tensor_d_input,
                                                      matrix_b_input => matrix_rho_input
                                                    );

    vector_adder := function_vector_summation (
                                               size_in   => size_l_in,
                                               length_in => size_r_in,

                                               vector_input => tensor_product
                                             );

    -- U(l;l)·h(t-1;l)
    matrix_product := function_matrix_vector_product (
                                                      size_a_i_in => size_l_in,
                                                      size_a_j_in => size_l_in,
                                                      size_b_in   => size_l_in,

                                                      matrix_a_input => matrix_u_input,
                                                      vector_b_input => vector_h_input
                                                    );

    vector_adder := function_vector_float_adder (
                                                 operation => '0',

                                                 size_in => size_l_in,

                                                 vector_a_input => vector_adder,
                                                 vector_b_input => matrix_product
                                               );

    -- logistic(f(t;l))
    vector_f_output := function_vector_logistic (
                                                 size_in => size_l_in,

                                                 vector_input => vector_adder
                                               );

    return vector_f_output;

  end function function_model_forget_standard_gate_vector;

  -- Compute the state vector for the standard LSTM cell.

  function function_model_state_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_s_input : vector_buffer;
    vector_i_input : vector_buffer;
    vector_f_input : vector_buffer;
    vector_a_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_first_operation_int  : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_second_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Buffered S values returned by the calculation.
    variable vector_s_output : vector_buffer;

  begin

    -- s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

    -- s(t=0;l) = 0

    for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

      scalar_first_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_f_input(l),
                                                                      scalar_b_input => vector_s_input(l)
                                                                    );

      scalar_second_operation_int := function_scalar_float_multiplier (
                                                                       scalar_a_input => vector_i_input(l),
                                                                       scalar_b_input => vector_a_input(l)
                                                                     );

      vector_s_output(l) := function_scalar_float_adder (
                                                         operation => '1',

                                                         scalar_a_input => scalar_first_operation_int,
                                                         scalar_b_input => scalar_second_operation_int
                                                       );

    end loop;

    return vector_s_output;

  end function function_model_state_standard_gate_vector;

  -- Compute the hidden vector for the standard LSTM cell.

  function function_model_hidden_standard_gate_vector (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_s_input : vector_buffer;
    vector_o_input : vector_buffer
  ) return vector_buffer is

    -- Buffered H values returned by the calculation.
    variable vector_h_output : vector_buffer;

  begin

    -- h(t;l) = o(t;l) o tanh(s(t;l))

    -- h(t=0;l) = 0; h(t;l=0) = 0
    vector_h_output := function_vector_tanh (
                                             size_in => size_l_in,

                                             vector_input => vector_s_input
                                           );

    vector_h_output := function_vector_float_multiplier (
                                                         size_in => size_l_in,

                                                         vector_a_input => vector_o_input,
                                                         vector_b_input => vector_h_output
                                                       );

    return vector_h_output;

  end function function_model_hidden_standard_gate_vector;

  -- Evaluate the standard LSTM controller for one update.

  function function_model_lstm_standard_controller (
    -- Active dimension lengths for the operation.
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : matrix_buffer;
    tensor_d_input : tensor_buffer;
    vector_b_input : vector_buffer;

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : vector_buffer;
    matrix_r_input   : matrix_buffer;
    vector_xi_input  : vector_buffer;
    matrix_rho_input : matrix_buffer;
    vector_h_input   : vector_buffer
  ) return vector_buffer is

    -- Temporary vector operands retained across calculation steps.
    variable vector_a_int : vector_buffer;
    variable vector_f_int : vector_buffer;
    variable vector_i_int : vector_buffer;
    variable vector_o_int : vector_buffer;

    -- Temporary vector operands retained across calculation steps.
    variable vector_s_in_int  : vector_buffer;
    variable vector_s_out_int : vector_buffer;

    -- Buffered H values returned by the calculation.
    variable vector_h_output : vector_buffer;

  begin

    -- VECTOR_ACTIVATION_STATE

    -- a(t;l) = tanh(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))
    vector_a_int := function_model_activation_standard_gate_vector (
                                                                    size_x_in => size_x_in,
                                                                    size_w_in => size_w_in,
                                                                    size_l_in => size_l_in,
                                                                    size_r_in => size_r_in,
                                                                    size_s_in => size_s_in,
                                                                    size_m_in => size_m_in,

                                                                    matrix_w_input => matrix_w_input,
                                                                    tensor_k_input => tensor_k_input,
                                                                    matrix_u_input => matrix_u_input,
                                                                    matrix_v_input => matrix_v_input,
                                                                    tensor_d_input => tensor_d_input,
                                                                    vector_b_input => vector_b_input,

                                                                    vector_x_input   => vector_x_input,
                                                                    matrix_r_input   => matrix_r_input,
                                                                    vector_xi_input  => vector_xi_input,
                                                                    matrix_rho_input => matrix_rho_input,
                                                                    vector_h_input   => vector_h_input
                                                                  );

    -- VECTOR_FORGET_STATE

    -- f(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))
    vector_f_int := function_model_forget_standard_gate_vector (
                                                                size_x_in => size_x_in,
                                                                size_w_in => size_w_in,
                                                                size_l_in => size_l_in,
                                                                size_r_in => size_r_in,
                                                                size_s_in => size_s_in,
                                                                size_m_in => size_m_in,

                                                                matrix_w_input => matrix_w_input,
                                                                tensor_k_input => tensor_k_input,
                                                                matrix_u_input => matrix_u_input,
                                                                matrix_v_input => matrix_v_input,
                                                                tensor_d_input => tensor_d_input,
                                                                vector_b_input => vector_b_input,

                                                                vector_x_input   => vector_x_input,
                                                                matrix_r_input   => matrix_r_input,
                                                                vector_xi_input  => vector_xi_input,
                                                                matrix_rho_input => matrix_rho_input,
                                                                vector_h_input   => vector_h_input
                                                              );

    -- VECTOR_INPUT_STATE

    -- i(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))
    vector_i_int := function_model_input_standard_gate_vector (
                                                               size_x_in => size_x_in,
                                                               size_w_in => size_w_in,
                                                               size_l_in => size_l_in,
                                                               size_r_in => size_r_in,
                                                               size_s_in => size_s_in,
                                                               size_m_in => size_m_in,

                                                               matrix_w_input => matrix_w_input,
                                                               tensor_k_input => tensor_k_input,
                                                               matrix_u_input => matrix_u_input,
                                                               matrix_v_input => matrix_v_input,
                                                               tensor_d_input => tensor_d_input,
                                                               vector_b_input => vector_b_input,

                                                               vector_x_input   => vector_x_input,
                                                               matrix_r_input   => matrix_r_input,
                                                               vector_xi_input  => vector_xi_input,
                                                               matrix_rho_input => matrix_rho_input,
                                                               vector_h_input   => vector_h_input
                                                             );

    -- VECTOR_STATE_STATE

    -- s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)
    -- s(t=0;l) = 0
    vector_s_out_int := function_model_state_standard_gate_vector (
                                                                   size_x_in => size_x_in,
                                                                   size_w_in => size_w_in,
                                                                   size_l_in => size_l_in,
                                                                   size_r_in => size_r_in,
                                                                   size_s_in => size_s_in,
                                                                   size_m_in => size_m_in,

                                                                   vector_s_input => vector_s_in_int,
                                                                   vector_i_input => vector_i_int,
                                                                   vector_f_input => vector_f_int,
                                                                   vector_a_input => vector_a_int
                                                                 );

    -- VECTOR_OUTPUT_GATE

    -- o(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))
    vector_o_int := function_model_output_standard_gate_vector (
                                                                size_x_in => size_x_in,
                                                                size_w_in => size_w_in,
                                                                size_l_in => size_l_in,
                                                                size_r_in => size_r_in,
                                                                size_s_in => size_s_in,
                                                                size_m_in => size_m_in,

                                                                matrix_w_input => matrix_w_input,
                                                                tensor_k_input => tensor_k_input,
                                                                matrix_u_input => matrix_u_input,
                                                                matrix_v_input => matrix_v_input,
                                                                tensor_d_input => tensor_d_input,
                                                                vector_b_input => vector_b_input,

                                                                vector_x_input   => vector_x_input,
                                                                matrix_r_input   => matrix_r_input,
                                                                vector_xi_input  => vector_xi_input,
                                                                matrix_rho_input => matrix_rho_input,
                                                                vector_h_input   => vector_h_input
                                                              );

    -- VECTOR_HIDDEN_GATE

    -- h(t;l) = o(t;l) o tanh(s(t;l))
    -- h(t=0;l) = 0; h(t;l=0) = 0
    vector_h_output := function_model_hidden_standard_gate_vector (
                                                                   size_x_in => size_x_in,
                                                                   size_w_in => size_w_in,
                                                                   size_l_in => size_l_in,
                                                                   size_r_in => size_r_in,
                                                                   size_s_in => size_s_in,
                                                                   size_m_in => size_m_in,

                                                                   vector_s_input => vector_s_out_int,
                                                                   vector_o_input => vector_o_int
                                                                 );

    return vector_h_output;

  end function function_model_lstm_standard_controller;

  ------------------------------------------------------------------------------
  -- Trainer
  ------------------------------------------------------------------------------

  -- Calculate the W update for the LSTM activation gate.

  function function_model_lstm_activation_w_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- X vector entries for the active range.
    vector_x_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_da_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered W values returned by the calculation.
    variable matrix_w_output : matrix_buffer;

  begin

    -- da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    matrix_w_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => vector_a_input(t, l)
                                                                );

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_da_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dW(l;x) = summation(da(t;l) · x(t;x))[t in 0 to T]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_da_int(t, l),
                                                                    scalar_b_input => vector_x_input(t, x)
                                                                  );

          matrix_w_output(l, x) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_w_output(l, x)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_w_output;

  end function function_model_lstm_activation_w_trainer;

  -- Calculate the K update for the LSTM activation gate.

  function function_model_lstm_activation_k_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- R matrix entries for the active range.
    matrix_r_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_da_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered K values returned by the calculation.
    variable tensor_k_output : tensor_buffer;

  begin

    -- da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    tensor_k_output := (others => (others => (others => ZERO_DATA)));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => vector_a_input(t, l)
                                                                );

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_da_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dK(l;i;k) = summation(da(t;l) · r(t;i;k))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_da_int(t, l),
                                                                      scalar_b_input => matrix_r_input(t, i, k)
                                                                    );

            tensor_k_output(l, i, k) := function_scalar_float_adder (
                                                                     operation => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_k_output(l, i, k)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_k_output;

  end function function_model_lstm_activation_k_trainer;

  -- Calculate the U update for the LSTM activation gate.

  function function_model_lstm_activation_u_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_da_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered U values returned by the calculation.
    variable matrix_u_output : matrix_buffer;

  begin

    -- da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    matrix_u_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => vector_a_input(t, l)
                                                                );

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_da_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dU(l;m) = summation(da(t+1;l) · h(t;m))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for m in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_da_int(t, l),
                                                                    scalar_b_input => vector_h_input(t, m)
                                                                  );

          matrix_u_output(l, m) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_u_output(l, m)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_u_output;

  end function function_model_lstm_activation_u_trainer;

  -- Calculate the D update for the LSTM activation gate.

  function function_model_lstm_activation_d_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- RHO matrix entries for the active range.
    matrix_rho_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_da_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered D values returned by the calculation.
    variable tensor_d_output : tensor_buffer;

  begin

    -- da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    tensor_d_output := (others => (others => (others => ZERO_DATA)));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => vector_a_input(t, l)
                                                                );

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_da_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dD(l;i;m) = summation(da(t;l) · rho(t;i;m))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_da_int(t, l),
                                                                      scalar_b_input => matrix_rho_input(t, i, m)
                                                                    );

            tensor_d_output(l, i, m) := function_scalar_float_adder (
                                                                     operation => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_d_output(l, i, m)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_d_output;

  end function function_model_lstm_activation_d_trainer;

  -- Calculate the V update for the LSTM activation gate.

  function function_model_lstm_activation_v_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- XI vector entries for the active range.
    vector_xi_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_da_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered V values returned by the calculation.
    variable matrix_v_output : matrix_buffer;

  begin

    -- da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    matrix_v_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => vector_a_input(t, l)
                                                                );

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_da_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dW(l;x) = summation(da(t;l) · xi(t;s))[t in 0 to T]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_da_int(t, l),
                                                                    scalar_b_input => vector_xi_input(t, s)
                                                                  );

          matrix_v_output(l, s) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_v_output(l, s)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_v_output;

  end function function_model_lstm_activation_v_trainer;

  -- Calculate the B update for the LSTM activation gate.

  function function_model_lstm_activation_b_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_da_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered B values returned by the calculation.
    variable vector_b_output : vector_buffer;

  begin

    -- da(t;l) = ds(t;l) o i(t;l) o (1 - a(t;l)^2)

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => vector_a_input(t, l)
                                                                );

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => scalar_operation_int
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_da_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- db(l) = summation(da(t;l))[t in 0 to T]

    vector_b_output := function_vector_summation (
                                                  size_in   => size_l_in,
                                                  length_in => size_t_in,

                                                  vector_input => vector_da_int
                                                );

    return vector_b_output;

  end function function_model_lstm_activation_b_trainer;

  -- Collect weight and bias updates for the LSTM activation gate.

  function function_model_lstm_activation_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : matrix_buffer;
    matrix_r_input   : tensor_buffer;
    vector_xi_input  : matrix_buffer;
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return trainer_output_t is

    -- Trainer Variable
    variable matrix_w_output : matrix_buffer;
    variable tensor_k_output : tensor_buffer;
    variable matrix_u_output : matrix_buffer;
    variable matrix_v_output : matrix_buffer;
    variable tensor_d_output : tensor_buffer;
    variable vector_b_output : vector_buffer;

    -- Collected weight and bias updates returned as a single record.
    variable trainer_lstm_output : trainer_output_t;

  begin

    -- TRAINER_STATE

    matrix_w_output := function_model_lstm_activation_w_trainer (
                                                                 size_t_in => size_t_in,
                                                                 size_x_in => size_x_in,
                                                                 size_l_in => size_l_in,

                                                                 vector_x_input => vector_x_input,

                                                                 vector_a_input => vector_a_input,
                                                                 vector_i_input => vector_i_input,
                                                                 vector_s_input => vector_s_input
                                                               );

    tensor_k_output := function_model_lstm_activation_k_trainer (
                                                                 size_t_in => size_t_in,
                                                                 size_w_in => size_w_in,
                                                                 size_l_in => size_l_in,
                                                                 size_r_in => size_r_in,

                                                                 matrix_r_input => matrix_r_input,

                                                                 vector_a_input => vector_a_input,
                                                                 vector_i_input => vector_i_input,
                                                                 vector_s_input => vector_s_input
                                                               );

    tensor_d_output := function_model_lstm_activation_d_trainer (
                                                                 size_t_in => size_t_in,
                                                                 size_l_in => size_l_in,
                                                                 size_r_in => size_r_in,
                                                                 size_m_in => size_m_in,

                                                                 matrix_rho_input => matrix_rho_input,

                                                                 vector_a_input => vector_a_input,
                                                                 vector_i_input => vector_i_input,
                                                                 vector_s_input => vector_s_input
                                                               );

    matrix_v_output := function_model_lstm_activation_v_trainer (
                                                                 size_t_in => size_t_in,
                                                                 size_l_in => size_l_in,
                                                                 size_s_in => size_s_in,

                                                                 vector_xi_input => vector_xi_input,

                                                                 vector_a_input => vector_a_input,
                                                                 vector_i_input => vector_i_input,
                                                                 vector_s_input => vector_s_input
                                                               );

    matrix_u_output := function_model_lstm_activation_u_trainer (
                                                                 size_t_in => size_t_in,
                                                                 size_l_in => size_l_in,

                                                                 vector_h_input => vector_h_input,

                                                                 vector_a_input => vector_a_input,
                                                                 vector_i_input => vector_i_input,
                                                                 vector_s_input => vector_s_input
                                                               );

    vector_b_output := function_model_lstm_activation_b_trainer (
                                                                 size_t_in => size_t_in,
                                                                 size_l_in => size_l_in,

                                                                 vector_a_input => vector_a_input,
                                                                 vector_i_input => vector_i_input,
                                                                 vector_s_input => vector_s_input
                                                               );

    trainer_lstm_output.matrix_w_output := matrix_w_output;
    trainer_lstm_output.tensor_k_output := tensor_k_output;
    trainer_lstm_output.matrix_v_output := matrix_v_output;
    trainer_lstm_output.tensor_d_output := tensor_d_output;
    trainer_lstm_output.matrix_u_output := matrix_u_output;
    trainer_lstm_output.vector_b_output := vector_b_output;

    return trainer_lstm_output;

  end function function_model_lstm_activation_trainer;

  -- Calculate the W update for the LSTM forget gate.

  function function_model_lstm_forget_w_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- X vector entries for the active range.
    vector_x_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_df_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered W values returned by the calculation.
    variable matrix_w_output : matrix_buffer;

  begin

    -- df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    matrix_w_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_f_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_f_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_s_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_df_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dW(l;x) = summation(df(t;l) · x(t;x))[t in 0 to T]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_df_int(t, l),
                                                                    scalar_b_input => vector_x_input(t, x)
                                                                  );

          matrix_w_output(l, x) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_w_output(l, x)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_w_output;

  end function function_model_lstm_forget_w_trainer;

  -- Calculate the K update for the LSTM forget gate.

  function function_model_lstm_forget_k_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- R matrix entries for the active range.
    matrix_r_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_df_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered K values returned by the calculation.
    variable tensor_k_output : tensor_buffer;

  begin

    -- df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    tensor_k_output := (others => (others => (others => ZERO_DATA)));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_f_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_f_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_s_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_df_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dK(l;i;k) = summation(df(t;l) · r(t;i;k))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_df_int(t, l),
                                                                      scalar_b_input => matrix_r_input(t, i, k)
                                                                    );

            tensor_k_output(l, i, k) := function_scalar_float_adder (
                                                                     operation => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_k_output(l, i, k)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_k_output;

  end function function_model_lstm_forget_k_trainer;

  -- Calculate the U update for the LSTM forget gate.

  function function_model_lstm_forget_u_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_df_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered U values returned by the calculation.
    variable matrix_u_output : matrix_buffer;

  begin

    -- df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    matrix_u_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_f_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_f_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_s_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_df_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dU(l;m) = summation(df(t+1;l) · h(t;m))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for m in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_df_int(t, l),
                                                                    scalar_b_input => vector_h_input(t, m)
                                                                  );

          matrix_u_output(l, m) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_u_output(l, m)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_u_output;

  end function function_model_lstm_forget_u_trainer;

  -- Calculate the V update for the LSTM forget gate.

  function function_model_lstm_forget_v_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- XI vector entries for the active range.
    vector_xi_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_df_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered V values returned by the calculation.
    variable matrix_v_output : matrix_buffer;

  begin

    -- df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    matrix_v_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_f_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_f_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_s_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_df_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dV(l;s) = summation(df(t;l) · xi(t;s))[t in 0 to T]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_df_int(t, l),
                                                                    scalar_b_input => vector_xi_input(t, s)
                                                                  );

          matrix_v_output(l, s) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_v_output(l, s)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_v_output;

  end function function_model_lstm_forget_v_trainer;

  -- Calculate the D update for the LSTM forget gate.

  function function_model_lstm_forget_d_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- RHO matrix entries for the active range.
    matrix_rho_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_df_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered D values returned by the calculation.
    variable tensor_d_output : tensor_buffer;

  begin

    -- df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    tensor_d_output := (others => (others => (others => ZERO_DATA)));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_f_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_f_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_s_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_df_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dD(l;i;m) = summation(df(t;l) · rho(t;i;m))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_df_int(t, l),
                                                                      scalar_b_input => matrix_rho_input(t, i, m)
                                                                    );

            tensor_d_output(l, i, m) := function_scalar_float_adder (
                                                                     operation => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_d_output(l, i, m)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_d_output;

  end function function_model_lstm_forget_d_trainer;

  -- Calculate the B update for the LSTM forget gate.

  function function_model_lstm_forget_b_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_df_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered B values returned by the calculation.
    variable vector_b_output : vector_buffer;

  begin

    -- df(t;l) = ds(t;l) o s(t-1;l) o f(t;l) o (1 - f(t;l))

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_f_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_f_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_s_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_df_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- db(l) = summation(df(t;l))[t in 0 to T]

    vector_b_output := function_vector_summation (
                                                  size_in   => size_l_in,
                                                  length_in => size_t_in,

                                                  vector_input => vector_df_int
                                                );

    return vector_b_output;

  end function function_model_lstm_forget_b_trainer;

  -- Collect weight and bias updates for the LSTM forget gate.

  function function_model_lstm_forget_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : matrix_buffer;
    matrix_r_input   : tensor_buffer;
    vector_xi_input  : matrix_buffer;
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_f_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return trainer_output_t is

    -- Trainer Variable
    variable matrix_w_output : matrix_buffer;
    variable tensor_k_output : tensor_buffer;
    variable matrix_u_output : matrix_buffer;
    variable matrix_v_output : matrix_buffer;
    variable tensor_d_output : tensor_buffer;
    variable vector_b_output : vector_buffer;

    -- Collected weight and bias updates returned as a single record.
    variable trainer_lstm_output : trainer_output_t;

  begin

    -- TRAINER_STATE

    matrix_w_output := function_model_lstm_forget_w_trainer (
                                                             size_t_in => size_t_in,
                                                             size_x_in => size_x_in,
                                                             size_l_in => size_l_in,

                                                             vector_x_input => vector_x_input,

                                                             vector_f_input => vector_f_input,
                                                             vector_s_input => vector_s_input
                                                           );

    tensor_k_output := function_model_lstm_forget_k_trainer (
                                                             size_t_in => size_t_in,
                                                             size_w_in => size_w_in,
                                                             size_l_in => size_l_in,
                                                             size_r_in => size_r_in,

                                                             matrix_r_input => matrix_r_input,

                                                             vector_f_input => vector_f_input,
                                                             vector_s_input => vector_s_input
                                                           );

    tensor_d_output := function_model_lstm_forget_d_trainer (
                                                             size_t_in => size_t_in,
                                                             size_l_in => size_l_in,
                                                             size_r_in => size_r_in,
                                                             size_m_in => size_m_in,

                                                             matrix_rho_input => matrix_rho_input,

                                                             vector_f_input => vector_f_input,
                                                             vector_s_input => vector_s_input
                                                           );

    matrix_v_output := function_model_lstm_forget_v_trainer (
                                                             size_t_in => size_t_in,
                                                             size_l_in => size_l_in,
                                                             size_s_in => size_s_in,

                                                             vector_xi_input => vector_xi_input,

                                                             vector_f_input => vector_f_input,
                                                             vector_s_input => vector_s_input
                                                           );

    matrix_u_output := function_model_lstm_forget_u_trainer (
                                                             size_t_in => size_t_in,
                                                             size_l_in => size_l_in,

                                                             vector_h_input => vector_h_input,

                                                             vector_f_input => vector_f_input,
                                                             vector_s_input => vector_s_input
                                                           );

    vector_b_output := function_model_lstm_forget_b_trainer (
                                                             size_t_in => size_t_in,
                                                             size_l_in => size_l_in,

                                                             vector_f_input => vector_f_input,
                                                             vector_s_input => vector_s_input
                                                           );

    trainer_lstm_output.matrix_w_output := matrix_w_output;
    trainer_lstm_output.tensor_k_output := tensor_k_output;
    trainer_lstm_output.matrix_v_output := matrix_v_output;
    trainer_lstm_output.tensor_d_output := tensor_d_output;
    trainer_lstm_output.matrix_u_output := matrix_u_output;
    trainer_lstm_output.vector_b_output := vector_b_output;

    return trainer_lstm_output;

  end function function_model_lstm_forget_trainer;

  -- Calculate the W update for the LSTM input gate.

  function function_model_lstm_input_w_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- X vector entries for the active range.
    vector_x_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_di_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered W values returned by the calculation.
    variable matrix_w_output : matrix_buffer;

  begin

    -- di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    matrix_w_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_i_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_di_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dW(l;x) = summation(di(t;l) · x(t;x))[t in 0 to T]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_di_int(t, l),
                                                                    scalar_b_input => vector_x_input(t, x)
                                                                  );

          matrix_w_output(l, x) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_w_output(l, x)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_w_output;

  end function function_model_lstm_input_w_trainer;

  -- Calculate the K update for the LSTM input gate.

  function function_model_lstm_input_k_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- R matrix entries for the active range.
    matrix_r_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_di_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered K values returned by the calculation.
    variable tensor_k_output : tensor_buffer;

  begin

    -- di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    tensor_k_output := (others => (others => (others => ZERO_DATA)));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_i_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_di_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dK(l;i;k) = summation(di(t;l) · r(t;i;k))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_di_int(t, l),
                                                                      scalar_b_input => matrix_r_input(t, i, k)
                                                                    );

            tensor_k_output(l, i, k) := function_scalar_float_adder (
                                                                     operation => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_k_output(l, i, k)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_k_output;

  end function function_model_lstm_input_k_trainer;

  -- Calculate the U update for the LSTM input gate.

  function function_model_lstm_input_u_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_di_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered U values returned by the calculation.
    variable matrix_u_output : matrix_buffer;

  begin

    -- di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    matrix_u_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_i_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_di_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dU(l;m) = summation(di(t+1;l) · h(t;m))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for m in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_di_int(t, l),
                                                                    scalar_b_input => vector_h_input(t, m)
                                                                  );

          matrix_u_output(l, m) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_u_output(l, m)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_u_output;

  end function function_model_lstm_input_u_trainer;

  -- Calculate the V update for the LSTM input gate.

  function function_model_lstm_input_v_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- XI vector entries for the active range.
    vector_xi_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_di_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered V values returned by the calculation.
    variable matrix_v_output : matrix_buffer;

  begin

    -- di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    matrix_v_output := (others => (others => ZERO_DATA));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_i_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_di_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dV(l;s) = summation(di(t;l) · xi(t;s))[t in 0 to T]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_di_int(t, l),
                                                                    scalar_b_input => vector_xi_input(t, s)
                                                                  );

          matrix_v_output(l, s) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_v_output(l, s)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_v_output;

  end function function_model_lstm_input_v_trainer;

  -- Calculate the D update for the LSTM input gate.

  function function_model_lstm_input_d_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- RHO matrix entries for the active range.
    matrix_rho_input : tensor_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_di_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered D values returned by the calculation.
    variable tensor_d_output : tensor_buffer;

  begin

    -- di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    tensor_d_output := (others => (others => (others => ZERO_DATA)));

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_i_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_di_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- dD(l;i;m) = summation(di(t;l) · rho(t;i;m))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_di_int(t, l),
                                                                      scalar_b_input => matrix_rho_input(t, i, m)
                                                                    );

            tensor_d_output(l, i, m) := function_scalar_float_adder (
                                                                     operation => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_d_output(l, i, m)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_d_output;

  end function function_model_lstm_input_d_trainer;

  -- Calculate the B update for the LSTM input gate.

  function function_model_lstm_input_b_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_di_int : matrix_buffer;
    variable vector_ds_int : matrix_buffer;

    -- Buffered B values returned by the calculation.
    variable vector_b_output : vector_buffer;

  begin

    -- di(t;l) = ds(t;l) o a(t;l) o i(t;l) o (1 - i(t;l))

    vector_ds_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_s_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => ONE_DATA,
                                                             scalar_b_input => vector_i_input(t, l)
                                                           );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_i_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(t, l),
                                                                  scalar_b_input => scalar_operation_int
                                                                );

        vector_di_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_ds_int(t, l),
                                                                 scalar_b_input => scalar_operation_int
                                                               );

      end loop;

    end loop;

    -- db(l) = summation(di(t;l))[t in 0 to T]

    vector_b_output := function_vector_summation (
                                                  size_in   => size_l_in,
                                                  length_in => size_t_in,

                                                  vector_input => vector_di_int
                                                );

    return vector_b_output;

  end function function_model_lstm_input_b_trainer;

  -- Collect weight and bias updates for the LSTM input gate.

  function function_model_lstm_input_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : matrix_buffer;
    matrix_r_input   : tensor_buffer;
    vector_xi_input  : matrix_buffer;
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_i_input : matrix_buffer;
    vector_s_input : matrix_buffer
  ) return trainer_output_t is

    -- Trainer Variable
    variable matrix_w_output : matrix_buffer;
    variable tensor_k_output : tensor_buffer;
    variable matrix_u_output : matrix_buffer;
    variable matrix_v_output : matrix_buffer;
    variable tensor_d_output : tensor_buffer;
    variable vector_b_output : vector_buffer;

    -- Collected weight and bias updates returned as a single record.
    variable trainer_lstm_output : trainer_output_t;

  begin

    -- TRAINER_STATE

    matrix_w_output := function_model_lstm_input_w_trainer (
                                                            size_t_in => size_t_in,
                                                            size_x_in => size_x_in,
                                                            size_l_in => size_l_in,

                                                            vector_x_input => vector_x_input,

                                                            vector_a_input => vector_a_input,
                                                            vector_i_input => vector_i_input,
                                                            vector_s_input => vector_s_input
                                                          );

    tensor_k_output := function_model_lstm_input_k_trainer (
                                                            size_t_in => size_t_in,
                                                            size_w_in => size_w_in,
                                                            size_l_in => size_l_in,
                                                            size_r_in => size_r_in,

                                                            matrix_r_input => matrix_r_input,

                                                            vector_a_input => vector_a_input,
                                                            vector_i_input => vector_i_input,
                                                            vector_s_input => vector_s_input
                                                          );

    tensor_d_output := function_model_lstm_input_d_trainer (
                                                            size_t_in => size_t_in,
                                                            size_l_in => size_l_in,
                                                            size_r_in => size_r_in,
                                                            size_m_in => size_m_in,

                                                            matrix_rho_input => matrix_rho_input,

                                                            vector_a_input => vector_a_input,
                                                            vector_i_input => vector_i_input,
                                                            vector_s_input => vector_s_input
                                                          );

    matrix_v_output := function_model_lstm_input_v_trainer (
                                                            size_t_in => size_t_in,
                                                            size_l_in => size_l_in,
                                                            size_s_in => size_s_in,

                                                            vector_xi_input => vector_xi_input,

                                                            vector_a_input => vector_a_input,
                                                            vector_i_input => vector_i_input,
                                                            vector_s_input => vector_s_input
                                                          );

    matrix_u_output := function_model_lstm_input_u_trainer (
                                                            size_t_in => size_t_in,
                                                            size_l_in => size_l_in,

                                                            vector_h_input => vector_h_input,

                                                            vector_a_input => vector_a_input,
                                                            vector_i_input => vector_i_input,
                                                            vector_s_input => vector_s_input
                                                          );

    vector_b_output := function_model_lstm_input_b_trainer (
                                                            size_t_in => size_t_in,
                                                            size_l_in => size_l_in,

                                                            vector_a_input => vector_a_input,
                                                            vector_i_input => vector_i_input,
                                                            vector_s_input => vector_s_input
                                                          );

    trainer_lstm_output.matrix_w_output := matrix_w_output;
    trainer_lstm_output.tensor_k_output := tensor_k_output;
    trainer_lstm_output.matrix_v_output := matrix_v_output;
    trainer_lstm_output.tensor_d_output := tensor_d_output;
    trainer_lstm_output.matrix_u_output := matrix_u_output;
    trainer_lstm_output.vector_b_output := vector_b_output;

    return trainer_lstm_output;

  end function function_model_lstm_input_trainer;

  -- Calculate the W update for the LSTM output gate.

  function function_model_lstm_output_w_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input : matrix_buffer;
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_first_operation_int  : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_second_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_dh_int : matrix_buffer;
    variable vector_do_int : matrix_buffer;

    -- Buffered W values returned by the calculation.
    variable matrix_w_output : matrix_buffer;

  begin

    -- do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    matrix_w_output := (others => (others => ZERO_DATA));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_first_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => ONE_DATA,
                                                                   scalar_b_input => vector_o_input(t, l)
                                                                 );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => vector_o_input(t, l),
                                                                        scalar_b_input => scalar_first_operation_int
                                                                      );

        scalar_second_operation_int := function_scalar_tanh (
                                                             scalar_input => vector_a_input(t, l)
                                                           );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => scalar_first_operation_int,
                                                                        scalar_b_input => scalar_second_operation_int
                                                                      );

        vector_do_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_dh_int(t, l),
                                                                 scalar_b_input => scalar_first_operation_int
                                                               );

      end loop;

    end loop;

    -- dW(l;x) = summation(do(t;l) · x(t;x))[t in 0 to T]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_do_int(t, l),
                                                                    scalar_b_input => vector_x_input(t, x)
                                                                  );

          matrix_w_output(l, x) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_w_output(l, x)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_w_output;

  end function function_model_lstm_output_w_trainer;

  -- Calculate the K update for the LSTM output gate.

  function function_model_lstm_output_k_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and state samples used in the update.
    matrix_r_input : tensor_buffer;
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_first_operation_int  : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_second_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_dh_int : matrix_buffer;
    variable vector_do_int : matrix_buffer;

    -- Buffered K values returned by the calculation.
    variable tensor_k_output : tensor_buffer;

  begin

    -- do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    tensor_k_output := (others => (others => (others => ZERO_DATA)));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_first_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => ONE_DATA,
                                                                   scalar_b_input => vector_o_input(t, l)
                                                                 );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => vector_o_input(t, l),
                                                                        scalar_b_input => scalar_first_operation_int
                                                                      );

        scalar_second_operation_int := function_scalar_tanh (
                                                             scalar_input => vector_a_input(t, l)
                                                           );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => scalar_first_operation_int,
                                                                        scalar_b_input => scalar_second_operation_int
                                                                      );

        vector_do_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_dh_int(t, l),
                                                                 scalar_b_input => scalar_first_operation_int
                                                               );

      end loop;

    end loop;

    -- dK(l;i;k) = summation(do(t;l) · r(t;i;k))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_do_int(t, l),
                                                                      scalar_b_input => matrix_r_input(t, i, k)
                                                                    );

            tensor_k_output(l, i, k) := function_scalar_float_adder (
                                                                     operation => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_k_output(l, i, k)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_k_output;

  end function function_model_lstm_output_k_trainer;

  -- Calculate the U update for the LSTM output gate.

  function function_model_lstm_output_u_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_first_operation_int  : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_second_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_dh_int : matrix_buffer;
    variable vector_do_int : matrix_buffer;

    -- Buffered U values returned by the calculation.
    variable matrix_u_output : matrix_buffer;

  begin

    -- do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    matrix_u_output := (others => (others => ZERO_DATA));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_first_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => ONE_DATA,
                                                                   scalar_b_input => vector_o_input(t, l)
                                                                 );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => vector_o_input(t, l),
                                                                        scalar_b_input => scalar_first_operation_int
                                                                      );

        scalar_second_operation_int := function_scalar_tanh (
                                                             scalar_input => vector_a_input(t, l)
                                                           );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => scalar_first_operation_int,
                                                                        scalar_b_input => scalar_second_operation_int
                                                                      );

        vector_do_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_dh_int(t, l),
                                                                 scalar_b_input => scalar_first_operation_int
                                                               );

      end loop;

    end loop;

    -- dU(l;m) = summation(do(t+1;l) · h(t;m))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for m in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_do_int(t, l),
                                                                    scalar_b_input => vector_h_input(t, m)
                                                                  );

          matrix_u_output(l, m) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_u_output(l, m)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_u_output;

  end function function_model_lstm_output_u_trainer;

  -- Calculate the V update for the LSTM output gate.

  function function_model_lstm_output_v_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and state samples used in the update.
    vector_xi_input : matrix_buffer;
    vector_h_input  : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_first_operation_int  : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_second_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_dh_int : matrix_buffer;
    variable vector_do_int : matrix_buffer;

    -- Buffered V values returned by the calculation.
    variable matrix_v_output : matrix_buffer;

  begin

    -- do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    matrix_v_output := (others => (others => ZERO_DATA));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_first_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => ONE_DATA,
                                                                   scalar_b_input => vector_o_input(t, l)
                                                                 );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => vector_o_input(t, l),
                                                                        scalar_b_input => scalar_first_operation_int
                                                                      );

        scalar_second_operation_int := function_scalar_tanh (
                                                             scalar_input => vector_a_input(t, l)
                                                           );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => scalar_first_operation_int,
                                                                        scalar_b_input => scalar_second_operation_int
                                                                      );

        vector_do_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_dh_int(t, l),
                                                                 scalar_b_input => scalar_first_operation_int
                                                               );

      end loop;

    end loop;

    -- dV(l;s) = summation(do(t;l) · xi(t;s))[t in 0 to T]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => vector_do_int(t, l),
                                                                    scalar_b_input => vector_xi_input(t, s)
                                                                  );

          matrix_v_output(l, s) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_v_output(l, s)
                                                              );

        end loop;

      end loop;

    end loop;

    return matrix_v_output;

  end function function_model_lstm_output_v_trainer;

  -- Calculate the D update for the LSTM output gate.

  function function_model_lstm_output_d_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and state samples used in the update.
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_first_operation_int  : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_second_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_dh_int : matrix_buffer;
    variable vector_do_int : matrix_buffer;

    -- Buffered D values returned by the calculation.
    variable tensor_d_output : tensor_buffer;

  begin

    -- do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    tensor_d_output := (others => (others => (others => ZERO_DATA)));

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_first_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => ONE_DATA,
                                                                   scalar_b_input => vector_o_input(t, l)
                                                                 );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => vector_o_input(t, l),
                                                                        scalar_b_input => scalar_first_operation_int
                                                                      );

        scalar_second_operation_int := function_scalar_tanh (
                                                             scalar_input => vector_a_input(t, l)
                                                           );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => scalar_first_operation_int,
                                                                        scalar_b_input => scalar_second_operation_int
                                                                      );

        vector_do_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_dh_int(t, l),
                                                                 scalar_b_input => scalar_first_operation_int
                                                               );

      end loop;

    end loop;

    -- dD(l;i;m) = summation(do(t;l) · rho(t;i;m))[t in 0 to T-1]

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => vector_do_int(t, l),
                                                                      scalar_b_input => matrix_rho_input(t, i, m)
                                                                    );

            tensor_d_output(l, i, m) := function_scalar_float_adder (
                                                                     operation => '0',

                                                                     scalar_a_input => scalar_operation_int,
                                                                     scalar_b_input => tensor_d_output(l, i, m)
                                                                   );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_d_output;

  end function function_model_lstm_output_d_trainer;

  -- Calculate the B update for the LSTM output gate.

  function function_model_lstm_output_b_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- H vector entries for the active range.
    vector_h_input : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_first_operation_int  : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_second_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Intermediate derivatives used to accumulate weight updates.
    variable vector_dh_int : matrix_buffer;
    variable vector_do_int : matrix_buffer;

    -- Buffered B values returned by the calculation.
    variable vector_b_output : vector_buffer;

  begin

    -- do(t;l) = dh(t;l) o tanh(a(t;l)) o o(t;l) o (1 - o(t;l))

    vector_dh_int := function_trainer_vector_differentiation (
                                                              size_t_in => size_t_in,
                                                              size_l_in => size_l_in,

                                                              length_in => ONE_DATA,

                                                              vector_input => vector_h_input
                                                            );

    for t in 0 to to_integer(unsigned(size_t_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        scalar_first_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => ONE_DATA,
                                                                   scalar_b_input => vector_o_input(t, l)
                                                                 );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => vector_o_input(t, l),
                                                                        scalar_b_input => scalar_first_operation_int
                                                                      );

        scalar_second_operation_int := function_scalar_tanh (
                                                             scalar_input => vector_a_input(t, l)
                                                           );

        scalar_first_operation_int := function_scalar_float_multiplier (
                                                                        scalar_a_input => scalar_first_operation_int,
                                                                        scalar_b_input => scalar_second_operation_int
                                                                      );

        vector_do_int(t, l) := function_scalar_float_multiplier (
                                                                 scalar_a_input => vector_dh_int(t, l),
                                                                 scalar_b_input => scalar_first_operation_int
                                                               );

      end loop;

    end loop;

    -- db(l) = summation(do(t;l))[t in 0 to T]

    vector_b_output := function_vector_summation (
                                                  size_in   => size_l_in,
                                                  length_in => size_t_in,

                                                  vector_input => vector_do_int
                                                );

    return vector_b_output;

  end function function_model_lstm_output_b_trainer;

  -- Collect weight and bias updates for the LSTM output gate.

  function function_model_lstm_output_trainer (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Input and recurrent contributions used by the trainer.
    vector_x_input   : matrix_buffer;
    matrix_r_input   : tensor_buffer;
    vector_xi_input  : matrix_buffer;
    matrix_rho_input : tensor_buffer;
    vector_h_input   : matrix_buffer;

    -- Gate activations and cell state operands.
    vector_a_input : matrix_buffer;
    vector_o_input : matrix_buffer
  ) return trainer_output_t is

    -- Trainer Variable
    variable matrix_w_output : matrix_buffer;
    variable tensor_k_output : tensor_buffer;
    variable matrix_u_output : matrix_buffer;
    variable matrix_v_output : matrix_buffer;
    variable tensor_d_output : tensor_buffer;
    variable vector_b_output : vector_buffer;

    -- Collected weight and bias updates returned as a single record.
    variable trainer_lstm_output : trainer_output_t;

  begin

    -- TRAINER_STATE

    matrix_w_output := function_model_lstm_output_w_trainer (
                                                             size_t_in => size_t_in,
                                                             size_x_in => size_x_in,
                                                             size_l_in => size_l_in,

                                                             vector_x_input => vector_x_input,
                                                             vector_h_input => vector_h_input,

                                                             vector_a_input => vector_a_input,
                                                             vector_o_input => vector_o_input
                                                           );

    tensor_k_output := function_model_lstm_output_k_trainer (
                                                             size_t_in => size_t_in,
                                                             size_w_in => size_w_in,
                                                             size_l_in => size_l_in,
                                                             size_r_in => size_r_in,

                                                             matrix_r_input => matrix_r_input,
                                                             vector_h_input => vector_h_input,

                                                             vector_a_input => vector_a_input,
                                                             vector_o_input => vector_o_input
                                                           );

    tensor_d_output := function_model_lstm_output_d_trainer (
                                                             size_t_in => size_t_in,
                                                             size_l_in => size_l_in,
                                                             size_r_in => size_r_in,
                                                             size_m_in => size_m_in,

                                                             matrix_rho_input => matrix_rho_input,
                                                             vector_h_input   => vector_h_input,

                                                             vector_a_input => vector_a_input,
                                                             vector_o_input => vector_o_input
                                                           );

    matrix_v_output := function_model_lstm_output_v_trainer (
                                                             size_t_in => size_t_in,
                                                             size_l_in => size_l_in,
                                                             size_s_in => size_s_in,

                                                             vector_xi_input => vector_xi_input,
                                                             vector_h_input  => vector_h_input,

                                                             vector_a_input => vector_a_input,
                                                             vector_o_input => vector_o_input
                                                           );

    matrix_u_output := function_model_lstm_output_u_trainer (
                                                             size_t_in => size_t_in,
                                                             size_l_in => size_l_in,

                                                             vector_h_input => vector_h_input,

                                                             vector_a_input => vector_a_input,
                                                             vector_o_input => vector_o_input
                                                           );

    vector_b_output := function_model_lstm_output_b_trainer (
                                                             size_t_in => size_t_in,
                                                             size_l_in => size_l_in,

                                                             vector_h_input => vector_h_input,

                                                             vector_a_input => vector_a_input,
                                                             vector_o_input => vector_o_input
                                                           );

    trainer_lstm_output.matrix_w_output := matrix_w_output;
    trainer_lstm_output.tensor_k_output := tensor_k_output;
    trainer_lstm_output.matrix_v_output := matrix_v_output;
    trainer_lstm_output.tensor_d_output := tensor_d_output;
    trainer_lstm_output.matrix_u_output := matrix_u_output;
    trainer_lstm_output.vector_b_output := vector_b_output;

    return trainer_lstm_output;

  end function function_model_lstm_output_trainer;

end package body model_lstm_controller_vhdl_pkg;
