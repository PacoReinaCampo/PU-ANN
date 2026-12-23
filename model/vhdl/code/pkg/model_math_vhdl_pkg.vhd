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
  use ieee.math_real.all;
  use ieee.fixed_pkg.all;
  use ieee.float_pkg.all;
  use work.model_arithmetic_vhdl_pkg.all;

-- Collect the mathematical interfaces used by scalar and multidimensional operators.
package model_math_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- MATH - ALGEBRA
  ------------------------------------------------------------------------------

  -- VECTOR
  component model_dot_product is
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

      -- Operand transfer strobes.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Length parameter and data words.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_convolution is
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

      -- Operand transfer strobes.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Stream strobe.
      data_enable : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Length parameter and data words.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_cosine_similarity is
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

      -- Operand transfer strobes.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Length parameter and data words.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_multiplication is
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

      -- Operand transfer strobes.
      data_in_length_enable : in    std_logic;
      data_in_enable        : in    std_logic;

      -- Stream strobes.
      data_length_enable : out   std_logic;
      data_enable        : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_summation is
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

      -- Operand transfer strobes.
      data_in_length_enable : in    std_logic;
      data_in_enable        : in    std_logic;

      -- Stream strobes.
      data_length_enable : out   std_logic;
      data_enable        : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_module is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Stream strobe.
      data_enable : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Length parameter and data words.
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_convolution is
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

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_vector_convolution is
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
      data_b_in_enable   : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_inverse is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_multiplication is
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

      -- Operand transfer strobes.
      data_in_length_enable : in    std_logic;
      data_in_i_enable      : in    std_logic;
      data_in_j_enable      : in    std_logic;

      -- Stream strobes.
      data_length_enable : out   std_logic;
      data_i_enable      : out   std_logic;
      data_j_enable      : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_product is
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

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_vector_product is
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
      data_b_in_enable   : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_transpose_vector_product is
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

      -- Operand transfer strobes.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Stream strobe.
      data_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_a_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Operand and result words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_summation is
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

      -- Operand transfer strobes.
      data_in_length_enable : in    std_logic;
      data_in_i_enable      : in    std_logic;
      data_in_j_enable      : in    std_logic;

      -- Stream strobes.
      data_length_enable : out   std_logic;
      data_i_enable      : out   std_logic;
      data_j_enable      : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_transpose is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- TENSOR
  component model_tensor_convolution is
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
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_matrix_convolution is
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
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_inverse is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_product is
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
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_matrix_product is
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
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_transpose is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MATH - SERIES
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_cosh_function is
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

      -- Operand and result words.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_exponentiator_function is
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

      -- Operand and result words.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_logarithm_function is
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

      -- Operand and result words.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_power_function is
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

      -- Operand and result words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_sinh_function is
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

      -- Operand and result words.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_sqrt_function is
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

      -- Operand and result words.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_tanh_function is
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

      -- Operand and result words.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- VECTOR
  component model_vector_cosh_function is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_exponentiator_function is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_logarithm_function is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_power_function is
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

      -- Operand transfer strobes.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_sinh_function is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_sqrt_function is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_tanh_function is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_cosh_function is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_exponentiator_function is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_logarithm_function is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_power_function is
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

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_sinh_function is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_sqrt_function is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_tanh_function is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MATH - FUNCTION
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_logistic_function is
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

      -- Operand and result words.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_oneplus_function is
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

      -- Operand and result words.
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- VECTOR
  component model_vector_logistic_function is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_oneplus_function is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_logistic_function is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_oneplus_function is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- MATH - CALCULUS
  ------------------------------------------------------------------------------

  -- VECTOR
  component model_vector_differentiation is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Stream strobe.
      data_enable : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_integration is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Stream strobe.
      data_enable : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_softmax is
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

      -- Operand transfer strobe.
      data_in_enable : in    std_logic;

      -- Stream strobe.
      data_enable : out   std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_in  : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_differentiation is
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

      -- Select the differentiation axis.
      control : in    std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      length_j_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_integration is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_softmax is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- TENSOR
  component model_tensor_differentiation is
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

      -- Select the differentiation axis.
      control : in    std_logic_vector(1 downto 0);

      -- Operand transfer strobes for the active dimensions.
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      length_j_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      length_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out    : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_integration is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_softmax is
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
      data_in_i_enable : in    std_logic;
      data_in_j_enable : in    std_logic;
      data_in_k_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_i_enable : out   std_logic;
      data_j_enable : out   std_logic;
      data_k_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions, input operands and result word.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- MATH - ALGEBRA
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Reduce the inner dimension by addition to obtain a scalar result.

  function function_scalar_summation (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    scalar_input : vector_buffer

  ) return std_logic_vector;

  -- VECTOR

  -- Reduce corresponding vector products to a scalar.

  function function_dot_product (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer

  ) return vector_buffer;

  -- Accumulate shifted products for the vector convolution.

  function function_vector_convolution (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer

  ) return vector_buffer;

  -- Compare two vectors using their normalized dot product.

  function function_vector_cosine_similarity (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer

  ) return vector_buffer;

  -- Compute each element magnitude as the square root of its square.

  function function_vector_module (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer

  ) return vector_buffer;

  -- Reduce the inner dimension by multiplication to obtain a vector result.

  function function_vector_multiplication (
    -- Active dimension lengths for the operation.
    size_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : matrix_buffer

  ) return vector_buffer;

  -- Reduce the inner dimension by addition to obtain a vector result.

  function function_vector_summation (
    -- Active dimension lengths for the operation.
    size_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : matrix_buffer

  ) return vector_buffer;

  -- MATRIX

  -- Accumulate shifted products for the matrix convolution.

  function function_matrix_convolution (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer

  ) return matrix_buffer;

  -- Accumulate shifted products for the matrix and vector convolution.

  function function_matrix_vector_convolution (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- Use elimination to invert the active matrix data.

  function function_matrix_inverse (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer

  ) return matrix_buffer;

  -- Reduce the inner dimension by multiplication to obtain a matrix result.

  function function_matrix_multiplication (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : tensor_buffer

  ) return matrix_buffer;

  -- Accumulate products across the contracted dimension of the matrix operands.

  function function_matrix_product (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer

  ) return matrix_buffer;

  -- Accumulate products across the contracted dimension of the matrix and vector operands.

  function function_matrix_vector_product (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- Multiply a transposed operand by the input vector.

  function function_transpose_vector_product (
    -- Active dimension lengths for the operation.
    size_a_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return matrix_buffer;

  -- Reduce the inner dimension by addition to obtain a matrix result.

  function function_matrix_summation (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : tensor_buffer

  ) return matrix_buffer;

  -- Permute the coordinates of the active matrix elements.

  function function_matrix_transpose (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer

  ) return matrix_buffer;

  -- TENSOR

  -- Accumulate shifted products for the tensor convolution.

  function function_tensor_convolution (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer

  ) return tensor_buffer;

  -- Accumulate shifted products for the tensor and matrix convolution.

  function function_tensor_matrix_convolution (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- Use elimination to invert the active tensor data.

  function function_tensor_inverse (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer

  ) return tensor_buffer;

  -- Accumulate products across the contracted dimension of the tensor operands.

  function function_tensor_product (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer

  ) return tensor_buffer;

  -- Accumulate products across the contracted dimension of the tensor and matrix operands.

  function function_tensor_matrix_product (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- Permute the coordinates of the active tensor elements.

  function function_tensor_transpose (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer

  ) return tensor_buffer;

  ------------------------------------------------------------------------------
  -- MATH - FUNCTION
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Evaluate the logistic activation for the active scalar data.

  function function_scalar_logistic (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Evaluate the one-plus activation for the active scalar data.

  function function_scalar_oneplus (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- VECTOR

  -- Evaluate the logistic activation for the active vector data.

  function function_vector_logistic (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer;

  -- Evaluate the one-plus activation for the active vector data.

  function function_vector_oneplus (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer;

  -- MATRIX

  -- Evaluate the logistic activation for the active matrix data.

  function function_matrix_logistic (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer;

  -- Evaluate the one-plus activation for the active matrix data.

  function function_matrix_oneplus (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- MATH - CALCULUS
  ------------------------------------------------------------------------------

  -- VECTOR

  -- Compute differences of adjacent vector samples.

  function function_vector_differentiation (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer;

  -- Accumulate scaled vector samples along the integration axis.

  function function_vector_integration (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer;

  -- Normalize exponentials over the active vector data.

  function function_vector_softmax (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer;

  -- MATRIX

  -- Compute differences of adjacent matrix samples.

  function function_matrix_differentiation (
    -- Select the differentiation axis.
    control : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Step lengths along the active axes.
    length_i_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_j_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer;

  -- Accumulate scaled matrix samples along the integration axis.

  function function_matrix_integration (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer;

  -- Normalize exponentials over the active matrix data.

  function function_matrix_softmax (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer;

  -- TENSOR

  -- Compute differences of adjacent tensor samples.

  function function_tensor_differentiation (
    -- Select the differentiation axis.
    control : std_logic_vector(1 downto 0);

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Step lengths along the active axes.
    length_i_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_j_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_k_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer
  ) return tensor_buffer;

  -- Accumulate scaled tensor samples along the integration axis.

  function function_tensor_integration (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer
  ) return tensor_buffer;

  -- Normalize exponentials over the active tensor data.

  function function_tensor_softmax (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer
  ) return tensor_buffer;

  ------------------------------------------------------------------------------
  -- MATH - SERIES
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Evaluate the hyperbolic cosine for the active scalar data.

  function function_scalar_cosh (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Evaluate the exponential for the active scalar data.

  function function_scalar_exponentiator (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Evaluate the square root for the active scalar data.

  function function_scalar_sqrt (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Evaluate the power for the active scalar data.

  function function_scalar_power (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Evaluate the logarithm for the active scalar data.

  function function_scalar_logarithm (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Evaluate the hyperbolic sine for the active scalar data.

  function function_scalar_sinh (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- Evaluate the hyperbolic tangent for the active scalar data.

  function function_scalar_tanh (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector;

  -- VECTOR

  -- Evaluate the hyperbolic cosine for the active vector data.

  function function_vector_cosh (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer

  ) return vector_buffer;

  -- Evaluate the exponential for the active vector data.

  function function_vector_exponentiator (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer

  ) return vector_buffer;

  -- Evaluate the square root for the active vector data.

  function function_vector_sqrt (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer

  ) return vector_buffer;

  -- Evaluate the power for the active vector data.

  function function_vector_power (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer

  ) return vector_buffer;

  -- Evaluate the logarithm for the active vector data.

  function function_vector_logarithm (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer

  ) return vector_buffer;

  -- Evaluate the hyperbolic sine for the active vector data.

  function function_vector_sinh (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer

  ) return vector_buffer;

  -- Evaluate the hyperbolic tangent for the active vector data.

  function function_vector_tanh (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer

  ) return vector_buffer;

  -- MATRIX

  -- Evaluate the hyperbolic cosine for the active matrix data.

  function function_matrix_cosh (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer

  ) return matrix_buffer;

  -- Evaluate the exponential for the active matrix data.

  function function_matrix_exponentiator (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer

  ) return matrix_buffer;

  -- Evaluate the square root for the active matrix data.

  function function_matrix_sqrt (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer

  ) return matrix_buffer;

  -- Evaluate the power for the active matrix data.

  function function_matrix_power (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer

  ) return matrix_buffer;

  -- Evaluate the logarithm for the active matrix data.

  function function_matrix_logarithm (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer

  ) return matrix_buffer;

  -- Evaluate the hyperbolic sine for the active matrix data.

  function function_matrix_sinh (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer

  ) return matrix_buffer;

  -- Evaluate the hyperbolic tangent for the active matrix data.

  function function_matrix_tanh (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer

  ) return matrix_buffer;

  ------------------------------------------------------------------------------
  -- MATH - STATITICS
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Evaluate the mean for the active scalar data.

  function function_model_scalar_mean (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    scalar_input : vector_buffer
  ) return std_logic_vector;

  -- Evaluate the deviation for the active scalar data.

  function function_model_scalar_deviation (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Samples and reference mean for the deviation calculation.
    scalar_input : vector_buffer;
    scalar_mean  : std_logic_vector
  ) return std_logic_vector;

  -- VECTOR

  -- Evaluate the mean for the active vector data.

  function function_model_vector_mean (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : matrix_buffer
  ) return vector_buffer;

  -- Evaluate the deviation for the active vector data.

  function function_model_vector_deviation (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Samples and reference mean for the deviation calculation.
    vector_input : matrix_buffer;
    vector_mean  : vector_buffer
  ) return vector_buffer;

  -- MATRIX

  -- Evaluate the mean for the active matrix data.

  function function_model_matrix_mean (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : tensor_buffer
  ) return matrix_buffer;

  -- Evaluate the deviation for the active matrix data.

  function function_model_matrix_deviation (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Samples and reference mean for the deviation calculation.
    matrix_input : tensor_buffer;
    matrix_mean  : matrix_buffer
  ) return matrix_buffer;

end package model_math_vhdl_pkg;

-- Implement the math functions declared above.

package body model_math_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- MATH - ALGEBRA
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Reduce the inner dimension by addition to obtain a scalar result.

  function function_scalar_summation (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    scalar_input : vector_buffer

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := ZERO_DATA;

    for t in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_output := function_scalar_float_adder (
                                                    operation => '0',

                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => scalar_input(t)
                                                  );

    end loop;

    return scalar_output;

  end function function_scalar_summation;

  -- VECTOR

  -- Reduce corresponding vector products to a scalar.

  function function_dot_product (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer

  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Running sum and output storage for the reduction.
    variable total         : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_operation_int := function_scalar_float_multiplier (
                                                                scalar_a_input => vector_a_input(i),
                                                                scalar_b_input => vector_b_input(i)
                                                              );

      total := function_scalar_float_adder (
                                            operation => '0',

                                            scalar_a_input => scalar_operation_int,
                                            scalar_b_input => total
                                          );
      -- Retain each partial dot product in stream order.
      vector_output(i) := total;

    end loop;

    return vector_output;

  end function function_dot_product;

  -- Accumulate shifted products for the vector convolution.

  function function_vector_convolution (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer

  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      vector_output(i) := ZERO_DATA;

      for m in 0 to i loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => vector_a_input(m),
                                                                  scalar_b_input => vector_b_input(i - m)
                                                                );

        vector_output(i) := function_scalar_float_adder (
                                                         operation => '0',

                                                         scalar_a_input => scalar_operation_int,
                                                         scalar_b_input => vector_output(i)
                                                       );

      end loop;

    end loop;

    return vector_output;

  end function function_vector_convolution;

  -- Compare two vectors using their normalized dot product.

  function function_vector_cosine_similarity (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer

  ) return vector_buffer is

    -- Dot product and intermediate normalization terms.
    variable dot           : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable norm_a        : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable norm_b        : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable denominator   : std_logic_vector(DATA_SIZE - 1 downto 0) := ZERO_DATA;
    variable vector_output : vector_buffer                            := (others => ZERO_DATA);

  begin

    -- Prefix results support streaming. Empty memory rows have zero similarity.
    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      dot    := function_scalar_float_adder('0', dot, function_scalar_float_multiplier(vector_a_input(i), vector_b_input(i)));
      norm_a := function_scalar_float_adder('0', norm_a, function_scalar_float_multiplier(vector_a_input(i), vector_a_input(i)));
      norm_b := function_scalar_float_adder('0', norm_b, function_scalar_float_multiplier(vector_b_input(i), vector_b_input(i)));

      if norm_a = norm_b then
        denominator := norm_a;
      else
        denominator := function_scalar_float_multiplier(function_scalar_sqrt(norm_a), function_scalar_sqrt(norm_b));
      end if;

      if denominator /= ZERO_DATA then
        vector_output(i) := function_scalar_float_divider(dot, denominator);
      end if;

    end loop;

    return vector_output;

  end function function_vector_cosine_similarity;

  -- Compute each element magnitude as the square root of its square.

  function function_vector_module (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer

  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_operation_int := function_scalar_float_multiplier (
                                                                scalar_a_input => vector_input(i),
                                                                scalar_b_input => vector_input(i)
                                                              );

      vector_output(i) := function_scalar_float_adder (
                                                       operation => '0',

                                                       scalar_a_input => scalar_operation_int,
                                                       scalar_b_input => vector_output(i)
                                                     );

    end loop;

    for i in 0 to to_integer(unsigned(length_in)) - 1 loop

      vector_output(i) := function_scalar_sqrt (
                                                scalar_input => vector_output(i)
                                              );

    end loop;

    return vector_output;

  end function function_vector_module;

  -- Reduce the inner dimension by multiplication to obtain a vector result.

  function function_vector_multiplication (
    -- Active dimension lengths for the operation.
    size_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : matrix_buffer

  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := ONE_DATA;

    end loop;

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for t in 0 to to_integer(unsigned(length_in)) - 1 loop

        vector_output(i) := function_scalar_float_multiplier (
                                                              scalar_a_input => vector_output(i),
                                                              scalar_b_input => vector_input(i, t)
                                                            );

      end loop;

    end loop;

    return vector_output;

  end function function_vector_multiplication;

  -- Reduce the inner dimension by addition to obtain a vector result.

  function function_vector_summation (
    -- Active dimension lengths for the operation.
    size_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : matrix_buffer

  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for t in 0 to to_integer(unsigned(length_in)) - 1 loop

        vector_output(i) := function_scalar_float_adder (
                                                         operation => '0',
                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => vector_input(i, t)
                                                       );

      end loop;

    end loop;

    return vector_output;

  end function function_vector_summation;

  -- MATRIX

  -- Accumulate shifted products for the matrix convolution.

  function function_matrix_convolution (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        for m in 0 to i loop

          for n in 0 to j loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => matrix_a_input(m, n),
                                                                      scalar_b_input => matrix_b_input(i - m, j - n)
                                                                    );

            matrix_output(i, j) := function_scalar_float_adder (
                                                                operation => '0',

                                                                scalar_a_input => scalar_operation_int,
                                                                scalar_b_input => matrix_output(i, j)
                                                              );

          end loop;

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_convolution;

  -- Accumulate shifted products for the matrix and vector convolution.

  function function_matrix_vector_convolution (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      vector_output(i) := ZERO_DATA;

      for j in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

        for m in 0 to i loop

          for n in 0 to j loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => matrix_a_input(m, n),
                                                                      scalar_b_input => vector_b_input(j - n)
                                                                    );

            vector_output(i) := function_scalar_float_adder (
                                                             operation => '0',

                                                             scalar_a_input => scalar_operation_int,
                                                             scalar_b_input => vector_output(i)
                                                           );

          end loop;

        end loop;

      end loop;

    end loop;

    return vector_output;

  end function function_matrix_vector_convolution;

  -- Use elimination to invert the active matrix data.

  function function_matrix_inverse (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Reserve a second vector width for the augmented system.

    type augmented_vector_buffer_t is array(2 * CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Reserve twice the column capacity for matrix elimination.

    type augmented_matrix_buffer_t is array(CONTROL_SIZE - 1 downto 0, 2 * CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Active extent used by the reduction.
    variable n : integer;

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

    -- Temporary vector operands retained across calculation steps.
    variable vector_in_int : augmented_vector_buffer_t;
    variable matrix_in_int : augmented_matrix_buffer_t;

    -- Temporary scalar operands retained across calculation steps.
    variable scalar_ratio_int : std_logic_vector(DATA_SIZE - 1 downto 0);
    variable scalar_sum_int   : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    if size_i_in /= size_j_in then
      return (others => (others => (others => 'X')));
    end if;

    -- Augmenting Identity Matrix of Order SIZE_IN
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_in_int(i, j) := matrix_input(i, j);

        if (i = j) then
          matrix_in_int(i, j + to_integer(unsigned(size_j_in))) := ONE_DATA;
        else
          matrix_in_int(i, j + to_integer(unsigned(size_j_in))) := ZERO_DATA;
        end if;

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      -- Search the reduced matrix. A singular matrix has no inverse.
      n := i;

      while n < to_integer(unsigned(size_i_in)) loop

        exit when matrix_in_int(n, i)(DATA_SIZE - 2 downto 0) /= ZERO_DATA(DATA_SIZE - 2 downto 0);
        n := n + 1;

      end loop;

      if n = to_integer(unsigned(size_i_in)) then
        return (others => (others => (others => 'X')));
      elsif n /= i then

        for j in 0 to 2 * to_integer(unsigned(size_j_in)) - 1 loop

          vector_in_int(j)    := matrix_in_int(i, j);
          matrix_in_int(i, j) := matrix_in_int(n, j);
          matrix_in_int(n, j) := vector_in_int(j);

        end loop;

      end if;

      -- Applying Gauss Jordan Elimination
      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        if (i /= j) then
          scalar_ratio_int := function_scalar_float_divider (
                                                             scalar_a_input => matrix_in_int(j, i),
                                                             scalar_b_input => matrix_in_int(i, i)
                                                           );

          for m in 0 to 2 * to_integer(unsigned(size_j_in)) - 1 loop

            scalar_sum_int := function_scalar_float_multiplier (
                                                                scalar_a_input => scalar_ratio_int,
                                                                scalar_b_input => matrix_in_int(i, m)
                                                              );

            matrix_in_int(j, m) := function_scalar_float_adder (
                                                                operation => '1',

                                                                scalar_a_input => matrix_in_int(j, m),
                                                                scalar_b_input => scalar_sum_int
                                                              );

          end loop;

        end if;

      end loop;

    end loop;

    -- Row Operation to Make Principal Diagonal to 1
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in to_integer(unsigned(size_j_in)) to 2 * to_integer(unsigned(size_j_in)) - 1 loop

        matrix_in_int(i, j) := function_scalar_float_divider (
                                                              scalar_a_input => matrix_in_int(i, j),
                                                              scalar_b_input => matrix_in_int(i, i)
                                                            );

      end loop;

    end loop;

    -- Output
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := matrix_in_int(i, j + to_integer(unsigned(size_j_in)));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_inverse;

  -- Reduce the inner dimension by multiplication to obtain a matrix result.

  function function_matrix_multiplication (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : tensor_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := ONE_DATA;

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for t in 0 to to_integer(unsigned(length_in)) - 1 loop

          matrix_output(i, j) := function_scalar_float_multiplier (
                                                                   scalar_a_input => matrix_output(i, j),
                                                                   scalar_b_input => matrix_input(i, j, t)
                                                                 );

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_multiplication;

  -- Accumulate products across the contracted dimension of the matrix operands.

  function function_matrix_product (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        for m in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => matrix_a_input(i, m),
                                                                    scalar_b_input => matrix_b_input(m, j)
                                                                  );

          matrix_output(i, j) := function_scalar_float_adder (
                                                              operation => '0',

                                                              scalar_a_input => scalar_operation_int,
                                                              scalar_b_input => matrix_output(i, j)
                                                            );

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_product;

  -- Accumulate products across the contracted dimension of the matrix and vector operands.

  function function_matrix_vector_product (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in   : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      vector_output(i) := ZERO_DATA;

      for m in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => matrix_a_input(i, m),
                                                                  scalar_b_input => vector_b_input(m)
                                                                );

        vector_output(i) := function_scalar_float_adder (
                                                         operation => '0',

                                                         scalar_a_input => scalar_operation_int,
                                                         scalar_b_input => vector_output(i)
                                                       );

      end loop;

    end loop;

    return vector_output;

  end function function_matrix_vector_product;

  -- Multiply a transposed operand by the input vector.

  function function_transpose_vector_product (
    -- Active dimension lengths for the operation.
    size_a_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Outer product, one multiplication per output element.
    for i in 0 to to_integer(unsigned(size_a_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_in)) - 1 loop

        matrix_output(i, j) := function_scalar_float_multiplier(vector_a_input(i), vector_b_input(j));

      end loop;

    end loop;

    return matrix_output;

  end function function_transpose_vector_product;

  -- Reduce the inner dimension by addition to obtain a matrix result.

  function function_matrix_summation (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    length_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : tensor_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    matrix_output := (others => (others => ZERO_DATA));

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for t in 0 to to_integer(unsigned(length_in)) - 1 loop

          matrix_output(i, j) := function_scalar_float_adder (
                                                              operation => '0',

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => matrix_input(i, j, t)
                                                            );

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_summation;

  -- Permute the coordinates of the active matrix elements.

  function function_matrix_transpose (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := matrix_input(j, i);

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_transpose;

  -- TENSOR

  -- Accumulate shifted products for the tensor convolution.

  function function_tensor_convolution (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_b_k_in)) - 1 loop

          tensor_output(i, j, k) := ZERO_DATA;

          for m in 0 to i loop

            for n in 0 to j loop

              for p in 0 to k loop

                scalar_operation_int := function_scalar_float_multiplier (
                                                                          scalar_a_input => tensor_a_input(m, n, p),
                                                                          scalar_b_input => tensor_b_input(i - m, j - n, k - p)
                                                                        );

                tensor_output(i, j, k) := function_scalar_float_adder (
                                                                       operation => '0',

                                                                       scalar_a_input => scalar_operation_int,
                                                                       scalar_b_input => tensor_output(i, j, k)
                                                                     );

              end loop;

            end loop;

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_convolution;

  -- Accumulate shifted products for the tensor and matrix convolution.

  function function_tensor_matrix_convolution (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        for k in 0 to to_integer(unsigned(size_a_k_in)) - 1 loop

          for m in 0 to i loop

            for n in 0 to j loop

              for p in 0 to k loop

                scalar_operation_int := function_scalar_float_multiplier (
                                                                          scalar_a_input => tensor_a_input(m, n, p),
                                                                          scalar_b_input => matrix_b_input(i - m, j - n)
                                                                        );

                matrix_output(i, j) := function_scalar_float_adder (
                                                                    operation => '0',

                                                                    scalar_a_input => scalar_operation_int,
                                                                    scalar_b_input => matrix_output(i, j)
                                                                  );

              end loop;

            end loop;

          end loop;

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_tensor_matrix_convolution;

  -- Use elimination to invert the active tensor data.

  function function_tensor_inverse (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

    -- Temporary tensor operands retained across calculation steps.
    variable tensor_in_int : tensor_buffer;

    -- Temporary values for exchanging entries during elimination.
    variable data_interchange_in_int  : vector_buffer;
    variable data_interchange_out_int : vector_buffer;

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Quotient used to normalize the pivot.
    variable data_quotient_int : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    tensor_in_int := tensor_input;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (i = j and j = k) then
            tensor_output(i, j, k) := ONE_DATA;
          else
            tensor_output(i, j, k) := ZERO_DATA;
          end if;

        end loop;

      end loop;

    end loop;

    for m in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      if (tensor_in_int(m, m, m) = ZERO_DATA) then

        for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

          if (tensor_in_int(i, m, m) /= ZERO_DATA) then

            for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

              if (tensor_in_int(i, j, m) /= ZERO_DATA) then

                for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

                  data_interchange_in_int(k)  := tensor_in_int(m, m, k);
                  data_interchange_out_int(k) := tensor_output(m, m, k);

                  tensor_in_int(m, m, k) := tensor_in_int(i, j, k);
                  tensor_output(m, m, k) := tensor_output(i, j, k);

                  tensor_in_int(i, j, k) := data_interchange_in_int(k);
                  tensor_output(i, j, k) := data_interchange_out_int(k);

                end loop;

              end if;

            end loop;

          end if;

        end loop;

      end if;

      for i in m + 1 to to_integer(unsigned(size_i_in)) - 1 loop

        data_quotient_int := function_scalar_float_divider (
                                                            scalar_a_input => tensor_in_int(i, m, m),
                                                            scalar_b_input => tensor_in_int(m, m, m)
                                                          );

        for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

          for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => data_quotient_int,
                                                                      scalar_b_input => tensor_in_int(m, j, k)
                                                                    );

            tensor_in_int(i, j, k) := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => tensor_in_int(i, j, k),
                                                                   scalar_b_input => scalar_operation_int
                                                                 );

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => data_quotient_int,
                                                                      scalar_b_input => tensor_output(m, j, k)
                                                                    );

            tensor_output(i, j, k) := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => tensor_output(i, j, k),
                                                                   scalar_b_input => scalar_operation_int
                                                                 );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_inverse;

  -- Accumulate products across the contracted dimension of the tensor operands.

  function function_tensor_product (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_b_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_b_k_in)) - 1 loop

          tensor_output(i, j, k) := ZERO_DATA;

          for m in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

            scalar_operation_int := function_scalar_float_multiplier (
                                                                      scalar_a_input => tensor_a_input(i, j, m),
                                                                      scalar_b_input => tensor_b_input(i, m, k)
                                                                    );

            tensor_output(i, j, k) := function_scalar_float_adder (
                                                                   operation => '0',

                                                                   scalar_a_input => scalar_operation_int,
                                                                   scalar_b_input => tensor_output(i, j, k)
                                                                 );

          end loop;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_product;

  -- Accumulate products across the contracted dimension of the tensor and matrix operands.

  function function_tensor_matrix_product (
    -- Active dimension lengths for the operation.
    size_a_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_a_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_a_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_a_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        for m in 0 to to_integer(unsigned(size_a_k_in)) - 1 loop

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => tensor_a_input(i, j, m),
                                                                    scalar_b_input => matrix_b_input(i, m)
                                                                  );

          matrix_output(i, j) := function_scalar_float_adder (
                                                              operation => '0',

                                                              scalar_a_input => scalar_operation_int,
                                                              scalar_b_input => matrix_output(i, j)
                                                            );

        end loop;

      end loop;

    end loop;

    return matrix_output;

  end function function_tensor_matrix_product;

  -- Permute the coordinates of the active tensor elements.

  function function_tensor_transpose (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := tensor_input(i, j, k);

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_transpose;

  ------------------------------------------------------------------------------
  -- MATH - FUNCTION
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Evaluate the logistic activation for the active scalar data.

  function function_scalar_logistic (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Real-valued workspace for the function evaluation.
    variable x     : real := to_real(to_float(scalar_input, float64'high, -float64'low));
    variable decay : real := exp(-abs(x));
    variable value : real;

  begin

    -- Keep the exponent nonpositive for either sign of the input.
    if x < 0.0 then
      value := decay / (1.0 + decay);
    else
      value := 1.0 / (1.0 + decay);
    end if;

    return to_slv(to_float(value, float64'high, -float64'low));

  end function function_scalar_logistic;

  -- Evaluate the one-plus activation for the active scalar data.

  function function_scalar_oneplus (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Real-valued workspace for the function evaluation.
    variable x    : real := to_real(to_float(scalar_input, float64'high, -float64'low));
    variable base : real := 1.0;

  begin

    if x > 0.0 then base := base + x; end if;

    return to_slv(to_float(base + log(1.0 + exp(-abs(x))), float64'high, -float64'low));

  end function function_scalar_oneplus;

  -- VECTOR

  -- Evaluate the logistic activation for the active vector data.

  function function_vector_logistic (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := function_scalar_logistic(vector_input(i));

    end loop;

    return vector_output;

  end function function_vector_logistic;

  -- Evaluate the one-plus activation for the active vector data.

  function function_vector_oneplus (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := function_scalar_oneplus(vector_input(i));

    end loop;

    return vector_output;

  end function function_vector_oneplus;

  -- MATRIX

  -- Evaluate the logistic activation for the active matrix data.

  function function_matrix_logistic (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := function_scalar_logistic(matrix_input(i, j));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_logistic;

  -- Evaluate the one-plus activation for the active matrix data.

  function function_matrix_oneplus (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := function_scalar_oneplus(matrix_input(i, j));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_oneplus;

  ------------------------------------------------------------------------------
  -- MATH - CALCULUS
  ------------------------------------------------------------------------------

  -- VECTOR

  -- Compute differences of adjacent vector samples.

  function function_vector_differentiation (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      if (i = 0) then
        vector_output(i) := ZERO_DATA;
      else
        scalar_operation_int := function_scalar_float_adder (
                                                             operation => '1',

                                                             scalar_a_input => vector_input(i),
                                                             scalar_b_input => vector_input(i - 1)
                                                           );

        vector_output(i) := function_scalar_float_divider (
                                                           scalar_a_input => scalar_operation_int,
                                                           scalar_b_input => length_in
                                                         );
      end if;

    end loop;

    return vector_output;

  end function function_vector_differentiation;

  -- Accumulate scaled vector samples along the integration axis.

  function function_vector_integration (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := ZERO_DATA;

      scalar_operation_int := function_scalar_float_multiplier (
                                                                scalar_a_input => vector_input(i),
                                                                scalar_b_input => length_in
                                                              );

      vector_output(i) := function_scalar_float_adder (
                                                       operation => '0',

                                                       scalar_a_input => scalar_operation_int,
                                                       scalar_b_input => vector_output(i)
                                                     );

    end loop;

    return vector_output;

  end function function_vector_integration;

  -- Normalize exponentials over the active vector data.

  function function_vector_softmax (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Number of active entries included in the softmax denominator.
    constant LENGTH : natural := to_integer(unsigned(size_in));

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer := (others => ZERO_DATA);
    variable values        : real_vector(vector_buffer'range);
    variable maximum       : real          := 0.0;
    variable total         : real          := 0.0;

  begin

    -- Subtract the maximum before exponentiation. Normalize the complete vector.
    for i in 0 to LENGTH - 1 loop

      values(i) := to_real(to_float(vector_input(i), float64'high, -float64'low));

      if i = 0 or values(i) > maximum then maximum := values(i); end if;

    end loop;

    for i in 0 to LENGTH - 1 loop

      values(i) := exp(values(i) - maximum);
      total     := total + values(i);

    end loop;

    for i in 0 to LENGTH - 1 loop

      vector_output(i) := to_slv(to_float(values(i) / total, float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_softmax;

  -- MATRIX

  -- Compute differences of adjacent matrix samples.

  function function_matrix_differentiation (
    -- Select the differentiation axis.
    control : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Step lengths along the active axes.
    length_i_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_j_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        if (control = '0') then
          if (i = 0) then
            matrix_output(i, j) := ZERO_DATA;
          else
            scalar_operation_int := function_scalar_float_adder (
                                                                 operation => '1',

                                                                 scalar_a_input => matrix_input(i, j),
                                                                 scalar_b_input => matrix_input(i - 1, j)
                                                               );

            matrix_output(i, j) := function_scalar_float_divider (
                                                                  scalar_a_input => scalar_operation_int,
                                                                  scalar_b_input => length_i_in
                                                                );
          end if;
        elsif (control = '1') then
          if (j = 0) then
            matrix_output(i, j) := ZERO_DATA;
          else
            scalar_operation_int := function_scalar_float_adder (
                                                                 operation => '1',

                                                                 scalar_a_input => matrix_input(i, j),
                                                                 scalar_b_input => matrix_input(i, j - 1)
                                                               );

            matrix_output(i, j) := function_scalar_float_divider (
                                                                  scalar_a_input => scalar_operation_int,
                                                                  scalar_b_input => length_j_in
                                                                );
          end if;
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_differentiation;

  -- Accumulate scaled matrix samples along the integration axis.

  function function_matrix_integration (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := ZERO_DATA;

        scalar_operation_int := function_scalar_float_multiplier (
                                                                  scalar_a_input => matrix_input(i, j),
                                                                  scalar_b_input => length_in
                                                                );

        matrix_output(i, j) := function_scalar_float_adder (
                                                            operation => '0',

                                                            scalar_a_input => scalar_operation_int,
                                                            scalar_b_input => matrix_output(i, j)
                                                          );

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_integration;

  -- Normalize exponentials over the active matrix data.

  function function_matrix_softmax (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;
    variable row           : vector_buffer;

  begin

    -- Normalize each slice along the last axis.
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        row(j) := matrix_input(i, j);

      end loop;

      row := function_vector_softmax(size_j_in, row);

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := row(j);

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_softmax;

  -- TENSOR

  -- Compute differences of adjacent tensor samples.

  function function_tensor_differentiation (
    -- Select the differentiation axis.
    control : std_logic_vector(1 downto 0);

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Step lengths along the active axes.
    length_i_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_j_in : std_logic_vector(DATA_SIZE - 1 downto 0);
    length_k_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (control = "01") then
            if (i = 0) then
              tensor_output(i, j, k) := ZERO_DATA;
            else
              scalar_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => tensor_input(i, j, k),
                                                                   scalar_b_input => tensor_input(i - 1, j, k)
                                                                 );

              tensor_output(i, j, k) := function_scalar_float_divider (
                                                                       scalar_a_input => scalar_operation_int,
                                                                       scalar_b_input => length_i_in
                                                                     );
            end if;
          elsif (control = "10") then
            if (j = 0) then
              tensor_output(i, j, k) := ZERO_DATA;
            else
              scalar_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => tensor_input(i, j, k),
                                                                   scalar_b_input => tensor_input(i, j - 1, k)
                                                                 );

              tensor_output(i, j, k) := function_scalar_float_divider (
                                                                       scalar_a_input => scalar_operation_int,
                                                                       scalar_b_input => length_j_in
                                                                     );
            end if;
          elsif (control = "11") then
            if (k = 0) then
              tensor_output(i, j, k) := ZERO_DATA;
            else
              scalar_operation_int := function_scalar_float_adder (
                                                                   operation => '1',

                                                                   scalar_a_input => tensor_input(i, j, k),
                                                                   scalar_b_input => tensor_input(i, j, k - 1)
                                                                 );

              tensor_output(i, j, k) := function_scalar_float_divider (
                                                                       scalar_a_input => scalar_operation_int,
                                                                       scalar_b_input => length_k_in
                                                                     );
            end if;
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_differentiation;

  -- Accumulate scaled tensor samples along the integration axis.

  function function_tensor_integration (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer
  ) return tensor_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := ZERO_DATA;

          scalar_operation_int := function_scalar_float_multiplier (
                                                                    scalar_a_input => tensor_input(i, j, k),
                                                                    scalar_b_input => length_in
                                                                  );

          tensor_output(i, j, k) := function_scalar_float_adder (
                                                                 operation => '0',

                                                                 scalar_a_input => scalar_operation_int,
                                                                 scalar_b_input => tensor_output(i, j, k)
                                                               );

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_integration;

  -- Normalize exponentials over the active tensor data.

  function function_tensor_softmax (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    tensor_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;
    variable row           : vector_buffer;

  begin

    -- Normalize each slice along the last axis.
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          row(k) := tensor_input(i, j, k);

        end loop;

        row := function_vector_softmax(size_k_in, row);

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := row(k);

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_softmax;

  ------------------------------------------------------------------------------
  -- MATH - SERIES
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Evaluate the hyperbolic cosine for the active scalar data.

  function function_scalar_cosh (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(cosh(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_cosh;

  -- Evaluate the exponential for the active scalar data.

  function function_scalar_exponentiator (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(exp(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_exponentiator;

  -- Evaluate the square root for the active scalar data.

  function function_scalar_sqrt (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(sqrt(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_sqrt;

  -- Evaluate the power for the active scalar data.

  function function_scalar_power (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) ** to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_power;

  -- Evaluate the logarithm for the active scalar data.

  function function_scalar_logarithm (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(log(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_logarithm;

  -- Evaluate the hyperbolic sine for the active scalar data.

  function function_scalar_sinh (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(sinh(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_sinh;

  -- Evaluate the hyperbolic tangent for the active scalar data.

  function function_scalar_tanh (
    -- Values to process within the active range.
    scalar_input : std_logic_vector(DATA_SIZE - 1 downto 0)

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(tanh(to_real(to_float(scalar_input, float64'high, -float64'low))), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_tanh;

  -- VECTOR

  -- Evaluate the hyperbolic cosine for the active vector data.

  function function_vector_cosh (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(cosh(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_cosh;

  -- Evaluate the exponential for the active vector data.

  function function_vector_exponentiator (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(exp(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_exponentiator;

  -- Evaluate the square root for the active vector data.

  function function_vector_sqrt (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(sqrt(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_sqrt;

  -- Evaluate the power for the active vector data.

  function function_vector_power (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer

  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) ** to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_power;

  -- Evaluate the logarithm for the active vector data.

  function function_vector_logarithm (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(log(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_logarithm;

  -- Evaluate the hyperbolic sine for the active vector data.

  function function_vector_sinh (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(sinh(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_sinh;

  -- Evaluate the hyperbolic tangent for the active vector data.

  function function_vector_tanh (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : vector_buffer
  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := to_slv(to_float(tanh(to_real(to_float(vector_input(i), float64'high, -float64'low))), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_tanh;

  -- MATRIX

  -- Evaluate the hyperbolic cosine for the active matrix data.

  function function_matrix_cosh (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(cosh(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_cosh;

  -- Evaluate the exponential for the active matrix data.

  function function_matrix_exponentiator (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(exp(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_exponentiator;

  -- Evaluate the square root for the active matrix data.

  function function_matrix_sqrt (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(sqrt(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_sqrt;

  -- Evaluate the power for the active matrix data.

  function function_matrix_power (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer

  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) ** to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_power;

  -- Evaluate the logarithm for the active matrix data.

  function function_matrix_logarithm (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(log(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_logarithm;

  -- Evaluate the hyperbolic sine for the active matrix data.

  function function_matrix_sinh (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(sinh(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_sinh;

  -- Evaluate the hyperbolic tangent for the active matrix data.

  function function_matrix_tanh (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : matrix_buffer
  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := to_slv(to_float(tanh(to_real(to_float(matrix_input(i, j), float64'high, -float64'low))), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_tanh;

  ------------------------------------------------------------------------------
  -- MATH - STATITICS
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Evaluate the mean for the active scalar data.

  function function_model_scalar_mean (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    scalar_input : vector_buffer

  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := ZERO_DATA;

    for m in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_output := function_scalar_float_adder (
                                                    operation => '0',

                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => scalar_input(m)
                                                  );

    end loop;

    scalar_output := function_scalar_float_divider (
                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => length_in
                                                  );

    return scalar_output;

  end function function_model_scalar_mean;

  -- Evaluate the deviation for the active scalar data.

  function function_model_scalar_deviation (
    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Samples and reference mean for the deviation calculation.
    scalar_input : vector_buffer;
    scalar_mean  : std_logic_vector

  ) return std_logic_vector is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := ZERO_DATA;

    for m in 0 to to_integer(unsigned(length_in)) - 1 loop

      scalar_output := function_scalar_float_adder (
                                                    operation => '0',

                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => scalar_input(m)
                                                  );

      scalar_operation_int := function_scalar_power (
                                                     scalar_a_input => scalar_mean,
                                                     scalar_b_input => TWO_DATA
                                                   );

      scalar_output := function_scalar_float_adder (
                                                    operation => '1',

                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => scalar_operation_int
                                                  );

    end loop;

    scalar_output := function_scalar_float_divider (
                                                    scalar_a_input => scalar_output,
                                                    scalar_b_input => length_in
                                                  );

    scalar_output := function_scalar_sqrt (
                                           scalar_input => scalar_output
                                         );

    return scalar_output;

  end function function_model_scalar_deviation;

  -- VECTOR

  -- Evaluate the mean for the active vector data.

  function function_model_vector_mean (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    vector_input : matrix_buffer

  ) return vector_buffer is

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for m in 0 to to_integer(unsigned(length_in)) - 1 loop

        vector_output(i) := function_scalar_float_adder (
                                                         operation => '0',

                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => vector_input(i, m)
                                                       );

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := function_scalar_float_divider (
                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => length_in
                                                       );

    end loop;

    return vector_output;

  end function function_model_vector_mean;

  -- Evaluate the deviation for the active vector data.

  function function_model_vector_deviation (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Samples and reference mean for the deviation calculation.
    vector_input : matrix_buffer;
    vector_mean  : vector_buffer

  ) return vector_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active vector values.
    variable vector_output : vector_buffer;

  begin

    -- Data Inputs
    vector_output := (others => ZERO_DATA);

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      for m in 0 to to_integer(unsigned(length_in)) - 1 loop

        vector_output(i) := function_scalar_float_adder (
                                                         operation => '0',

                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => vector_input(i, m)
                                                       );

        scalar_operation_int := function_scalar_power (
                                                       scalar_a_input => vector_mean(i),
                                                       scalar_b_input => TWO_DATA
                                                     );

        vector_output(i) := function_scalar_float_adder (
                                                         operation => '1',

                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => scalar_operation_int
                                                       );

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_in)) - 1 loop

      vector_output(i) := function_scalar_float_divider (
                                                         scalar_a_input => vector_output(i),
                                                         scalar_b_input => length_in
                                                       );

    end loop;

    vector_output := function_vector_sqrt (
                                           size_in => size_in,

                                           vector_input => vector_output
                                         );

    return vector_output;

  end function function_model_vector_deviation;

  -- MATRIX

  -- Evaluate the mean for the active matrix data.

  function function_model_matrix_mean (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Values to process within the active range.
    matrix_input : tensor_buffer

  ) return matrix_buffer is

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    matrix_output := (others => (others => ZERO_DATA));

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for m in 0 to to_integer(unsigned(length_in)) - 1 loop

          matrix_output(i, j) := function_scalar_float_adder (
                                                              operation => '0',

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => matrix_input(i, j, m)
                                                            );

        end loop;

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := function_scalar_float_divider (

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => length_in
                                                            );

      end loop;

    end loop;

    return matrix_output;

  end function function_model_matrix_mean;

  -- Evaluate the deviation for the active matrix data.

  function function_model_matrix_deviation (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter for the active samples.
    length_in : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Samples and reference mean for the deviation calculation.
    matrix_input : tensor_buffer;
    matrix_mean  : matrix_buffer
  ) return matrix_buffer is

    -- Intermediate scalar values between arithmetic steps.
    variable scalar_operation_int : std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Result storage for the active matrix values.
    variable matrix_output : matrix_buffer;

  begin

    -- Data Inputs
    matrix_output := (others => (others => ZERO_DATA));

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for m in 0 to to_integer(unsigned(length_in)) - 1 loop

          matrix_output(i, j) := function_scalar_float_adder (
                                                              operation => '0',

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => matrix_input(i, j, m)
                                                            );

          scalar_operation_int := function_scalar_power (
                                                         scalar_a_input => matrix_mean(i, j),
                                                         scalar_b_input => TWO_DATA
                                                       );

          matrix_output(i, j) := function_scalar_float_adder (
                                                              operation => '1',

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => scalar_operation_int
                                                            );

        end loop;

      end loop;

    end loop;

    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        matrix_output(i, j) := function_scalar_float_divider (

                                                              scalar_a_input => matrix_output(i, j),
                                                              scalar_b_input => length_in
                                                            );

      end loop;

    end loop;

    matrix_output := function_matrix_sqrt (
                                           size_i_in => size_i_in,
                                           size_j_in => size_j_in,

                                           matrix_input => matrix_output
                                         );

    return matrix_output;

  end function function_model_matrix_deviation;

end package body model_math_vhdl_pkg;
