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

-- Share numeric constants, operand types and arithmetic operations across the datapath.
package model_arithmetic_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Word and control widths in bits.
  constant DATA_SIZE    : integer := 64;
  constant CONTROL_SIZE : integer := 4;

  -- Encoded index and count values.
  constant ZERO_CONTROL  : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(0, CONTROL_SIZE));
  constant ONE_CONTROL   : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(1, CONTROL_SIZE));
  constant TWO_CONTROL   : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(2, CONTROL_SIZE));
  constant THREE_CONTROL : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(3, CONTROL_SIZE));
  constant FOUR_CONTROL  : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(4, CONTROL_SIZE));
  constant FIVE_CONTROL  : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(5, CONTROL_SIZE));

  -- Unsigned integer operands at the datapath width.
  constant ZERO_UDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(0, DATA_SIZE));
  constant ONE_UDATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(1, DATA_SIZE));
  constant TWO_UDATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(2, DATA_SIZE));
  constant THREE_UDATA : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(3, DATA_SIZE));
  constant FOUR_UDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(4, DATA_SIZE));
  constant FIVE_UDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(5, DATA_SIZE));

  -- Signed integer operands at the datapath width.
  constant ZERO_SDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(0, DATA_SIZE));
  constant ONE_SDATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(1, DATA_SIZE));
  constant TWO_SDATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(2, DATA_SIZE));
  constant THREE_SDATA : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(3, DATA_SIZE));
  constant FOUR_SDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(4, DATA_SIZE));
  constant FIVE_SDATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(5, DATA_SIZE));

  -- Real values used to construct the floating-point words.
  constant ZERO_REAL  : real := 0.0;
  constant ONE_REAL   : real := 1.0;
  constant TWO_REAL   : real := 2.0;
  constant THREE_REAL : real := 3.0;
  constant FOUR_REAL  : real := 4.0;
  constant FIVE_REAL  : real := 5.0;

  -- Binary64 encodings of the corresponding real values.
  constant ZERO_DATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(ZERO_REAL, float64'high, -float64'low));
  constant ONE_DATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(ONE_REAL, float64'high, -float64'low));
  constant TWO_DATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(TWO_REAL, float64'high, -float64'low));
  constant THREE_DATA : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(THREE_REAL, float64'high, -float64'low));
  constant FOUR_DATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(FOUR_REAL, float64'high, -float64'low));
  constant FIVE_DATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := to_slv(to_float(FIVE_REAL, float64'high, -float64'low));

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Buffer

  -- One word per vector element.

  type vector_buffer is array(CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Rows and columns of datapath words.

  type matrix_buffer is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Three independent indices select each tensor word.

  type tensor_buffer is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Store samples indexed by four independent coordinates.

  type array4_buffer_t is array(CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0, CONTROL_SIZE - 1 downto 0) of std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- ARITHMETIC - INTEGER
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_integer_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_integer_multiplier is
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

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_scalar_integer_divider is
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

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Quotient and remainder of the division.
      data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- VECTOR
  component model_vector_integer_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_integer_multiplier is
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

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_vector_integer_divider is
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

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Quotient and remainder of the division.
      data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- MATRIX
  component model_matrix_integer_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_integer_multiplier is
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

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_matrix_integer_divider is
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

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Quotient and remainder of the division.
      data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  -- TENSOR
  component model_tensor_integer_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_integer_multiplier is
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

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component model_tensor_integer_divider is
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

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Quotient and remainder of the division.
      data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FLOAT
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_float_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_float_multiplier is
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

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_float_divider is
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

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- VECTOR
  component model_vector_float_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_float_multiplier is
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

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_float_divider is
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

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- MATRIX
  component model_matrix_float_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_float_multiplier is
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

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_float_divider is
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

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- TENSOR
  component model_tensor_float_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_float_multiplier is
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

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_float_divider is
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

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FIXED
  ------------------------------------------------------------------------------

  -- SCALAR
  component model_scalar_fixed_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_fixed_multiplier is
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

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_scalar_fixed_divider is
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

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- VECTOR
  component model_vector_fixed_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes.
      data_a_in_enable : in    std_logic;
      data_b_in_enable : in    std_logic;

      -- Result transfer strobe.
      data_out_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_fixed_multiplier is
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

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_vector_fixed_divider is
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

      -- Active dimensions and input operands.
      size_in   : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- MATRIX
  component model_matrix_fixed_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_fixed_multiplier is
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

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_matrix_fixed_divider is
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

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  -- TENSOR
  component model_tensor_fixed_adder is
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

      -- Select the arithmetic operation on the input pair.
      operation : in    std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_a_in_k_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_b_in_k_enable : in    std_logic;

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_fixed_multiplier is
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

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  component model_tensor_fixed_divider is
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

      -- Result transfer strobes for the active dimensions.
      data_out_i_enable : out   std_logic;
      data_out_j_enable : out   std_logic;
      data_out_k_enable : out   std_logic;

      -- Active dimensions and input operands.
      size_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Arithmetic result and overflow information.
      data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      overflow_out : out   std_logic
    );
  end component;

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- ARITHMETIC - INTEGER
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Add or subtract the integer scalar operands.

  function function_scalar_integer_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Multiply the integer scalar operands.

  function function_scalar_integer_multiplier (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Divide the integer scalar operands.

  function function_scalar_integer_divider (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- VECTOR

  -- Add or subtract the integer vector operands element by element.

  function function_vector_integer_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- Multiply the integer vector operands element by element.

  function function_vector_integer_multiplier (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- Divide the integer vector operands element by element.

  function function_vector_integer_divider (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- MATRIX

  -- Add or subtract the integer matrix operands element by element.

  function function_matrix_integer_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- Multiply the integer matrix operands element by element.

  function function_matrix_integer_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- Divide the integer matrix operands element by element.

  function function_matrix_integer_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- TENSOR

  -- Add or subtract the integer tensor operands element by element.

  function function_tensor_integer_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  -- Multiply the integer tensor operands element by element.

  function function_tensor_integer_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  -- Divide the integer tensor operands element by element.

  function function_tensor_integer_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FLOAT
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Add or subtract the floating-point scalar operands.

  function function_scalar_float_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Multiply the floating-point scalar operands.

  function function_scalar_float_multiplier (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Divide the floating-point scalar operands.

  function function_scalar_float_divider (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- VECTOR

  -- Add or subtract the floating-point vector operands element by element.

  function function_vector_float_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- Multiply the floating-point vector operands element by element.

  function function_vector_float_multiplier (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- Divide the floating-point vector operands element by element.

  function function_vector_float_divider (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- MATRIX

  -- Add or subtract the floating-point matrix operands element by element.

  function function_matrix_float_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- Multiply the floating-point matrix operands element by element.

  function function_matrix_float_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- Divide the floating-point matrix operands element by element.

  function function_matrix_float_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- TENSOR

  -- Add or subtract the floating-point tensor operands element by element.

  function function_tensor_float_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  -- Multiply the floating-point tensor operands element by element.

  function function_tensor_float_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  -- Divide the floating-point tensor operands element by element.

  function function_tensor_float_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FIXED
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Add or subtract the fixed-point scalar operands.

  function function_scalar_fixed_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Multiply the fixed-point scalar operands.

  function function_scalar_fixed_multiplier (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- Divide the fixed-point scalar operands.

  function function_scalar_fixed_divider (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector;

  -- VECTOR

  -- Add or subtract the fixed-point vector operands element by element.

  function function_vector_fixed_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- Multiply the fixed-point vector operands element by element.

  function function_vector_fixed_multiplier (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- Divide the fixed-point vector operands element by element.

  function function_vector_fixed_divider (
    -- Number of active entries in the input.
    size_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    vector_a_input : vector_buffer;
    vector_b_input : vector_buffer
  ) return vector_buffer;

  -- MATRIX

  -- Add or subtract the fixed-point matrix operands element by element.

  function function_matrix_fixed_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- Multiply the fixed-point matrix operands element by element.

  function function_matrix_fixed_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- Divide the fixed-point matrix operands element by element.

  function function_matrix_fixed_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    matrix_a_input : matrix_buffer;
    matrix_b_input : matrix_buffer
  ) return matrix_buffer;

  -- TENSOR

  -- Add or subtract the fixed-point tensor operands element by element.

  function function_tensor_fixed_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  -- Multiply the fixed-point tensor operands element by element.

  function function_tensor_fixed_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  -- Divide the fixed-point tensor operands element by element.

  function function_tensor_fixed_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer;

  ------------------------------------------------------------------------------
  -- MATH - RANDOM
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Generate a pseudorandom scalar from the supplied seeds.

  function scalar_randomness_generation (
    -- Initial state of the uniform random generator.
    seed1_in : integer;
    seed2_in : integer
  ) return std_logic_vector;

  -- VECTOR

  -- Generate a vector of pseudorandom samples from the supplied seeds.

  function vector_randomness_generation (
    -- Number of vector elements to populate.
    data_l_in : integer;

    -- Initial state of the uniform random generator.
    seed1_in : integer;
    seed2_in : integer
  ) return vector_buffer;

  -- MATRIX

  -- Generate a matrix of pseudorandom samples from the supplied seeds.

  function matrix_randomness_generation (
    -- Active extents of the sample buffer.
    data_i_in : integer;
    data_j_in : integer;

    -- Initial state of the uniform random generator.
    seed1_in : integer;
    seed2_in : integer
  ) return matrix_buffer;

  -- TENSOR

  -- Generate a tensor of pseudorandom samples from the supplied seeds.

  function tensor_randomness_generation (
    -- Active extents of the sample buffer.
    data_i_in : integer;
    data_j_in : integer;
    data_k_in : integer;

    -- Initial state of the uniform random generator.
    seed1_in : integer;
    seed2_in : integer
  ) return tensor_buffer;

end package model_arithmetic_vhdl_pkg;

-- Implement the arithmetic functions declared above.

package body model_arithmetic_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Functions
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- ARITHMETIC - INTEGER
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Add or subtract the integer scalar operands.

  function function_scalar_integer_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    if (operation = '1') then
      scalar_output := std_logic_vector(signed(scalar_a_input) - signed(scalar_b_input));
    else
      scalar_output := std_logic_vector(signed(scalar_a_input) + signed(scalar_b_input));
    end if;

    return scalar_output;

  end function function_scalar_integer_adder;

  -- Multiply the integer scalar operands.

  function function_scalar_integer_multiplier (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := std_logic_vector(resize(signed(scalar_a_input), DATA_SIZE / 2) * resize(signed(scalar_b_input), DATA_SIZE / 2));

    return scalar_output;

  end function function_scalar_integer_multiplier;

  -- Divide the integer scalar operands.

  function function_scalar_integer_divider (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := std_logic_vector(signed(scalar_a_input) / signed(scalar_b_input));

    return scalar_output;

  end function function_scalar_integer_divider;

  -- VECTOR

  -- Add or subtract the integer vector operands element by element.

  function function_vector_integer_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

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

      if (operation = '1') then
        vector_output(i) := std_logic_vector(signed(vector_a_input(i)) - signed(vector_b_input(i)));
      else
        vector_output(i) := std_logic_vector(signed(vector_a_input(i)) + signed(vector_b_input(i)));
      end if;

    end loop;

    return vector_output;

  end function function_vector_integer_adder;

  -- Multiply the integer vector operands element by element.

  function function_vector_integer_multiplier (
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

      vector_output(i) := std_logic_vector(resize(signed(vector_a_input(i)), DATA_SIZE / 2) * resize(signed(vector_b_input(i)), DATA_SIZE / 2));

    end loop;

    return vector_output;

  end function function_vector_integer_multiplier;

  -- Divide the integer vector operands element by element.

  function function_vector_integer_divider (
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

      vector_output(i) := std_logic_vector(signed(vector_a_input(i)) / signed(vector_b_input(i)));

    end loop;

    return vector_output;

  end function function_vector_integer_divider;

  -- MATRIX

  -- Add or subtract the integer matrix operands element by element.

  function function_matrix_integer_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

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

        if (operation = '1') then
          matrix_output(i, j) := std_logic_vector(signed(matrix_a_input(i, j)) - signed(matrix_b_input(i, j)));
        else
          matrix_output(i, j) := std_logic_vector(signed(matrix_a_input(i, j)) + signed(matrix_b_input(i, j)));
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_integer_adder;

  -- Multiply the integer matrix operands element by element.

  function function_matrix_integer_multiplier (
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

        matrix_output(i, j) := std_logic_vector(resize(signed(matrix_a_input(i, j)), DATA_SIZE / 2) * resize(signed(matrix_b_input(i, j)), DATA_SIZE / 2));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_integer_multiplier;

  -- Divide the integer matrix operands element by element.

  function function_matrix_integer_divider (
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

        matrix_output(i, j) := std_logic_vector(signed(matrix_a_input(i, j)) / signed(matrix_b_input(i, j)));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_integer_divider;

  -- TENSOR

  -- Add or subtract the integer tensor operands element by element.

  function function_tensor_integer_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (operation = '1') then
            tensor_output(i, j, k) := std_logic_vector(signed(tensor_a_input(i, j, k)) - signed(tensor_b_input(i, j, k)));
          else
            tensor_output(i, j, k) := std_logic_vector(signed(tensor_a_input(i, j, k)) + signed(tensor_b_input(i, j, k)));
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_integer_adder;

  -- Multiply the integer tensor operands element by element.

  function function_tensor_integer_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := std_logic_vector(resize(signed(tensor_a_input(i, j, k)), DATA_SIZE / 2) * resize(signed(tensor_b_input(i, j, k)), DATA_SIZE / 2));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_integer_multiplier;

  -- Divide the integer tensor operands element by element.

  function function_tensor_integer_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := std_logic_vector(signed(tensor_a_input(i, j, k)) / signed(tensor_b_input(i, j, k)));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_integer_divider;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FLOAT
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Add or subtract the floating-point scalar operands.

  function function_scalar_float_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    if (operation = '1') then
      scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) - to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));
    else
      scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) + to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));
    end if;

    return scalar_output;

  end function function_scalar_float_adder;

  -- Multiply the floating-point scalar operands.

  function function_scalar_float_multiplier (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) * to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_float_multiplier;

  -- Divide the floating-point scalar operands.

  function function_scalar_float_divider (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := to_slv(to_float(to_real(to_float(scalar_a_input, float64'high, -float64'low)) / to_real(to_float(scalar_b_input, float64'high, -float64'low)), float64'high, -float64'low));

    return scalar_output;

  end function function_scalar_float_divider;

  -- VECTOR

  -- Add or subtract the floating-point vector operands element by element.

  function function_vector_float_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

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

      if (operation = '1') then
        vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) - to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));
      else
        vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) + to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));
      end if;

    end loop;

    return vector_output;

  end function function_vector_float_adder;

  -- Multiply the floating-point vector operands element by element.

  function function_vector_float_multiplier (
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

      vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) * to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_float_multiplier;

  -- Divide the floating-point vector operands element by element.

  function function_vector_float_divider (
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

      vector_output(i) := to_slv(to_float(to_real(to_float(vector_a_input(i), float64'high, -float64'low)) / to_real(to_float(vector_b_input(i), float64'high, -float64'low)), float64'high, -float64'low));

    end loop;

    return vector_output;

  end function function_vector_float_divider;

  -- MATRIX

  -- Add or subtract the floating-point matrix operands element by element.

  function function_matrix_float_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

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

        if (operation = '1') then
          matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) - to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));
        else
          matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) + to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_float_adder;

  -- Multiply the floating-point matrix operands element by element.

  function function_matrix_float_multiplier (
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

        matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) * to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_float_multiplier;

  -- Divide the floating-point matrix operands element by element.

  function function_matrix_float_divider (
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

        matrix_output(i, j) := to_slv(to_float(to_real(to_float(matrix_a_input(i, j), float64'high, -float64'low)) / to_real(to_float(matrix_b_input(i, j), float64'high, -float64'low)), float64'high, -float64'low));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_float_divider;

  -- TENSOR

  -- Add or subtract the floating-point tensor operands element by element.

  function function_tensor_float_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (operation = '1') then
            tensor_output(i, j, k) := to_slv(to_float(to_real(to_float(tensor_a_input(i, j, k), float64'high, -float64'low)) - to_real(to_float(tensor_b_input(i, j, k), float64'high, -float64'low)), float64'high, -float64'low));
          else
            tensor_output(i, j, k) := to_slv(to_float(to_real(to_float(tensor_a_input(i, j, k), float64'high, -float64'low)) + to_real(to_float(tensor_b_input(i, j, k), float64'high, -float64'low)), float64'high, -float64'low));
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_float_adder;

  -- Multiply the floating-point tensor operands element by element.

  function function_tensor_float_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := to_slv(to_float(to_real(to_float(tensor_a_input(i, j, k), float64'high, -float64'low)) * to_real(to_float(tensor_b_input(i, j, k), float64'high, -float64'low)), float64'high, -float64'low));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_float_multiplier;

  -- Divide the floating-point tensor operands element by element.

  function function_tensor_float_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := to_slv(to_float(to_real(to_float(tensor_a_input(i, j, k), float64'high, -float64'low)) / to_real(to_float(tensor_b_input(i, j, k), float64'high, -float64'low)), float64'high, -float64'low));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_float_divider;

  ------------------------------------------------------------------------------
  -- ARITHMETIC - FIXED
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Add or subtract the fixed-point scalar operands.

  function function_scalar_fixed_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    if (operation = '1') then
      scalar_output := std_logic_vector(to_sfixed(to_real(to_sfixed(scalar_a_input, DATA_SIZE - 1, 0)) - to_real(to_sfixed(scalar_b_input, DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
    else
      scalar_output := std_logic_vector(to_sfixed(to_real(to_sfixed(scalar_a_input, DATA_SIZE - 1, 0)) + to_real(to_sfixed(scalar_b_input, DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
    end if;

    return scalar_output;

  end function function_scalar_fixed_adder;

  -- Multiply the fixed-point scalar operands.

  function function_scalar_fixed_multiplier (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := std_logic_vector(to_sfixed(to_real(to_sfixed(scalar_a_input, DATA_SIZE - 1, 0)) * to_real(to_sfixed(scalar_b_input, DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

    return scalar_output;

  end function function_scalar_fixed_multiplier;

  -- Divide the fixed-point scalar operands.

  function function_scalar_fixed_divider (
    -- Operands in argument order over the active dimensions.
    scalar_a_input : std_logic_vector(DATA_SIZE - 1 downto 0);
    scalar_b_input : std_logic_vector(DATA_SIZE - 1 downto 0)
  ) return std_logic_vector is

    -- Result storage for the active scalar values.
    variable scalar_output : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    -- Data Inputs
    scalar_output := std_logic_vector(to_sfixed(to_real(to_sfixed(scalar_a_input, DATA_SIZE - 1, 0)) / to_real(to_sfixed(scalar_b_input, DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

    return scalar_output;

  end function function_scalar_fixed_divider;

  -- VECTOR

  -- Add or subtract the fixed-point vector operands element by element.

  function function_vector_fixed_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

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

      if (operation = '1') then
        vector_output(i) := std_logic_vector(to_sfixed(to_real(to_sfixed(vector_a_input(i), DATA_SIZE - 1, 0)) - to_real(to_sfixed(vector_b_input(i), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
      else
        vector_output(i) := std_logic_vector(to_sfixed(to_real(to_sfixed(vector_a_input(i), DATA_SIZE - 1, 0)) + to_real(to_sfixed(vector_b_input(i), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
      end if;

    end loop;

    return vector_output;

  end function function_vector_fixed_adder;

  -- Multiply the fixed-point vector operands element by element.

  function function_vector_fixed_multiplier (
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

      vector_output(i) := std_logic_vector(to_sfixed(to_real(to_sfixed(vector_a_input(i), DATA_SIZE - 1, 0)) * to_real(to_sfixed(vector_b_input(i), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

    end loop;

    return vector_output;

  end function function_vector_fixed_multiplier;

  -- Divide the fixed-point vector operands element by element.

  function function_vector_fixed_divider (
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

      vector_output(i) := std_logic_vector(to_sfixed(to_real(to_sfixed(vector_a_input(i), DATA_SIZE - 1, 0)) / to_real(to_sfixed(vector_b_input(i), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

    end loop;

    return vector_output;

  end function function_vector_fixed_divider;

  -- MATRIX

  -- Add or subtract the fixed-point matrix operands element by element.

  function function_matrix_fixed_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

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

        if (operation = '1') then
          matrix_output(i, j) := std_logic_vector(to_sfixed(to_real(to_sfixed(matrix_a_input(i, j), DATA_SIZE - 1, 0)) - to_real(to_sfixed(matrix_b_input(i, j), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
        else
          matrix_output(i, j) := std_logic_vector(to_sfixed(to_real(to_sfixed(matrix_a_input(i, j), DATA_SIZE - 1, 0)) + to_real(to_sfixed(matrix_b_input(i, j), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
        end if;

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_fixed_adder;

  -- Multiply the fixed-point matrix operands element by element.

  function function_matrix_fixed_multiplier (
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

        matrix_output(i, j) := std_logic_vector(to_sfixed(to_real(to_sfixed(matrix_a_input(i, j), DATA_SIZE - 1, 0)) * to_real(to_sfixed(matrix_b_input(i, j), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_fixed_multiplier;

  -- Divide the fixed-point matrix operands element by element.

  function function_matrix_fixed_divider (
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

        matrix_output(i, j) := std_logic_vector(to_sfixed(to_real(to_sfixed(matrix_a_input(i, j), DATA_SIZE - 1, 0)) / to_real(to_sfixed(matrix_b_input(i, j), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

      end loop;

    end loop;

    return matrix_output;

  end function function_matrix_fixed_divider;

  -- TENSOR

  -- Add or subtract the fixed-point tensor operands element by element.

  function function_tensor_fixed_adder (
    -- Select the arithmetic operation on the input pair.
    operation : std_logic;

    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          if (operation = '1') then
            tensor_output(i, j, k) := std_logic_vector(to_sfixed(to_real(to_sfixed(tensor_a_input(i, j, k), DATA_SIZE - 1, 0)) - to_real(to_sfixed(tensor_b_input(i, j, k), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
          else
            tensor_output(i, j, k) := std_logic_vector(to_sfixed(to_real(to_sfixed(tensor_a_input(i, j, k), DATA_SIZE - 1, 0)) + to_real(to_sfixed(tensor_b_input(i, j, k), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));
          end if;

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_fixed_adder;

  -- Multiply the fixed-point tensor operands element by element.

  function function_tensor_fixed_multiplier (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := std_logic_vector(to_sfixed(to_real(to_sfixed(tensor_a_input(i, j, k), DATA_SIZE - 1, 0)) * to_real(to_sfixed(tensor_b_input(i, j, k), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_fixed_multiplier;

  -- Divide the fixed-point tensor operands element by element.

  function function_tensor_fixed_divider (
    -- Active dimension lengths for the operation.
    size_i_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_j_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_k_in : std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operands in argument order over the active dimensions.
    tensor_a_input : tensor_buffer;
    tensor_b_input : tensor_buffer
  ) return tensor_buffer is

    -- Result storage for the active tensor values.
    variable tensor_output : tensor_buffer;

  begin

    -- Data Inputs
    for i in 0 to to_integer(unsigned(size_i_in)) - 1 loop

      for j in 0 to to_integer(unsigned(size_j_in)) - 1 loop

        for k in 0 to to_integer(unsigned(size_k_in)) - 1 loop

          tensor_output(i, j, k) := std_logic_vector(to_sfixed(to_real(to_sfixed(tensor_a_input(i, j, k), DATA_SIZE - 1, 0)) / to_real(to_sfixed(tensor_b_input(i, j, k), DATA_SIZE - 1, 0)), DATA_SIZE - 1, 0));

        end loop;

      end loop;

    end loop;

    return tensor_output;

  end function function_tensor_fixed_divider;

  ------------------------------------------------------------------------------
  -- MATH - RANDOM
  ------------------------------------------------------------------------------

  -- SCALAR

  -- Generate a pseudorandom scalar from the supplied seeds.

  function scalar_randomness_generation (
    -- Initial state of the uniform random generator.
    seed1_in : integer;
    seed2_in : integer
  ) return std_logic_vector is

    -- Local generator state advanced by each draw.
    variable seed1 : integer;
    variable seed2 : integer;

    -- Uniform sample before conversion to a datapath word.
    variable r : real;

    -- Encoded samples retained until the function returns.
    variable random_sample : std_logic_vector(DATA_SIZE - 1 downto 0);

  begin

    seed1 := seed1_in;
    seed2 := seed2_in;

    -- randomness generation
    for m in 0 to DATA_SIZE - 1 loop

      uniform(seed1, seed2, r);

      random_sample(m) := '1' when r > 0.5 else '0';

    end loop;

    return random_sample;

  end function scalar_randomness_generation;

  -- VECTOR

  -- Generate a vector of pseudorandom samples from the supplied seeds.

  function vector_randomness_generation (
    -- Number of vector elements to populate.
    data_l_in : integer;

    -- Initial state of the uniform random generator.
    seed1_in : integer;
    seed2_in : integer
  ) return vector_buffer is

    -- Local generator state advanced by each draw.
    variable seed1 : integer;
    variable seed2 : integer;

    -- Uniform sample before conversion to a datapath word.
    variable r : real;

    -- Encoded samples retained until the function returns.
    variable random_sample : vector_buffer;

  begin

    seed1 := seed1_in;
    seed2 := seed2_in;

    -- randomness generation
    for l in 0 to data_l_in - 1 loop

      for m in 0 to DATA_SIZE - 1 loop

        uniform(seed1, seed2, r);

        random_sample(l)(m) := '1' when r > 0.5 else '0';

      end loop;

    end loop;

    return random_sample;

  end function vector_randomness_generation;

  -- MATRIX

  -- Generate a matrix of pseudorandom samples from the supplied seeds.

  function matrix_randomness_generation (
    -- Active extents of the sample buffer.
    data_i_in : integer;
    data_j_in : integer;

    -- Initial state of the uniform random generator.
    seed1_in : integer;
    seed2_in : integer
  ) return matrix_buffer is

    -- Local generator state advanced by each draw.
    variable seed1 : integer;
    variable seed2 : integer;

    -- Uniform sample before conversion to a datapath word.
    variable r : real;

    -- Encoded samples retained until the function returns.
    variable random_sample : matrix_buffer;

  begin

    seed1 := seed1_in;
    seed2 := seed2_in;

    -- randomness generation
    for i in 0 to data_i_in - 1 loop

      for j in 0 to data_j_in - 1 loop

        for m in 0 to DATA_SIZE - 1 loop

          uniform(seed1, seed2, r);

          random_sample(i, j)(m) := '1' when r > 0.5 else '0';

        end loop;

      end loop;

    end loop;

    return random_sample;

  end function matrix_randomness_generation;

  -- TENSOR

  -- Generate a tensor of pseudorandom samples from the supplied seeds.

  function tensor_randomness_generation (
    -- Active extents of the sample buffer.
    data_i_in : integer;
    data_j_in : integer;
    data_k_in : integer;

    -- Initial state of the uniform random generator.
    seed1_in : integer;
    seed2_in : integer
  ) return tensor_buffer is

    -- Local generator state advanced by each draw.
    variable seed1 : integer;
    variable seed2 : integer;

    -- Uniform sample before conversion to a datapath word.
    variable r : real;

    -- Encoded samples retained until the function returns.
    variable random_sample : tensor_buffer;

  begin

    seed1 := seed1_in;
    seed2 := seed2_in;

    -- randomness generation
    for i in 0 to data_i_in - 1 loop

      for j in 0 to data_j_in - 1 loop

        for k in 0 to data_k_in - 1 loop

          for m in 0 to DATA_SIZE - 1 loop

            uniform(seed1, seed2, r);

            random_sample(i, j, k)(m) := '1' when r > 0.5 else '0';

          end loop;

        end loop;

      end loop;

    end loop;

    return random_sample;

  end function tensor_randomness_generation;

end package body model_arithmetic_vhdl_pkg;
