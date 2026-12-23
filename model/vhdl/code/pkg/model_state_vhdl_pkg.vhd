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

-- Collect the state definitions used by the controller design units.
package model_state_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Zero initial state for the state-space model.
  constant INITIAL_X : vector_buffer := (others => (others => '0'));

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- STATE - TOP
  ------------------------------------------------------------------------------

  component model_state_top is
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

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Operand transfer strobe.
      data_u_in_enable : in    std_logic;

      -- Stream strobe.
      data_u_enable : out   std_logic;

      -- Result transfer strobe.
      data_y_out_enable : out   std_logic;

      -- Extent along the reduction axis.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Active dimension lengths.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- STATE - OUTPUTS
  ------------------------------------------------------------------------------

  component model_state_vector_output is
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

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Operand transfer strobe.
      data_u_in_enable : in    std_logic;

      -- Stream strobe.
      data_u_enable : out   std_logic;

      -- Result transfer strobe.
      data_y_out_enable : out   std_logic;

      -- Extent along the reduction axis.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Active dimension lengths.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_vector_state is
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

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Operand transfer strobe.
      data_u_in_enable : in    std_logic;

      -- Stream strobe.
      data_u_enable : out   std_logic;

      -- Result transfer strobe.
      data_x_out_enable : out   std_logic;

      -- Extent along the reduction axis.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Active dimension lengths.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_x_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- STATE - FEEDBACK
  ------------------------------------------------------------------------------

  component model_state_matrix_state is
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

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_a_out_i_enable : out   std_logic;
      data_a_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_a_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_matrix_input is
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

      -- Operand transfer strobes for the active dimensions.
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_b_out_i_enable : out   std_logic;
      data_b_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_matrix_output is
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

      -- Operand transfer strobes for the active dimensions.
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_c_out_i_enable : out   std_logic;
      data_c_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_c_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_state_matrix_feedforward is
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

      -- Operand transfer strobes for the active dimensions.
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_d_out_i_enable : out   std_logic;
      data_d_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand word.
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  -- Construct a matrix with unit diagonal and zero off-diagonal entries.

  function function_matrix_identity (
    -- Number of active entries in the input.
    size_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0)
  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- STATE - FEEDBACK
  ------------------------------------------------------------------------------

  -- Compute the state matrix for the state-space response.

  function function_state_matrix_state (
    -- Active dimension lengths for the operation.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_a_input : in matrix_buffer;
    matrix_data_b_input : in matrix_buffer;
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;
    matrix_data_k_input : in matrix_buffer
  ) return matrix_buffer;

  -- Compute the input matrix for the state-space response.

  function function_state_matrix_input (
    -- Active dimension lengths for the operation.
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_b_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;
    matrix_data_k_input : in matrix_buffer
  ) return matrix_buffer;

  -- Compute the output matrix for the state-space response.

  function function_state_matrix_output (
    -- Active dimension lengths for the operation.
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;
    matrix_data_k_input : in matrix_buffer
  ) return matrix_buffer;

  -- Compute the feedforward matrix for the state-space response.

  function function_state_matrix_feedforward (
    -- Active dimension lengths for the operation.
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_d_input : in matrix_buffer;
    matrix_data_k_input : in matrix_buffer
  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- STATE - OUTPUTS
  ------------------------------------------------------------------------------

  -- Compute the output vector for the state-space response.

  function function_state_vector_output (
    -- Extent along the reduction axis.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_a_input : in matrix_buffer;
    matrix_data_b_input : in matrix_buffer;
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;

    -- State-space coefficients for the active dimensions.
    matrix_data_k_input : in matrix_buffer;

    -- Input sequence for the state-space calculation.
    vector_data_u_input : in vector_buffer
  ) return vector_buffer;

  -- Compute the state vector for the state-space response.

  function function_state_vector_state (
    -- Extent along the reduction axis.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_a_input : in matrix_buffer;
    matrix_data_b_input : in matrix_buffer;
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;

    -- State-space coefficients for the active dimensions.
    matrix_data_k_input : in matrix_buffer;

    -- Input sequence for the state-space calculation.
    vector_data_u_input : in vector_buffer
  ) return vector_buffer;

  ------------------------------------------------------------------------------
  -- STATE - TOP
  ------------------------------------------------------------------------------

  -- Evaluate the state-space response from the input sequence.

  function function_state_top (
    -- Extent along the reduction axis.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_a_input : in matrix_buffer;
    matrix_data_b_input : in matrix_buffer;
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;

    -- State-space coefficients for the active dimensions.
    matrix_data_k_input : in matrix_buffer;

    -- Input sequence for the state-space calculation.
    vector_data_u_input : in vector_buffer
  ) return vector_buffer;

end package model_state_vhdl_pkg;

-- Implement the state functions declared above.

package body model_state_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  -- Construct a matrix with unit diagonal and zero off-diagonal entries.

  function function_matrix_identity (
    -- Number of active entries in the input.
    size_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0)
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_in)) - 1 loop

        if i = j then
          matrix_output(i, j) := ONE_DATA;
        else
          matrix_output(i, j) := ZERO_DATA;
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_identity;

  ------------------------------------------------------------------------------
  -- STATE - FEEDBACK
  ------------------------------------------------------------------------------

  -- Compute the state matrix for the state-space response.

  function function_state_matrix_state (
    -- Active dimension lengths for the operation.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_a_input : in matrix_buffer;
    matrix_data_b_input : in matrix_buffer;
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;
    matrix_data_k_input : in matrix_buffer
  ) return matrix_buffer is

    -- Diagonal unit matrix used in the state calculation.
    variable matrix_identity : matrix_buffer;

    -- Intermediate matrix products for the state calculation.
    variable matrix_first_product  : matrix_buffer;
    variable matrix_second_product : matrix_buffer;
    variable matrix_adder          : matrix_buffer;
    variable matrix_inverse        : matrix_buffer;

    -- Buffered A values returned by the calculation.
    variable matrix_a_output : matrix_buffer;

  begin

    -- a = A-B·K·inv(I+D·K)·C

    matrix_identity := function_matrix_identity(size_d_i_in);

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_d_i_in,
                                                     size_a_j_in => size_d_j_in,
                                                     size_b_i_in => size_k_i_in,
                                                     size_b_j_in => size_k_j_in,

                                                     matrix_a_input => matrix_data_d_input,
                                                     matrix_b_input => matrix_data_k_input
                                                   );

    matrix_adder := function_matrix_float_adder (
                                                 operation => '0',

                                                 size_i_in => size_d_i_in,
                                                 size_j_in => size_k_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_first_product
                                               );

    matrix_inverse := function_matrix_inverse (
                                               size_i_in => size_d_i_in,
                                               size_j_in => size_k_j_in,

                                               matrix_input => matrix_adder
                                             );

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_k_i_in,
                                                     size_a_j_in => size_k_j_in,
                                                     size_b_i_in => size_k_j_in,
                                                     size_b_j_in => size_d_i_in,

                                                     matrix_a_input => matrix_data_k_input,
                                                     matrix_b_input => matrix_inverse
                                                   );

    matrix_second_product := function_matrix_product (
                                                      size_a_i_in => size_b_i_in,
                                                      size_a_j_in => size_b_j_in,
                                                      size_b_i_in => size_k_i_in,
                                                      size_b_j_in => size_k_j_in,

                                                      matrix_a_input => matrix_data_b_input,
                                                      matrix_b_input => matrix_first_product
                                                    );

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_b_i_in,
                                                     size_a_j_in => size_k_j_in,
                                                     size_b_i_in => size_c_i_in,
                                                     size_b_j_in => size_c_j_in,

                                                     matrix_a_input => matrix_second_product,
                                                     matrix_b_input => matrix_data_c_input
                                                   );

    matrix_a_output := function_matrix_float_adder (
                                                    operation => '1',

                                                    size_i_in => size_b_i_in,
                                                    size_j_in => size_c_j_in,

                                                    matrix_a_input => matrix_data_a_input,
                                                    matrix_b_input => matrix_first_product
                                                  );

    return matrix_a_output;

  end function function_state_matrix_state;

  -- Compute the input matrix for the state-space response.

  function function_state_matrix_input (
    -- Active dimension lengths for the operation.
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_b_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;
    matrix_data_k_input : in matrix_buffer
  ) return matrix_buffer is

    -- Diagonal unit matrix used in the state calculation.
    variable matrix_identity : matrix_buffer;

    -- Intermediate matrix products for the state calculation.
    variable matrix_first_product  : matrix_buffer;
    variable matrix_second_product : matrix_buffer;
    variable matrix_adder          : matrix_buffer;
    variable matrix_inverse        : matrix_buffer;

    -- Buffered B values returned by the calculation.
    variable matrix_b_output : matrix_buffer;

  begin

    -- b = B·(I-K·inv(I+D·K)·D)

    matrix_identity := function_matrix_identity(size_d_i_in);

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_d_i_in,
                                                     size_a_j_in => size_d_j_in,
                                                     size_b_i_in => size_k_i_in,
                                                     size_b_j_in => size_k_j_in,

                                                     matrix_a_input => matrix_data_d_input,
                                                     matrix_b_input => matrix_data_k_input
                                                   );

    matrix_adder := function_matrix_float_adder (
                                                 operation => '0',

                                                 size_i_in => size_d_i_in,
                                                 size_j_in => size_k_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_first_product
                                               );

    matrix_inverse := function_matrix_inverse (
                                               size_i_in => size_d_i_in,
                                               size_j_in => size_k_j_in,

                                               matrix_input => matrix_adder
                                             );

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_k_i_in,
                                                     size_a_j_in => size_k_j_in,
                                                     size_b_i_in => size_k_j_in,
                                                     size_b_j_in => size_d_i_in,

                                                     matrix_a_input => matrix_data_k_input,
                                                     matrix_b_input => matrix_inverse
                                                   );

    matrix_second_product := function_matrix_product (
                                                      size_a_i_in => size_k_i_in,
                                                      size_a_j_in => size_k_j_in,
                                                      size_b_i_in => size_d_i_in,
                                                      size_b_j_in => size_d_j_in,

                                                      matrix_a_input => matrix_first_product,
                                                      matrix_b_input => matrix_data_d_input
                                                    );

    matrix_adder := function_matrix_float_adder (
                                                 operation => '0',

                                                 size_i_in => size_k_i_in,
                                                 size_j_in => size_d_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_second_product
                                               );

    matrix_b_output := function_matrix_product (
                                                size_a_i_in => size_b_i_in,
                                                size_a_j_in => size_b_j_in,
                                                size_b_i_in => size_k_i_in,
                                                size_b_j_in => size_b_j_in,

                                                matrix_a_input => matrix_data_b_input,
                                                matrix_b_input => matrix_adder
                                              );

    return matrix_b_output;

  end function function_state_matrix_input;

  -- Compute the output matrix for the state-space response.

  function function_state_matrix_output (
    -- Active dimension lengths for the operation.
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;
    matrix_data_k_input : in matrix_buffer
  ) return matrix_buffer is

    -- Diagonal unit matrix used in the state calculation.
    variable matrix_identity : matrix_buffer;

    -- Matrix arithmetic workspace for the state calculation.
    variable matrix_product : matrix_buffer;
    variable matrix_adder   : matrix_buffer;
    variable matrix_inverse : matrix_buffer;

    -- Buffered C values returned by the calculation.
    variable matrix_c_output : matrix_buffer;

  begin

    -- c = inv(I+D·K)·C

    matrix_identity := function_matrix_identity(size_d_i_in);

    matrix_product := function_matrix_product (
                                               size_a_i_in => size_d_i_in,
                                               size_a_j_in => size_d_j_in,
                                               size_b_i_in => size_k_i_in,
                                               size_b_j_in => size_k_j_in,

                                               matrix_a_input => matrix_data_d_input,
                                               matrix_b_input => matrix_data_k_input
                                             );

    matrix_adder := function_matrix_float_adder (
                                                 operation => '0',

                                                 size_i_in => size_d_i_in,
                                                 size_j_in => size_k_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_product
                                               );

    matrix_inverse := function_matrix_inverse (
                                               size_i_in => size_d_i_in,
                                               size_j_in => size_k_j_in,

                                               matrix_input => matrix_adder
                                             );

    matrix_c_output := function_matrix_product (
                                                size_a_i_in => size_k_j_in,
                                                size_a_j_in => size_d_i_in,
                                                size_b_i_in => size_c_i_in,
                                                size_b_j_in => size_c_j_in,

                                                matrix_a_input => matrix_inverse,
                                                matrix_b_input => matrix_data_c_input
                                              );

    return matrix_c_output;

  end function function_state_matrix_output;

  -- Compute the feedforward matrix for the state-space response.

  function function_state_matrix_feedforward (
    -- Active dimension lengths for the operation.
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_d_input : in matrix_buffer;
    matrix_data_k_input : in matrix_buffer
  ) return matrix_buffer is

    -- Diagonal unit matrix used in the state calculation.
    variable matrix_identity : matrix_buffer;

    -- Matrix arithmetic workspace for the state calculation.
    variable matrix_product : matrix_buffer;
    variable matrix_adder   : matrix_buffer;
    variable matrix_inverse : matrix_buffer;

    -- Buffered D values returned by the calculation.
    variable matrix_d_output : matrix_buffer;

  begin

    -- d = inv(I+D·K)·D

    matrix_identity := function_matrix_identity(size_d_i_in);

    matrix_product := function_matrix_product (
                                               size_a_i_in => size_d_i_in,
                                               size_a_j_in => size_d_j_in,
                                               size_b_i_in => size_k_i_in,
                                               size_b_j_in => size_k_j_in,

                                               matrix_a_input => matrix_data_d_input,
                                               matrix_b_input => matrix_data_k_input
                                             );

    matrix_adder := function_matrix_float_adder (
                                                 operation => '0',

                                                 size_i_in => size_d_i_in,
                                                 size_j_in => size_k_j_in,

                                                 matrix_a_input => matrix_identity,
                                                 matrix_b_input => matrix_product
                                               );

    matrix_inverse := function_matrix_inverse (
                                               size_i_in => size_d_i_in,
                                               size_j_in => size_k_j_in,

                                               matrix_input => matrix_adder
                                             );

    matrix_d_output := function_matrix_product (
                                                size_a_i_in => size_k_j_in,
                                                size_a_j_in => size_d_i_in,
                                                size_b_i_in => size_d_i_in,
                                                size_b_j_in => size_d_j_in,

                                                matrix_a_input => matrix_inverse,
                                                matrix_b_input => matrix_data_d_input
                                              );

    return matrix_d_output;

  end function function_state_matrix_feedforward;

  ------------------------------------------------------------------------------
  -- STATE - OUTPUTS
  ------------------------------------------------------------------------------

  -- Compute the output vector for the state-space response.

  function function_state_vector_output (
    -- Extent along the reduction axis.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_a_input : in matrix_buffer;
    matrix_data_b_input : in matrix_buffer;
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;

    -- State-space coefficients for the active dimensions.
    matrix_data_k_input : in matrix_buffer;

    -- Input sequence for the state-space calculation.
    vector_data_u_input : in vector_buffer
  ) return vector_buffer is

    -- Temporary matrix operands retained across calculation steps.
    variable matrix_data_a_int : matrix_buffer;
    variable matrix_data_b_int : matrix_buffer;
    variable matrix_data_c_int : matrix_buffer;
    variable matrix_data_d_int : matrix_buffer;

    -- Intermediate powers of the transition matrix.
    variable matrix_exponent : matrix_buffer;

    -- Intermediate matrix products for the state calculation.
    variable matrix_first_product  : matrix_buffer;
    variable matrix_second_product : matrix_buffer;

    -- Intermediate vector product for the state update.
    variable vector_product : vector_buffer;

    -- Partial sum for the current output element.
    variable data_summation_int : vector_buffer;

    -- Buffered Y values returned by the calculation.
    variable vector_y_output : vector_buffer;

  begin

    -- x(k+1) = A·x(k) + B·u(k)
    -- y(k) = C·x(k) + D·u(k)

    matrix_data_a_int := function_state_matrix_state (
                                                      size_a_i_in => size_a_i_in,
                                                      size_a_j_in => size_a_j_in,
                                                      size_b_i_in => size_b_i_in,
                                                      size_b_j_in => size_b_j_in,
                                                      size_c_i_in => size_c_i_in,
                                                      size_c_j_in => size_c_j_in,
                                                      size_d_i_in => size_d_i_in,
                                                      size_d_j_in => size_d_j_in,

                                                      size_k_i_in => size_k_i_in,
                                                      size_k_j_in => size_k_j_in,

                                                      matrix_data_a_input => matrix_data_a_input,
                                                      matrix_data_b_input => matrix_data_b_input,
                                                      matrix_data_c_input => matrix_data_c_input,
                                                      matrix_data_d_input => matrix_data_d_input,

                                                      matrix_data_k_input => matrix_data_k_input
                                                    );

    matrix_data_b_int := function_state_matrix_input (
                                                      size_b_i_in => size_b_i_in,
                                                      size_b_j_in => size_b_j_in,
                                                      size_d_i_in => size_d_i_in,
                                                      size_d_j_in => size_d_j_in,

                                                      size_k_i_in => size_k_i_in,
                                                      size_k_j_in => size_k_j_in,

                                                      matrix_data_b_input => matrix_data_b_input,
                                                      matrix_data_d_input => matrix_data_d_input,

                                                      matrix_data_k_input => matrix_data_k_input
                                                    );

    matrix_data_c_int := function_state_matrix_output (
                                                       size_c_i_in => size_c_i_in,
                                                       size_c_j_in => size_c_j_in,
                                                       size_d_i_in => size_d_i_in,
                                                       size_d_j_in => size_d_j_in,

                                                       size_k_i_in => size_k_i_in,
                                                       size_k_j_in => size_k_j_in,

                                                       matrix_data_c_input => matrix_data_c_input,
                                                       matrix_data_d_input => matrix_data_d_input,

                                                       matrix_data_k_input => matrix_data_k_input
                                                     );

    matrix_data_d_int := function_state_matrix_feedforward (
                                                            size_d_i_in => size_d_i_in,
                                                            size_d_j_in => size_d_j_in,

                                                            size_k_i_in => size_k_i_in,
                                                            size_k_j_in => size_k_j_in,

                                                            matrix_data_d_input => matrix_data_d_input,

                                                            matrix_data_k_input => matrix_data_k_input
                                                          );

    -- y(k) = C·exp(A,k)·x(0) + summation(C·exp(A,k-j)·B·u(j))[j in 0 to k-1] + D·u(k)

    matrix_exponent := matrix_data_a_int;

    for i in 0 to to_integer(unsigned(length_k_in)) - 1 loop

      matrix_exponent := function_matrix_product (
                                                  size_a_i_in => size_a_i_in,
                                                  size_a_j_in => size_a_j_in,
                                                  size_b_i_in => size_a_i_in,
                                                  size_b_j_in => size_a_j_in,

                                                  matrix_a_input => matrix_data_a_int,
                                                  matrix_b_input => matrix_exponent
                                                );

    end loop;

    matrix_first_product := function_matrix_product (
                                                     size_a_i_in => size_c_i_in,
                                                     size_a_j_in => size_c_j_in,
                                                     size_b_i_in => size_a_i_in,
                                                     size_b_j_in => size_a_j_in,

                                                     matrix_a_input => matrix_data_c_int,
                                                     matrix_b_input => matrix_exponent
                                                   );

    vector_product := function_matrix_vector_product (
                                                      size_a_i_in => size_c_i_in,
                                                      size_a_j_in => size_a_j_in,
                                                      size_b_in   => size_a_j_in,

                                                      matrix_a_input => matrix_first_product,
                                                      vector_b_input => INITIAL_X
                                                    );

    -- Initial Summation
    data_summation_int := vector_product;

    -- Summation
    for j in 0 to to_integer(unsigned(length_k_in)) - 1 loop

      matrix_exponent := matrix_data_a_int;

      for i in 0 to to_integer(unsigned(length_k_in)) - j loop

        matrix_exponent := function_matrix_product (
                                                    size_a_i_in => size_a_i_in,
                                                    size_a_j_in => size_a_j_in,
                                                    size_b_i_in => size_a_i_in,
                                                    size_b_j_in => size_a_j_in,

                                                    matrix_a_input => matrix_data_a_int,
                                                    matrix_b_input => matrix_exponent
                                                  );

      end loop;

      matrix_first_product := function_matrix_product (
                                                       size_a_i_in => size_c_i_in,
                                                       size_a_j_in => size_c_j_in,
                                                       size_b_i_in => size_a_i_in,
                                                       size_b_j_in => size_a_j_in,

                                                       matrix_a_input => matrix_data_c_int,
                                                       matrix_b_input => matrix_exponent
                                                     );

      matrix_second_product := function_matrix_product (
                                                        size_a_i_in => size_c_i_in,
                                                        size_a_j_in => size_a_j_in,
                                                        size_b_i_in => size_b_i_in,
                                                        size_b_j_in => size_b_j_in,

                                                        matrix_a_input => matrix_first_product,
                                                        matrix_b_input => matrix_data_b_int
                                                      );

      vector_product := function_matrix_vector_product (
                                                        size_a_i_in => size_c_i_in,
                                                        size_a_j_in => size_a_j_in,
                                                        size_b_in   => size_a_j_in,

                                                        matrix_a_input => matrix_second_product,
                                                        vector_b_input => vector_data_u_input
                                                      );

      data_summation_int := function_vector_float_adder (
                                                         operation => '0',

                                                         size_in => size_a_j_in,

                                                         vector_a_input => data_summation_int,
                                                         vector_b_input => vector_product
                                                       );

    end loop;

    vector_product := function_matrix_vector_product (
                                                      size_a_i_in => size_d_i_in,
                                                      size_a_j_in => size_d_j_in,
                                                      size_b_in   => size_d_j_in,

                                                      matrix_a_input => matrix_data_d_int,
                                                      vector_b_input => vector_data_u_input
                                                    );

    vector_y_output := function_vector_float_adder (
                                                    operation => '0',

                                                    size_in => size_a_j_in,

                                                    vector_a_input => data_summation_int,
                                                    vector_b_input => vector_product
                                                  );

    return vector_y_output;

  end function function_state_vector_output;

  -- Compute the state vector for the state-space response.

  function function_state_vector_state (
    -- Extent along the reduction axis.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_a_input : in matrix_buffer;
    matrix_data_b_input : in matrix_buffer;
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;

    -- State-space coefficients for the active dimensions.
    matrix_data_k_input : in matrix_buffer;

    -- Input sequence for the state-space calculation.
    vector_data_u_input : in vector_buffer
  ) return vector_buffer is

    -- Temporary matrix operands retained across calculation steps.
    variable matrix_data_a_int : matrix_buffer;
    variable matrix_data_b_int : matrix_buffer;
    variable matrix_data_c_int : matrix_buffer;
    variable matrix_data_d_int : matrix_buffer;

    -- Intermediate powers of the transition matrix.
    variable matrix_exponent : matrix_buffer;
    variable matrix_product  : matrix_buffer;

    -- Intermediate vector product for the state update.
    variable vector_product : vector_buffer;

    -- Buffered X values returned by the calculation.
    variable vector_x_output : vector_buffer;

  begin

    -- x(k+1) = A·x(k) + B·u(k)
    -- y(k) = C·x(k) + D·u(k)

    matrix_data_a_int := function_state_matrix_state (
                                                      size_a_i_in => size_a_i_in,
                                                      size_a_j_in => size_a_j_in,
                                                      size_b_i_in => size_b_i_in,
                                                      size_b_j_in => size_b_j_in,
                                                      size_c_i_in => size_c_i_in,
                                                      size_c_j_in => size_c_j_in,
                                                      size_d_i_in => size_d_i_in,
                                                      size_d_j_in => size_d_j_in,

                                                      size_k_i_in => size_k_i_in,
                                                      size_k_j_in => size_k_j_in,

                                                      matrix_data_a_input => matrix_data_a_input,
                                                      matrix_data_b_input => matrix_data_b_input,
                                                      matrix_data_c_input => matrix_data_c_input,
                                                      matrix_data_d_input => matrix_data_d_input,

                                                      matrix_data_k_input => matrix_data_k_input
                                                    );

    matrix_data_b_int := function_state_matrix_input (
                                                      size_b_i_in => size_b_i_in,
                                                      size_b_j_in => size_b_j_in,
                                                      size_d_i_in => size_d_i_in,
                                                      size_d_j_in => size_d_j_in,

                                                      size_k_i_in => size_k_i_in,
                                                      size_k_j_in => size_k_j_in,

                                                      matrix_data_b_input => matrix_data_b_input,
                                                      matrix_data_d_input => matrix_data_d_input,

                                                      matrix_data_k_input => matrix_data_k_input
                                                    );

    matrix_data_c_int := function_state_matrix_output (
                                                       size_c_i_in => size_c_i_in,
                                                       size_c_j_in => size_c_j_in,
                                                       size_d_i_in => size_d_i_in,
                                                       size_d_j_in => size_d_j_in,

                                                       size_k_i_in => size_k_i_in,
                                                       size_k_j_in => size_k_j_in,

                                                       matrix_data_c_input => matrix_data_c_input,
                                                       matrix_data_d_input => matrix_data_d_input,

                                                       matrix_data_k_input => matrix_data_k_input
                                                     );

    matrix_data_d_int := function_state_matrix_feedforward (
                                                            size_d_i_in => size_d_i_in,
                                                            size_d_j_in => size_d_j_in,

                                                            size_k_i_in => size_k_i_in,
                                                            size_k_j_in => size_k_j_in,

                                                            matrix_data_d_input => matrix_data_d_input,

                                                            matrix_data_k_input => matrix_data_k_input
                                                          );

    -- x(k) = exp(A,k)·x(0) + summation(exp(A,k-j-1)·B·u(j))[j in 0 to k-1]

    matrix_exponent := matrix_data_a_int;

    for i in 0 to to_integer(unsigned(length_k_in)) - 1 loop

      matrix_exponent := function_matrix_product (
                                                  size_a_i_in => size_a_i_in,
                                                  size_a_j_in => size_a_j_in,
                                                  size_b_i_in => size_a_i_in,
                                                  size_b_j_in => size_a_j_in,

                                                  matrix_a_input => matrix_data_a_int,
                                                  matrix_b_input => matrix_exponent
                                                );

    end loop;

    vector_product := function_matrix_vector_product (
                                                      size_a_i_in => size_c_i_in,
                                                      size_a_j_in => size_a_j_in,
                                                      size_b_in   => size_a_j_in,

                                                      matrix_a_input => matrix_exponent,
                                                      vector_b_input => INITIAL_X
                                                    );

    -- Initial Summation
    vector_x_output := vector_product;

    -- Summation
    for j in 0 to to_integer(unsigned(length_k_in)) - 1 loop

      matrix_exponent := matrix_data_a_int;

      for i in 0 to to_integer(unsigned(length_k_in)) - j loop

        matrix_exponent := function_matrix_product (
                                                    size_a_i_in => size_a_i_in,
                                                    size_a_j_in => size_a_j_in,
                                                    size_b_i_in => size_a_i_in,
                                                    size_b_j_in => size_a_j_in,

                                                    matrix_a_input => matrix_data_a_int,
                                                    matrix_b_input => matrix_exponent
                                                  );

      end loop;

      matrix_product := function_matrix_product (
                                                 size_a_i_in => size_a_i_in,
                                                 size_a_j_in => size_a_j_in,
                                                 size_b_i_in => size_b_i_in,
                                                 size_b_j_in => size_b_j_in,

                                                 matrix_a_input => matrix_exponent,
                                                 matrix_b_input => matrix_data_b_int
                                               );

      vector_product := function_matrix_vector_product (
                                                        size_a_i_in => size_a_i_in,
                                                        size_a_j_in => size_b_j_in,
                                                        size_b_in   => size_b_j_in,

                                                        matrix_a_input => matrix_product,
                                                        vector_b_input => vector_data_u_input
                                                      );

      vector_x_output := function_vector_float_adder (
                                                      operation => '0',

                                                      size_in => size_a_j_in,

                                                      vector_a_input => vector_x_output,
                                                      vector_b_input => vector_product
                                                    );

    end loop;

    return vector_x_output;

  end function function_state_vector_state;

  ------------------------------------------------------------------------------
  -- STATE - TOP
  ------------------------------------------------------------------------------

  -- Evaluate the state-space response from the input sequence.

  function function_state_top (
    -- Extent along the reduction axis.
    length_k_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_a_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_c_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_d_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Active dimension lengths for the operation.
    size_k_i_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_j_in : in std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- State-space coefficients for the active dimensions.
    matrix_data_a_input : in matrix_buffer;
    matrix_data_b_input : in matrix_buffer;
    matrix_data_c_input : in matrix_buffer;
    matrix_data_d_input : in matrix_buffer;

    -- State-space coefficients for the active dimensions.
    matrix_data_k_input : in matrix_buffer;

    -- Input sequence for the state-space calculation.
    vector_data_u_input : in vector_buffer
  ) return vector_buffer is

    -- Buffered Y values returned by the calculation.
    variable vector_y_output : vector_buffer;

  begin

    -- x(k+1) = A·x(k) + B·u(k)
    -- y(k) = C·x(k) + D·u(k)

    -- x(k) = exp(A,k)·x(0) + summation(exp(A,k-j-1)·B·u(j))[j in 0 to k-1]
    -- y(k) = C·exp(A,k)·x(0) + summation(C·exp(A,k-j)·B·u(j))[j in 0 to k-1] + D·u(k)

    -- SIZE: A[N,N]; B[N,P]; C[Q,N]; D[Q,P]; K[P,P]; x[N,1]; y[Q,1]; u[P,1];

    vector_y_output := function_state_vector_output (
                                                     length_k_in => length_k_in,

                                                     size_a_i_in => size_a_i_in,
                                                     size_a_j_in => size_a_j_in,
                                                     size_b_i_in => size_b_i_in,
                                                     size_b_j_in => size_b_j_in,
                                                     size_c_i_in => size_c_i_in,
                                                     size_c_j_in => size_c_j_in,
                                                     size_d_i_in => size_d_i_in,
                                                     size_d_j_in => size_d_j_in,

                                                     size_k_i_in => size_k_i_in,
                                                     size_k_j_in => size_k_j_in,

                                                     matrix_data_a_input => matrix_data_a_input,
                                                     matrix_data_b_input => matrix_data_b_input,
                                                     matrix_data_c_input => matrix_data_c_input,
                                                     matrix_data_d_input => matrix_data_d_input,

                                                     matrix_data_k_input => matrix_data_k_input,

                                                     vector_data_u_input => vector_data_u_input
                                                   );

    return vector_y_output;

  end function function_state_top;

end package body model_state_vhdl_pkg;
