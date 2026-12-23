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

-- Collect the mathematical interfaces used by scalar and multidimensional operators.
package accelerator_math_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- MATH - ALGEBRA
  ------------------------------------------------------------------------------

  -- VECTOR
  component accelerator_dot_product is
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

      -- Active extent and data words.
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_vector_convolution is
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

      -- Active extent and data words.
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_vector_cosine_similarity is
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

      -- Active extent and data words.
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_vector_multiplication is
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

  component accelerator_vector_summation is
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

  component accelerator_vector_module is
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

      -- Active extent and data words.
      length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component accelerator_matrix_convolution is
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

  component accelerator_matrix_vector_convolution is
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

  component accelerator_matrix_inverse is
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

  component accelerator_matrix_multiplication is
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

  component accelerator_matrix_product is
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

  component accelerator_matrix_vector_product is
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

  component accelerator_transpose_vector_product is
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

  component accelerator_matrix_summation is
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

  component accelerator_matrix_transpose is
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
  component accelerator_tensor_convolution is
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

  component accelerator_tensor_matrix_convolution is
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

  component accelerator_tensor_inverse is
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

  component accelerator_tensor_product is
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

  component accelerator_tensor_matrix_product is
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

  component accelerator_tensor_transpose is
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
  component accelerator_scalar_cosh_function is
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

  component accelerator_scalar_exponentiator_function is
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

  component accelerator_scalar_logarithm_function is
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

  component accelerator_scalar_power_function is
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

  component accelerator_scalar_sinh_function is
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

  component accelerator_scalar_sqrt_function is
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

  component accelerator_scalar_tanh_function is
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
  component accelerator_vector_cosh_function is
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

  component accelerator_vector_exponentiator_function is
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

  component accelerator_vector_logarithm_function is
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

  component accelerator_vector_power_function is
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

  component accelerator_vector_sinh_function is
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

  component accelerator_vector_sqrt_function is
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

  component accelerator_vector_tanh_function is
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
  component accelerator_matrix_cosh_function is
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

  component accelerator_matrix_exponentiator_function is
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

  component accelerator_matrix_logarithm_function is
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

  component accelerator_matrix_power_function is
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

  component accelerator_matrix_sinh_function is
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

  component accelerator_matrix_sqrt_function is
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

  component accelerator_matrix_tanh_function is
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
  component accelerator_scalar_logistic_function is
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

  component accelerator_scalar_oneplus_function is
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
  component accelerator_vector_logistic_function is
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

  component accelerator_vector_oneplus_function is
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
  component accelerator_matrix_logistic_function is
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

  component accelerator_matrix_oneplus_function is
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
  component accelerator_vector_differentiation is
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

  component accelerator_vector_integration is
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

  component accelerator_vector_softmax is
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
  component accelerator_matrix_differentiation is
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

  component accelerator_matrix_integration is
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

  component accelerator_matrix_softmax is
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
  component accelerator_tensor_differentiation is
    generic (
      -- Word and control widths in bits.
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4
    );
    port (
      -- Processing clock and reset.
      clk : in    std_logic;
      rst : in    std_logic;

      -- Select the differentiation axis.
      control : in    std_logic_vector(1 downto 0);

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

  component accelerator_tensor_integration is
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

  component accelerator_tensor_softmax is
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

end package accelerator_math_vhdl_pkg;
