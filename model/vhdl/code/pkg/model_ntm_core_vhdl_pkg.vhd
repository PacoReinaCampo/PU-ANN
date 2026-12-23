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
  use work.model_fnn_controller_vhdl_pkg.all;

-- Group the Neural Turing Machine memory and controller definitions.
package model_ntm_core_vhdl_pkg is

  -- Only the interface axes exceed the base buffer capacity.
  constant MAX_S : integer := 2 * CONTROL_SIZE;
  constant MAX_M : integer := 2 * CONTROL_SIZE + 3;

  -- Interface projection weights with up to MAX_S columns.

  type ntm_v_buffer_t is array(CONTROL_SIZE - 1 downto 0, MAX_S - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Projection weights with up to MAX_M entries on the innermost axis.

  type ntm_d_buffer_t is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, MAX_M - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- READ HEADS
  ------------------------------------------------------------------------------

  component model_reading is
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

      m_in_j_enable : in    std_logic; -- for j in 0 to N-1
      m_in_k_enable : in    std_logic; -- for k in 0 to W-1

      w_in_i_enable : in    std_logic; -- for i in 0 to R-1
      w_in_j_enable : in    std_logic; -- for j in 0 to N-1

      m_out_j_enable : out   std_logic; -- for j in 0 to N-1
      m_out_k_enable : out   std_logic; -- for k in 0 to W-1

      w_out_i_enable : out   std_logic; -- for i in 0 to R-1
      w_out_j_enable : out   std_logic; -- for j in 0 to N-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1
      r_out_k_enable : out   std_logic; -- for k in 0 to W-1

      -- Active dimension lengths.
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Incoming weight and parameter words.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Read vector element.
      r_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- WRITE HEADS
  ------------------------------------------------------------------------------

  component model_writing is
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

      -- M operand transfer strobes for the active dimensions.
      m_in_j_enable : in    std_logic;
      m_in_k_enable : in    std_logic;

      -- W operand transfer strobes for the active dimensions.
      w_in_i_enable : in    std_logic;
      w_in_j_enable : in    std_logic;

      -- A operand transfer strobe.
      a_in_enable : in    std_logic;

      -- W result transfer strobes for the active dimensions.
      w_out_i_enable : out   std_logic;
      w_out_j_enable : out   std_logic;

      -- A result transfer strobe.
      a_out_enable : out   std_logic;

      -- M result transfer strobes for the active dimensions.
      m_out_j_enable : out   std_logic;
      m_out_k_enable : out   std_logic;

      -- Active dimension lengths.
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Memory words supplied to the operation.
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Resulting memory word.
      m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_erasing is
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

      -- M operand transfer strobes for the active dimensions.
      m_in_j_enable : in    std_logic;
      m_in_k_enable : in    std_logic;

      w_in_i_enable : in    std_logic; -- for i in 0 to R-1
      w_in_j_enable : in    std_logic; -- for j in 0 to N-1

      e_in_enable : in    std_logic; -- for k in 0 to W-1

      w_out_i_enable : out   std_logic; -- for i in 0 to R-1
      w_out_j_enable : out   std_logic; -- for j in 0 to N-1

      e_out_enable : out   std_logic; -- for k in 0 to W-1

      m_out_j_enable : out   std_logic;
      m_out_k_enable : out   std_logic;

      -- Active dimension lengths.
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Memory words supplied to the operation.
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      e_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Resulting memory word.
      m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MEMORY
  ------------------------------------------------------------------------------

  component model_content_based_addressing is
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

      -- K operand transfer strobe.
      k_in_enable : in    std_logic;

      -- K result transfer strobe.
      k_out_enable : out   std_logic;

      -- M operand transfer strobes for the active dimensions.
      m_in_i_enable : in    std_logic;
      m_in_j_enable : in    std_logic;

      -- M result transfer strobes for the active dimensions.
      m_out_i_enable : out   std_logic;
      m_out_j_enable : out   std_logic;

      -- C result transfer strobe.
      c_out_enable : out   std_logic;

      -- Active dimension lengths.
      size_i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Key and addressing operands.
      k_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      beta_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Addressing result word.
      c_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_addressing is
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

      k_in_i_enable : in    std_logic; -- for i in 0 to R-1
      k_in_k_enable : in    std_logic; -- for k in 0 to W-1

      beta_in_enable : in    std_logic; -- for i in 0 to R-1

      g_in_enable : in    std_logic; -- for i in 0 to R-1

      s_in_i_enable : in    std_logic; -- for i in 0 to R-1
      s_in_j_enable : in    std_logic; -- for j in 0 to N-1

      gamma_in_enable : in    std_logic; -- for i in 0 to R-1

      k_out_i_enable : out   std_logic; -- for i in 0 to R-1
      k_out_k_enable : out   std_logic; -- for k in 0 to W-1

      beta_out_enable : out   std_logic; -- for i in 0 to R-1

      g_out_enable : out   std_logic; -- for i in 0 to R-1

      s_out_i_enable : out   std_logic; -- for i in 0 to R-1
      s_out_j_enable : out   std_logic; -- for j in 0 to N-1

      gamma_out_enable : out   std_logic; -- for i in 0 to R-1

      m_in_j_enable : in    std_logic; -- for j in 0 to N-1
      m_in_k_enable : in    std_logic; -- for k in 0 to W-1

      m_out_j_enable : out   std_logic; -- for j in 0 to N-1
      m_out_k_enable : out   std_logic; -- for k in 0 to W-1

      w_in_i_enable : in    std_logic; -- for i in 0 to R-1
      w_in_j_enable : in    std_logic; -- for j in 0 to N-1

      w_out_i_enable : out   std_logic; -- for i in 0 to R-1
      w_out_j_enable : out   std_logic; -- for j in 0 to N-1

      -- Active dimension lengths.
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Key and addressing operands.
      k_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      beta_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      g_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      s_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      gamma_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Memory words supplied to the operation.
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Incoming weight and parameter words.
      w_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  component model_top is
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

      u_in_l_enable : in    std_logic; -- for l in 0 to L-1
      u_in_p_enable : in    std_logic; -- for p in 0 to L-1

      u_out_l_enable : out   std_logic; -- for l in 0 to L-1
      u_out_p_enable : out   std_logic; -- for p in 0 to L-1

      v_in_l_enable : in    std_logic; -- for l in 0 to L-1
      v_in_s_enable : in    std_logic; -- for s in 0 to S-1

      v_out_l_enable : out   std_logic; -- for l in 0 to L-1
      v_out_s_enable : out   std_logic; -- for s in 0 to S-1

      d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
      d_in_l_enable : in    std_logic; -- for l in 0 to L-1
      d_in_m_enable : in    std_logic; -- for m in 0 to M-1

      d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
      d_out_l_enable : out   std_logic; -- for l in 0 to L-1
      d_out_m_enable : out   std_logic; -- for m in 0 to M-1

      b_in_enable : in    std_logic; -- for l in 0 to L-1

      b_out_enable : out   std_logic; -- for l in 0 to L-1

      x_in_enable : in    std_logic; -- for x in 0 to X-1

      x_out_enable : out   std_logic; -- for x in 0 to X-1

      p_in_i_enable : in    std_logic; -- for i in 0 to R-1
      p_in_y_enable : in    std_logic; -- for y in 0 to Y-1
      p_in_k_enable : in    std_logic; -- for k in 0 to W-1

      p_out_i_enable : out   std_logic; -- for i in 0 to R-1
      p_out_y_enable : out   std_logic; -- for y in 0 to Y-1
      p_out_k_enable : out   std_logic; -- for k in 0 to W-1

      q_in_y_enable : in    std_logic; -- for y in 0 to Y-1
      q_in_l_enable : in    std_logic; -- for l in 0 to L-1

      q_out_y_enable : out   std_logic; -- for y in 0 to Y-1
      q_out_l_enable : out   std_logic; -- for l in 0 to L-1

      y_out_enable : out   std_logic; -- for y in 0 to Y-1

      -- Active dimension lengths.
      size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_y_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_n_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Incoming weight and parameter words.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input sample for the current step.
      x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Projection and read operands.
      p_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Network output sample.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_interface_vector is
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

      -- Weight
      u_in_s_enable : in    std_logic; -- for s in 0 to S-1
      u_in_l_enable : in    std_logic; -- for l in 0 to L-1

      u_out_s_enable : out   std_logic; -- for s in 0 to S-1
      u_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- Hidden State
      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : in    std_logic; -- for l in 0 to L-1

      -- Interface
      xi_out_enable : in    std_logic; -- for s in 0 to S-1

      -- Active dimension lengths.
      size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Recurrent weight input.
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Hidden state input word.
      h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Context vector element.
      xi_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_interface_matrix is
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

      -- Weight
      u_in_i_enable : in    std_logic; -- for i in 0 to R-1
      u_in_m_enable : in    std_logic; -- for m in 0 to M-1
      u_in_l_enable : in    std_logic; -- for l in 0 to L-1

      u_out_i_enable : out   std_logic; -- for i in 0 to R-1
      u_out_m_enable : out   std_logic; -- for m in 0 to M-1
      u_out_l_enable : out   std_logic; -- for l in 0 to L-1

      -- Hidden State
      h_in_i_enable : in    std_logic; -- for i in 0 to R-1
      h_in_l_enable : in    std_logic; -- for l in 0 to L-1

      h_out_i_enable : in    std_logic; -- for i in 0 to R-1
      h_out_l_enable : in    std_logic; -- for l in 0 to L-1

      -- Interface
      rho_out_i_enable : out   std_logic; -- for i in 0 to R-1
      rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

      -- Active dimension lengths.
      size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Recurrent weight input.
      u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Hidden state input word.
      h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Context matrix element.
      rho_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_output_vector is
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

      p_in_i_enable : in    std_logic; -- for i in 0 to R-1
      p_in_y_enable : in    std_logic; -- for y in 0 to Y-1
      p_in_k_enable : in    std_logic; -- for k in 0 to W-1

      p_out_i_enable : out   std_logic; -- for i in 0 to R-1
      p_out_y_enable : out   std_logic; -- for y in 0 to Y-1
      p_out_k_enable : out   std_logic; -- for k in 0 to W-1

      r_in_i_enable : in    std_logic; -- for i in 0 to R-1
      r_in_k_enable : in    std_logic; -- for j in 0 to W-1

      r_out_i_enable : out   std_logic; -- for i in 0 to R-1
      r_out_k_enable : out   std_logic; -- for j in 0 to W-1

      q_in_y_enable : in    std_logic; -- for y in 0 to Y-1
      q_in_l_enable : in    std_logic; -- for l in 0 to L-1

      q_out_y_enable : out   std_logic; -- for y in 0 to Y-1
      q_out_l_enable : out   std_logic; -- for l in 0 to L-1

      h_in_enable : in    std_logic; -- for l in 0 to L-1

      h_out_enable : out   std_logic; -- for l in 0 to L-1

      y_out_enable : out   std_logic; -- for y in 0 to Y-1

      -- Active dimension lengths.
      size_y_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Projection and read operands.
      p_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      r_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Projection and hidden state operands.
      q_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      h_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Network output sample.
      y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- READ HEADS
  ------------------------------------------------------------------------------

  -- Combine memory rows according to the read weights.

  function function_model_reading (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    matrix_m_input : matrix_buffer
  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- WRITE HEADS
  ------------------------------------------------------------------------------

  -- Apply the write contribution to memory.

  function function_model_writing (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_m_input : matrix_buffer;
    vector_a_input : vector_buffer;
    matrix_w_input : matrix_buffer
  ) return matrix_buffer;

  -- Apply the erase vector at the selected memory locations.

  function function_model_erasing (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_m_input : matrix_buffer;
    vector_e_input : vector_buffer;
    matrix_w_input : matrix_buffer
  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- MEMORY
  ------------------------------------------------------------------------------

  -- Compute content-based vector weights for memory access.

  function function_model_vector_content_based_addressing (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Search key and associated addressing operands.
    vector_k_input    : vector_buffer;
    scalar_beta_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_m_input    : matrix_buffer
  ) return vector_buffer;

  -- Compute content-based matrix weights for memory access.

  function function_model_matrix_content_based_addressing (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Keys and associated addressing or attention data.
    matrix_k_input    : matrix_buffer;
    vector_beta_input : vector_buffer;
    matrix_m_input    : matrix_buffer
  ) return matrix_buffer;

  -- Compute memory weights from the addressing parameters.

  function function_model_addressing (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Keys and associated addressing or attention data.
    matrix_k_input     : matrix_buffer;
    vector_beta_input  : vector_buffer;
    vector_g_input     : vector_buffer;
    matrix_s_input     : matrix_buffer;
    vector_gamma_input : vector_buffer;

    -- M matrix entries for the active range.
    matrix_m_input : matrix_buffer;

    -- W matrix entries for the active range.
    matrix_w_input : matrix_buffer

  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- TOP - INTERFACE
  ------------------------------------------------------------------------------

  -- Project the hidden state into an interface vector.

  function function_model_interface_vector (
    -- Active dimension lengths for the operation.
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- U matrix entries for the active range.
    matrix_u_input : matrix_buffer;

    -- H vector entries for the active range.
    vector_h_input : vector_buffer
  ) return vector_buffer;

  -- Project the hidden state into per-head interface values.

  function function_model_interface_matrix (
    -- Active dimension lengths for the operation.
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- U tensor entries for the active range.
    tensor_u_input : tensor_buffer;

    -- H vector entries for the active range.
    vector_h_input : vector_buffer
  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- TOP - OUTPUT
  ------------------------------------------------------------------------------

  -- Combine the read and hidden vectors at the output.

  function function_model_output_vector (
    -- Active dimension lengths for the operation.
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_p_input : tensor_buffer;
    matrix_r_input : matrix_buffer;

    -- Operands in argument order over the active dimensions.
    matrix_q_input : matrix_buffer;
    vector_h_input : vector_buffer
  ) return vector_buffer;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  -- Evaluate the network over the active input samples.

  function function_model_top (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : ntm_v_buffer_t;
    tensor_d_input : ntm_d_buffer_t;
    vector_b_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer;

    -- Operands in argument order over the active dimensions.
    tensor_p_input : tensor_buffer;
    matrix_q_input : matrix_buffer
  ) return vector_buffer;

end package model_ntm_core_vhdl_pkg;

-- Implement the ntm core functions declared above.

package body model_ntm_core_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- READ HEADS
  ------------------------------------------------------------------------------

  -- Combine memory rows according to the read weights.

  function function_model_reading (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    matrix_m_input : matrix_buffer
  ) return matrix_buffer is

    -- Buffered R values returned by the calculation.
    variable matrix_r_output : matrix_buffer := (others => (others => ZERO_DATA));

  begin

    -- r(t;i;k) = summation(w(t;i;j)·M(t;j;k)) over memory locations.
    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

        for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

          matrix_r_output(i, k) := function_scalar_float_adder('0', matrix_r_output(i, k), function_scalar_float_multiplier(matrix_w_input(i, j), matrix_m_input(j, k)));

        end loop;

      end loop;

    end loop;

    return matrix_r_output;

  end function function_model_reading;

  ------------------------------------------------------------------------------
  -- WRITE HEADS
  ------------------------------------------------------------------------------

  -- Apply the write contribution to memory.

  function function_model_writing (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_m_input : matrix_buffer;
    vector_a_input : vector_buffer;
    matrix_w_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate matrix values between arithmetic steps.
    variable matrix_first_operation_int  : matrix_buffer;
    variable matrix_second_operation_int : matrix_buffer;

    -- Temporary vector operands retained across calculation steps.
    variable vector_w_int : vector_buffer;

    -- Buffered M values returned by the calculation.
    variable matrix_m_output : matrix_buffer;

  begin

    -- M(t;j;k) = M(t;j;k) + w(t;i;j)·a(t;k)
    matrix_first_operation_int := (others => (others => ZERO_DATA));

    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        vector_w_int(j) := matrix_w_input(i, j);

      end loop;

      matrix_second_operation_int := function_transpose_vector_product (
                                                                        size_a_in => size_n_in,
                                                                        size_b_in => size_w_in,

                                                                        vector_a_input => vector_w_int,
                                                                        vector_b_input => vector_a_input
                                                                      );

      matrix_first_operation_int := function_matrix_float_adder (
                                                                 operation => '0',

                                                                 size_i_in => size_n_in,
                                                                 size_j_in => size_w_in,

                                                                 matrix_a_input => matrix_first_operation_int,
                                                                 matrix_b_input => matrix_second_operation_int
                                                               );

    end loop;

    matrix_m_output := function_matrix_float_adder (
                                                    operation => '0',

                                                    size_i_in => size_n_in,
                                                    size_j_in => size_w_in,

                                                    matrix_a_input => matrix_m_input,
                                                    matrix_b_input => matrix_first_operation_int
                                                  );

    return matrix_m_output;

  end function function_model_writing;

  -- Apply the erase vector at the selected memory locations.

  function function_model_erasing (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_m_input : matrix_buffer;
    vector_e_input : vector_buffer;
    matrix_w_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate matrix values between arithmetic steps.
    variable matrix_first_operation_int  : matrix_buffer;
    variable matrix_second_operation_int : matrix_buffer;

    -- Temporary vector operands retained across calculation steps.
    variable vector_w_int : vector_buffer;

    -- Buffered M values returned by the calculation.
    variable matrix_m_output : matrix_buffer;

  begin

    -- M(t;j;k) = M(t;j;k)·(1 - w(t;i;j)·e(t;k))
    matrix_first_operation_int := (others => (others => ONE_DATA));

    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        vector_w_int(j) := matrix_w_input(i, j);

      end loop;

      matrix_second_operation_int := function_transpose_vector_product (
                                                                        size_a_in => size_n_in,
                                                                        size_b_in => size_w_in,

                                                                        vector_a_input => vector_w_int,
                                                                        vector_b_input => vector_e_input
                                                                      );

      matrix_first_operation_int := function_matrix_float_adder (
                                                                 operation => '1',

                                                                 size_i_in => size_n_in,
                                                                 size_j_in => size_w_in,

                                                                 matrix_a_input => matrix_first_operation_int,
                                                                 matrix_b_input => matrix_second_operation_int
                                                               );

    end loop;

    matrix_m_output := function_matrix_float_multiplier (
                                                         size_i_in => size_n_in,
                                                         size_j_in => size_w_in,

                                                         matrix_a_input => matrix_m_input,
                                                         matrix_b_input => matrix_first_operation_int
                                                       );

    return matrix_m_output;

  end function function_model_erasing;

  ------------------------------------------------------------------------------
  -- MEMORY
  ------------------------------------------------------------------------------

  -- Compute content-based vector weights for memory access.

  function function_model_vector_content_based_addressing (
    -- Active dimension lengths for the operation.
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Search key and associated addressing operands.
    vector_k_input    : vector_buffer;
    scalar_beta_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_m_input    : matrix_buffer
  ) return vector_buffer is

    -- Intermediate vector values between arithmetic steps.
    variable vector_j_operation_int : vector_buffer;
    variable vector_k_operation_int : vector_buffer;

    -- Temporary vector operands retained across calculation steps.
    variable vector_beta_int : vector_buffer;

    -- Buffered C values returned by the calculation.
    variable vector_c_output : vector_buffer;

  begin

    -- C(M[j,·],k,beta)[j] = softmax(cosine_similarity(k,M[j,·])·beta)[j]

    for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

      vector_beta_int(j) := scalar_beta_input;

      for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

        vector_k_operation_int(k) := matrix_m_input(j, k);

      end loop;

      vector_k_operation_int := function_vector_cosine_similarity (
                                                                   length_in => size_w_in,

                                                                   vector_a_input => vector_k_input,
                                                                   vector_b_input => vector_k_operation_int
                                                                 );

      vector_j_operation_int(j) := vector_k_operation_int(to_integer(unsigned(size_w_in)) - 1);

    end loop;

    vector_j_operation_int := function_vector_float_multiplier (
                                                                size_in => size_n_in,

                                                                vector_a_input => vector_j_operation_int,
                                                                vector_b_input => vector_beta_int
                                                              );

    vector_c_output := function_vector_softmax (
                                                size_in => size_n_in,

                                                vector_input => vector_j_operation_int
                                              );

    return vector_c_output;

  end function function_model_vector_content_based_addressing;

  -- Compute content-based matrix weights for memory access.

  function function_model_matrix_content_based_addressing (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Keys and associated addressing or attention data.
    matrix_k_input    : matrix_buffer;
    vector_beta_input : vector_buffer;
    matrix_m_input    : matrix_buffer
  ) return matrix_buffer is

    -- Search key used during memory addressing.
    variable vector_k_input : vector_buffer;

    -- Intermediate matrix values between arithmetic steps.
    variable matrix_j_operation_int : matrix_buffer;
    variable vector_k_operation_int : vector_buffer;

    -- Temporary matrix operands retained across calculation steps.
    variable matrix_beta_int : matrix_buffer;

    -- Buffered C values returned by the calculation.
    variable matrix_c_output : matrix_buffer;

  begin

    -- C(M[j,·],k,beta)[j] = softmax(cosine_similarity(k,M[j,·])·beta)[j]

    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        matrix_beta_int(i, j) := vector_beta_input(i);

        for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

          vector_k_operation_int(k) := matrix_m_input(j, k);

          vector_k_input(k) := matrix_k_input(i, k);

        end loop;

        vector_k_operation_int := function_vector_cosine_similarity (
                                                                     length_in => size_w_in,

                                                                     vector_a_input => vector_k_input,
                                                                     vector_b_input => vector_k_operation_int
                                                                   );

        matrix_j_operation_int(i, j) := vector_k_operation_int(to_integer(unsigned(size_w_in)) - 1);

      end loop;

    end loop;

    matrix_j_operation_int := function_matrix_float_multiplier (
                                                                size_i_in => size_r_in,
                                                                size_j_in => size_n_in,

                                                                matrix_a_input => matrix_j_operation_int,
                                                                matrix_b_input => matrix_beta_int
                                                              );

    matrix_c_output := function_matrix_softmax (
                                                size_i_in => size_r_in,
                                                size_j_in => size_n_in,

                                                matrix_input => matrix_j_operation_int
                                              );

    return matrix_c_output;

  end function function_model_matrix_content_based_addressing;

  -- Compute memory weights from the addressing parameters.

  function function_model_addressing (
    -- Active dimension lengths for the operation.
    size_r_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Keys and associated addressing or attention data.
    matrix_k_input     : matrix_buffer;
    vector_beta_input  : vector_buffer;
    vector_g_input     : vector_buffer;
    matrix_s_input     : matrix_buffer;
    vector_gamma_input : vector_buffer;

    -- M matrix entries for the active range.
    matrix_m_input : matrix_buffer;

    -- W matrix entries for the active range.
    matrix_w_input : matrix_buffer

  ) return matrix_buffer is

    -- Buffered WC values returned by the calculation.
    variable matrix_wc_output : matrix_buffer;

    -- Buffered WG values returned by the calculation.
    variable vector_wg_output : vector_buffer;
    variable matrix_wg_output : matrix_buffer;

    -- Running sum and output storage for the reduction.
    variable total           : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable vector_s_input  : vector_buffer;
    variable vector_w_output : vector_buffer;
    variable matrix_w_output : matrix_buffer;

  begin

    -- wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))
    matrix_wc_output := function_model_matrix_content_based_addressing (
                                                                        size_r_in => size_r_in,
                                                                        size_n_in => size_n_in,
                                                                        size_w_in => size_w_in,

                                                                        matrix_k_input    => matrix_k_input,
                                                                        vector_beta_input => vector_beta_input,
                                                                        matrix_m_input    => matrix_m_input
                                                                      );

    -- Interpolate each head with its previous weights.
    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        matrix_wg_output(i, j) := function_scalar_float_adder('0',
                                                              function_scalar_float_multiplier(vector_g_input(i), matrix_wc_output(i, j)),
                                                              function_scalar_float_multiplier(function_scalar_float_adder('1', ONE_DATA, vector_g_input(i)), matrix_w_input(i, j)));

      end loop;

    end loop;

    -- w(t;i;j) = wg(t;i;j)*s(t;i;j)
    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        vector_wg_output(j) := matrix_wg_output(i, j);
        vector_s_input(j)   := matrix_s_input(i, j);

      end loop;

      vector_w_output := function_vector_convolution (
                                                      length_in => size_n_in,

                                                      vector_a_input => vector_wg_output,
                                                      vector_b_input => vector_s_input
                                                    );

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        matrix_w_output(i, j) := vector_w_output(j);

      end loop;

    end loop;

    -- Normalize each head. A zero exponent gives equal weights at reset.
    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      total := ZERO_DATA;

      for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

        if vector_gamma_input(i) = ZERO_DATA then
          matrix_w_output(i, j) := ONE_DATA;
        else
          matrix_w_output(i, j) := function_scalar_power(matrix_w_output(i, j), vector_gamma_input(i));
        end if;

        total := function_scalar_float_adder('0', total, matrix_w_output(i, j));

      end loop;

      if total /= ZERO_DATA then

        for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

          matrix_w_output(i, j) := function_scalar_float_divider(matrix_w_output(i, j), total);

        end loop;

      end if;

    end loop;

    return matrix_w_output;

  end function function_model_addressing;

  ------------------------------------------------------------------------------
  -- TOP - INTERFACE
  ------------------------------------------------------------------------------

  -- Project the hidden state into an interface vector.

  function function_model_interface_vector (
    -- Active dimension lengths for the operation.
    size_s_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- U matrix entries for the active range.
    matrix_u_input : matrix_buffer;

    -- H vector entries for the active range.
    vector_h_input : vector_buffer
  ) return vector_buffer is

    -- Buffered XI values returned by the calculation.
    variable vector_xi_output : vector_buffer;

  begin

    -- xi(t;s) = U(s;l)·h(t;l)

    vector_xi_output := function_matrix_vector_product (
                                                        size_a_i_in => size_s_in,
                                                        size_a_j_in => size_l_in,
                                                        size_b_in   => size_l_in,

                                                        matrix_a_input => matrix_u_input,
                                                        vector_b_input => vector_h_input
                                                      );

    return vector_xi_output;

  end function function_model_interface_vector;

  -- Project the hidden state into per-head interface values.

  function function_model_interface_matrix (
    -- Active dimension lengths for the operation.
    size_m_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- U tensor entries for the active range.
    tensor_u_input : tensor_buffer;

    -- H vector entries for the active range.
    vector_h_input : vector_buffer
  ) return matrix_buffer is

    -- Temporary matrix operands retained across calculation steps.
    variable matrix_h_int : matrix_buffer;

    -- Buffered RHO values returned by the calculation.
    variable matrix_rho_output : matrix_buffer;

  begin

    -- rho(t;i;m) = U(i;m;l)·h(t;i;l)

    for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        matrix_h_int(i, l) := vector_h_input(l);

      end loop;

    end loop;

    matrix_rho_output := function_tensor_matrix_product (
                                                         size_a_i_in => size_r_in,
                                                         size_a_j_in => size_m_in,
                                                         size_a_k_in => size_l_in,
                                                         size_b_i_in => size_r_in,
                                                         size_b_j_in => size_l_in,

                                                         tensor_a_input => tensor_u_input,
                                                         matrix_b_input => matrix_h_int
                                                       );

    return matrix_rho_output;

  end function function_model_interface_matrix;

  ------------------------------------------------------------------------------
  -- TOP - OUTPUT
  ------------------------------------------------------------------------------

  -- Combine the read and hidden vectors at the output.

  function function_model_output_vector (
    -- Active dimension lengths for the operation.
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_p_input : tensor_buffer;
    matrix_r_input : matrix_buffer;

    -- Operands in argument order over the active dimensions.
    matrix_q_input : matrix_buffer;
    vector_h_input : vector_buffer
  ) return vector_buffer is

    -- Buffered Y values returned by the calculation.
    variable vector_y_output : vector_buffer;

  begin

    -- y(t;y) = summation(P(i;y;k)·r(t;i;k)) + Q(y;l)·h(t;l)
    vector_y_output := function_matrix_vector_product(size_y_in, size_l_in, size_l_in, matrix_q_input, vector_h_input);

    for y in 0 to to_integer(unsigned(size_y_in)) - 1 loop

      for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

          vector_y_output(y) := function_scalar_float_adder('0', vector_y_output(y), function_scalar_float_multiplier(tensor_p_input(i, y, k), matrix_r_input(i, k)));

        end loop;

      end loop;

    end loop;

    return vector_y_output;

  end function function_model_output_vector;

  ------------------------------------------------------------------------------
  -- TOP
  ------------------------------------------------------------------------------

  -- Evaluate the network over the active input samples.

  function function_model_top (
    -- Active dimension lengths for the operation.
    size_t_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_x_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_y_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_n_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Weight and parameter arrays for the active layer.
    matrix_w_input : matrix_buffer;
    tensor_k_input : tensor_buffer;
    matrix_u_input : matrix_buffer;
    matrix_v_input : ntm_v_buffer_t;
    tensor_d_input : ntm_d_buffer_t;
    vector_b_input : vector_buffer;

    -- X vector entries for the active range.
    vector_x_input : vector_buffer;

    -- Operands in argument order over the active dimensions.
    tensor_p_input : tensor_buffer;
    matrix_q_input : matrix_buffer
  ) return vector_buffer is

    -- Interface vector workspace bounded by MAX_S.

    type xi_buffer_t is array(MAX_S - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Per-head interface workspace bounded by MAX_M.

    type rho_buffer_t is array(CONTROL_SIZE - 1 downto 0, MAX_M - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Temporary matrix operands retained across calculation steps.
    variable matrix_m_int     : matrix_buffer := (others => (others => ZERO_DATA));
    variable matrix_w_int     : matrix_buffer := (others => (others => ZERO_DATA));
    variable matrix_r_int     : matrix_buffer := (others => (others => ZERO_DATA));
    variable matrix_k_int     : matrix_buffer := (others => (others => ZERO_DATA));
    variable matrix_s_int     : matrix_buffer := (others => (others => ZERO_DATA));
    variable vector_h_int     : vector_buffer := (others => ZERO_DATA);
    variable vector_a_int     : vector_buffer;
    variable vector_e_int     : vector_buffer;
    variable vector_next_int  : vector_buffer;
    variable vector_beta_int  : vector_buffer;
    variable vector_g_int     : vector_buffer;
    variable vector_gamma_int : vector_buffer;
    variable vector_xi_int    : xi_buffer_t;
    variable matrix_rho_int   : rho_buffer_t;
    variable size_s_in        : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    variable size_m_in        : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    variable total            : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    size_s_in := std_logic_vector(shift_left(unsigned(size_w_in), 1));
    size_m_in := std_logic_vector(unsigned(size_n_in) + unsigned(size_w_in) + 3);

    -- t = 0 initializes the state. Advance all heads before returning the final Y.
    for t in 1 to to_integer(unsigned(size_t_in)) - 1 loop

      -- V and D arrive as [L,S] and [R,L,M]. Project over the hidden dimension.
      for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

        total := ZERO_DATA;

        for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(matrix_v_input(l, s), vector_h_int(l)));

        end loop;

        vector_xi_int(s) := total;

      end loop;

      for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

        vector_a_int(k) := vector_xi_int(k);
        vector_e_int(k) := vector_xi_int(to_integer(unsigned(size_w_in)) + k);

      end loop;

      for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

        for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

          total := ZERO_DATA;

          for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

            total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(tensor_d_input(i, l, m), vector_h_int(l)));

          end loop;

          matrix_rho_int(i, m) := total;

        end loop;

        vector_gamma_int(i) := matrix_rho_int(i, 0);

        for j in 0 to to_integer(unsigned(size_n_in)) - 1 loop

          matrix_s_int(i, j) := matrix_rho_int(i, j + 1);

        end loop;

        vector_g_int(i)    := matrix_rho_int(i, to_integer(unsigned(size_n_in)) + 1);
        vector_beta_int(i) := matrix_rho_int(i, to_integer(unsigned(size_n_in)) + 2);

        for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

          matrix_k_int(i, k) := matrix_rho_int(i, to_integer(unsigned(size_n_in)) + 3 + k);

        end loop;

      end loop;

      -- Memory update and read heads
      matrix_m_int := function_model_erasing(size_r_in, size_n_in, size_w_in, matrix_m_int, vector_e_int, matrix_w_int);
      matrix_m_int := function_model_writing(size_r_in, size_n_in, size_w_in, matrix_m_int, vector_a_int, matrix_w_int);
      matrix_r_int := function_model_reading(size_r_in, size_n_in, size_w_in, matrix_w_int, matrix_m_int);

      -- The next weights are consumed on the following time step.
      if t + 1 < to_integer(unsigned(size_t_in)) then
        matrix_w_int := function_model_addressing(size_r_in, size_n_in, size_w_in, matrix_k_int, vector_beta_int, vector_g_int,
                                                  matrix_s_int, vector_gamma_int, matrix_m_int, matrix_w_int);
      end if;

      -- FNN standard controller. All rows use the same previous hidden vector.
      for l in 0 to to_integer(unsigned(size_l_in)) - 1 loop

        total := vector_b_input(l);

        for x in 0 to to_integer(unsigned(size_x_in)) - 1 loop

          total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(matrix_w_input(l, x), vector_x_input(x)));

        end loop;

        for i in 0 to to_integer(unsigned(size_r_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_w_in)) - 1 loop

            total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(tensor_k_input(i, l, k), matrix_r_int(i, k)));

          end loop;

          for m in 0 to to_integer(unsigned(size_m_in)) - 1 loop

            total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(tensor_d_input(i, l, m), matrix_rho_int(i, m)));

          end loop;

        end loop;

        for s in 0 to to_integer(unsigned(size_s_in)) - 1 loop

          total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(matrix_v_input(l, s), vector_xi_int(s)));

        end loop;

        for p in 0 to to_integer(unsigned(size_l_in)) - 1 loop

          total := function_scalar_float_adder('0', total, function_scalar_float_multiplier(matrix_u_input(l, p), vector_h_int(p)));

        end loop;

        vector_next_int(l) := function_scalar_logistic(total);

      end loop;

      vector_h_int := vector_next_int;

    end loop;

    return function_model_output_vector(size_y_in, size_l_in, size_w_in, size_r_in, tensor_p_input, matrix_r_int, matrix_q_input, vector_h_int);

  end function function_model_top;

end package body model_ntm_core_vhdl_pkg;
