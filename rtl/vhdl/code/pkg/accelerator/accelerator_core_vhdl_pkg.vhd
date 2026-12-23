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
  use work.accelerator_arithmetic_vhdl_pkg.all;
  use work.accelerator_math_vhdl_pkg.all;

-- Provide the fixed-point range reduction tables and activation functions for binary64 samples.
package accelerator_core_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- READ HEADS
  ------------------------------------------------------------------------------

  component accelerator_reading is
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

  component accelerator_writing is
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

      -- Incoming weight and parameter words.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Resulting memory word.
      m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_erasing is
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

      -- Incoming weight and parameter words.
      w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      m_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      e_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Resulting memory word.
      m_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MEMORY
  ------------------------------------------------------------------------------

  component accelerator_content_based_addressing is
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

  component accelerator_addressing is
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

  component accelerator_top is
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

  component accelerator_interface_vector is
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

      -- Key Vector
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

  component accelerator_interface_matrix is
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

      u_out_i_enable : in    std_logic; -- for i in 0 to R-1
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

  component accelerator_output_vector is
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

  -- Unity with 54 fractional bits.
  constant UNIT_Q : magnitude_t := x"0040000000000000";

  -- -ln(1 - 2**(-i)) in Q10.54. Each rotation uses one shift and subtraction.
  -- Cover the entire six-bit ROM address, including inactive arithmetic phases.

  type log_table_t is array(0 to 63) of magnitude_t;

  -- Entries 10 to 54 refine the logarithmic residual after coarse reduction.
  -- Unused addresses contribute no rotation.
  constant STEP_Q : log_table_t := ( 1 => x"002C5C85FDF473DE", 2 => x"001269621134DB92", 3 => x"00088BC74113F23E", 4 => x"000421662D678E82", 5 => x"0002082BB13CE888", 6 => x"0001020565893584", 7 => x"00008080ABAC46F4", 8 => x"000040201565622D", 9 => x"0000200802ABAB11", 10 => x"0000100200556559", 11 => x"00000800800AABAB", 12 => x"0000040020015565", 13 => x"0000020008002AAC", 14 => x"0000010002000555", 15 => x"00000080008000AB", 16 => x"0000004000200015", 17 => x"0000002000080003", 18 => x"0000001000020000", 19 => x"0000000800008000", 20 => x"0000000400002000", 21 => x"0000000200000800", 22 => x"0000000100000200", 23 => x"0000000080000080", 24 => x"0000000040000020", 25 => x"0000000020000008", 26 => x"0000000010000002", 27 => x"0000000008000000", 28 => x"0000000004000000", 29 => x"0000000002000000", 30 => x"0000000001000000", 31 => x"0000000000800000", 32 => x"0000000000400000", 33 => x"0000000000200000", 34 => x"0000000000100000", 35 => x"0000000000080000", 36 => x"0000000000040000", 37 => x"0000000000020000", 38 => x"0000000000010000", 39 => x"0000000000008000", 40 => x"0000000000004000", 41 => x"0000000000002000", 42 => x"0000000000001000", 43 => x"0000000000000800", 44 => x"0000000000000400", 45 => x"0000000000000200", 46 => x"0000000000000100", 47 => x"0000000000000080", 48 => x"0000000000000040", 49 => x"0000000000000020", 50 => x"0000000000000010", 51 => x"0000000000000008", 52 => x"0000000000000004", 53 => x"0000000000000002", 54 => x"0000000000000001", others => (others => '0'));

  -- Approximate exponential decay with range reduction.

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

  -- Compute one plus the softplus activation.

  function oneplus (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t;

end package accelerator_core_vhdl_pkg;

-- Implement the core functions declared above.

package body accelerator_core_vhdl_pkg is

  -- Approximate exponential decay in Q10.54 format.

  function decay_q (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return magnitude_t is

    -- Fixed-point residual and accumulator for shift-and-subtract iterations.
    variable residual : magnitude_t;
    variable result   : magnitude_t;

  begin

    if exponent(a) >= 1029 then
      residual := (others => '0');
      result   := (others => '0');
    else
      residual := shift_right(shift_left(resize(fraction(a), 64), 7), 1028 - exponent(a));
      result   := UNIT_Q;
    end if;

    for i in 6 downto 0 loop

      if residual >= shift_left(STEP_Q(1), i) then
        residual := residual - shift_left(STEP_Q(1), i);
        result   := shift_right(result, 2 ** i);
      end if;

    end loop;

    for i in 2 to 54 loop

      for j in 1 to 2 loop

        if residual >= STEP_Q(i) then
          residual := residual - STEP_Q(i);
          result   := result - shift_right(result, i);
        end if;

      end loop;

    end loop;

    return result;

  end function;

  -- Approximate exponential decay with range reduction.

  function exp_negative (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t is

    -- Range reduction must not shift the significand into fixed-point underflow.
    variable residual : magnitude_t;
    variable result   : magnitude_t;
    variable power    : integer := 1024;

  begin

    if exponent(a) >= 1033 then
      residual := (others => '0');
      result   := (others => '0');
    else
      residual := shift_right(shift_left(resize(fraction(a), 64), 11), 1032 - exponent(a));
      result   := UNIT_Q;
    end if;

    for i in 10 downto 0 loop

      if residual >= shift_left(STEP_Q(1), i) then
        residual := residual - shift_left(STEP_Q(1), i);
        power    := power - 2 ** i;
      end if;

    end loop;

    for i in 2 to 54 loop

      for j in 1 to 2 loop

        if residual >= STEP_Q(i) then
          residual := residual - STEP_Q(i);
          result   := result - shift_right(result, i);
        end if;

      end loop;

    end loop;

    return pack_word('0', power, result);

  end function;

  -- Evaluate the sigmoid activation.

  function logistic (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t is

    -- Exponential term used to form the activation.
    variable decay : ann_word_t := exp_negative(a);

  begin

    if a(63) = '1' then return fp_div(decay, fp_add(ONE_DATA, decay)); end if;

    return fp_div(ONE_DATA, fp_add(ONE_DATA, decay));

  end function;

  -- Evaluate the hyperbolic tangent activation.

  function fp_tanh (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t is
  begin

    return fp_sub(fp_mul(TWO_DATA, logistic(fp_add(a, a))), ONE_DATA);

  end function;

  -- Compute one plus the softplus activation.

  function oneplus (
    -- Binary64 operands in packed form.
    a : ann_word_t
  ) return ann_word_t is

    -- Fixed-point residual and accumulator for shift-and-subtract iterations.
    variable residual : magnitude_t;
    variable trial    : magnitude_t;
    variable result   : magnitude_t;
    variable base     : ann_word_t := ONE_DATA;

  begin

    if a(63) = '0' then base := fp_add(base, a); end if;

    residual := UNIT_Q + decay_q(a);
    result   := (others => '0');

    for i in 1 to 54 loop

      for j in 1 to 2 loop

        trial := residual - shift_right(residual, i);

        if trial >= UNIT_Q then
          residual := trial;
          result   := result + STEP_Q(i);
        end if;

      end loop;

    end loop;

    return fp_add(base, pack_word('0', 1024, result));

  end function;

end package body accelerator_core_vhdl_pkg;
