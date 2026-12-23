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
  use work.accelerator_integer_pkg.all;

-- Connect the integer stimulus to the selected test instances.

entity accelerator_integer_testbench is
  generic (
    -- SYSTEM-SIZE
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;

    X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x in 0 to X-1
    Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y in 0 to Y-1
    N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j in 0 to N-1
    W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k in 0 to W-1
    L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l in 0 to L-1
    R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- i in 0 to R-1

    -- SCALAR-FUNCTIONALITY
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_1    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_2      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_2 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_2    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_3      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_3 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_3    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_4      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_4 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_4    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_5      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_5 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_5    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_6      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_6 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_6    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_CASE_7      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_CASE_7 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_CASE_7    : boolean := false;

    -- VECTOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_VECTOR_INTEGER_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGER_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_INTEGER_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGER_DIVIDER_CASE_1    : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_MATRIX_INTEGER_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGER_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_INTEGER_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGER_DIVIDER_CASE_1    : boolean := false;

    -- TENSOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_TENSOR_INTEGER_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGER_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_INTEGER_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGER_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_INTEGER_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGER_DIVIDER_CASE_1    : boolean := false
  );
end accelerator_integer_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_integer_testbench_architecture of accelerator_integer_testbench is

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- GLOBAL
  -- Time the stimulus and reset sequence with the test clock.
  signal clk : std_logic;
  signal rst : std_logic;

  ------------------------------------------------------------------------------
  -- SCALAR
  ------------------------------------------------------------------------------

  -- SCALAR ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_integer_adder : std_logic;
  signal ready_scalar_integer_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_scalar_integer_adder : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_integer_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_integer_adder : std_logic;

  -- SCALAR MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_integer_multiplier : std_logic;
  signal ready_scalar_integer_multiplier : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_integer_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_integer_divider : std_logic;
  signal ready_scalar_integer_divider : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_integer_divider      : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal remainder_out_scalar_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_integer_adder : std_logic;
  signal ready_vector_integer_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_vector_integer_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_integer_adder : std_logic;
  signal data_b_in_enable_vector_integer_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_integer_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_integer_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_integer_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_vector_integer_adder : std_logic;

  -- VECTOR MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_integer_multiplier : std_logic;
  signal ready_vector_integer_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_integer_multiplier : std_logic;
  signal data_b_in_enable_vector_integer_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_integer_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_integer_multiplier   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_integer_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_vector_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_integer_divider : std_logic;
  signal ready_vector_integer_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_integer_divider : std_logic;
  signal data_b_in_enable_vector_integer_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_integer_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_integer_divider   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_integer_divider      : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal remainder_out_vector_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_integer_adder : std_logic;
  signal ready_matrix_integer_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_matrix_integer_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_integer_adder : std_logic;
  signal data_a_in_j_enable_matrix_integer_adder : std_logic;
  signal data_b_in_i_enable_matrix_integer_adder : std_logic;
  signal data_b_in_j_enable_matrix_integer_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_integer_adder : std_logic;
  signal data_out_j_enable_matrix_integer_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_integer_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_integer_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_integer_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_matrix_integer_adder : std_logic;

  -- MATRIX MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_integer_multiplier : std_logic;
  signal ready_matrix_integer_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_integer_multiplier : std_logic;
  signal data_a_in_j_enable_matrix_integer_multiplier : std_logic;
  signal data_b_in_i_enable_matrix_integer_multiplier : std_logic;
  signal data_b_in_j_enable_matrix_integer_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_integer_multiplier : std_logic;
  signal data_out_j_enable_matrix_integer_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_integer_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_integer_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_integer_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_matrix_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_integer_divider : std_logic;
  signal ready_matrix_integer_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_integer_divider : std_logic;
  signal data_a_in_j_enable_matrix_integer_divider : std_logic;
  signal data_b_in_i_enable_matrix_integer_divider : std_logic;
  signal data_b_in_j_enable_matrix_integer_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_integer_divider : std_logic;
  signal data_out_j_enable_matrix_integer_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_integer_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_integer_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_integer_divider      : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal remainder_out_matrix_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- TENSOR
  ------------------------------------------------------------------------------

  -- TENSOR ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_integer_adder : std_logic;
  signal ready_tensor_integer_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_tensor_integer_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_integer_adder : std_logic;
  signal data_a_in_j_enable_tensor_integer_adder : std_logic;
  signal data_a_in_k_enable_tensor_integer_adder : std_logic;
  signal data_b_in_i_enable_tensor_integer_adder : std_logic;
  signal data_b_in_j_enable_tensor_integer_adder : std_logic;
  signal data_b_in_k_enable_tensor_integer_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_integer_adder : std_logic;
  signal data_out_j_enable_tensor_integer_adder : std_logic;
  signal data_out_k_enable_tensor_integer_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_integer_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_integer_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_integer_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_integer_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_integer_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_tensor_integer_adder : std_logic;

  -- TENSOR MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_integer_multiplier : std_logic;
  signal ready_tensor_integer_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_integer_multiplier : std_logic;
  signal data_a_in_j_enable_tensor_integer_multiplier : std_logic;
  signal data_a_in_k_enable_tensor_integer_multiplier : std_logic;
  signal data_b_in_i_enable_tensor_integer_multiplier : std_logic;
  signal data_b_in_j_enable_tensor_integer_multiplier : std_logic;
  signal data_b_in_k_enable_tensor_integer_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_integer_multiplier : std_logic;
  signal data_out_j_enable_tensor_integer_multiplier : std_logic;
  signal data_out_k_enable_tensor_integer_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_integer_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_integer_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_integer_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_integer_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_tensor_integer_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_integer_divider : std_logic;
  signal ready_tensor_integer_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_integer_divider : std_logic;
  signal data_a_in_j_enable_tensor_integer_divider : std_logic;
  signal data_a_in_k_enable_tensor_integer_divider : std_logic;
  signal data_b_in_i_enable_tensor_integer_divider : std_logic;
  signal data_b_in_j_enable_tensor_integer_divider : std_logic;
  signal data_b_in_k_enable_tensor_integer_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_integer_divider : std_logic;
  signal data_out_j_enable_tensor_integer_divider : std_logic;
  signal data_out_k_enable_tensor_integer_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_integer_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_integer_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_integer_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_integer_divider      : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal remainder_out_tensor_integer_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Drive the integer cases through the shared test signals.
  u_integer_stimulus : accelerator_integer_stimulus
    generic map (
      -- SYSTEM-SIZE
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE,

      X => X,
      Y => Y,
      N => N,
      W => W,
      L => L,
      R => R
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      ------------------------------------------------------------------------------
      -- STIMULUS SCALAR
      ------------------------------------------------------------------------------

      -- SCALAR ADDER
      -- CONTROL
      scalar_integer_adder_start => start_scalar_integer_adder,
      scalar_integer_adder_ready => ready_scalar_integer_adder,

      scalar_integer_adder_operation => operation_scalar_integer_adder,

      -- DATA
      scalar_integer_adder_data_a_in => data_a_in_scalar_integer_adder,
      scalar_integer_adder_data_b_in => data_b_in_scalar_integer_adder,

      scalar_integer_adder_data_out     => data_out_scalar_integer_adder,
      scalar_integer_adder_overflow_out => overflow_out_scalar_integer_adder,

      -- SCALAR MULTIPLIER
      -- CONTROL
      scalar_integer_multiplier_start => start_scalar_integer_multiplier,
      scalar_integer_multiplier_ready => ready_scalar_integer_multiplier,

      -- DATA
      scalar_integer_multiplier_data_a_in => data_a_in_scalar_integer_multiplier,
      scalar_integer_multiplier_data_b_in => data_b_in_scalar_integer_multiplier,

      scalar_integer_multiplier_data_out     => data_out_scalar_integer_multiplier,
      scalar_integer_multiplier_overflow_out => overflow_out_scalar_integer_multiplier,

      -- SCALAR DIVIDER
      -- CONTROL
      scalar_integer_divider_start => start_scalar_integer_divider,
      scalar_integer_divider_ready => ready_scalar_integer_divider,

      -- DATA
      scalar_integer_divider_data_a_in => data_a_in_scalar_integer_divider,
      scalar_integer_divider_data_b_in => data_b_in_scalar_integer_divider,

      scalar_integer_divider_data_out      => data_out_scalar_integer_divider,
      scalar_integer_divider_remainder_out => remainder_out_scalar_integer_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR
      ------------------------------------------------------------------------------

      -- VECTOR ADDER
      -- CONTROL
      vector_integer_adder_start => start_vector_integer_adder,
      vector_integer_adder_ready => ready_vector_integer_adder,

      vector_integer_adder_operation => operation_vector_integer_adder,

      vector_integer_adder_data_a_in_enable => data_a_in_enable_vector_integer_adder,
      vector_integer_adder_data_b_in_enable => data_b_in_enable_vector_integer_adder,

      vector_integer_adder_data_out_enable => data_out_enable_vector_integer_adder,

      -- DATA
      vector_integer_adder_size_in   => size_in_vector_integer_adder,
      vector_integer_adder_data_a_in => data_a_in_vector_integer_adder,
      vector_integer_adder_data_b_in => data_b_in_vector_integer_adder,

      vector_integer_adder_data_out     => data_out_vector_integer_adder,
      vector_integer_adder_overflow_out => overflow_out_vector_integer_adder,

      -- VECTOR MULTIPLIER
      -- CONTROL
      vector_integer_multiplier_start => start_vector_integer_multiplier,
      vector_integer_multiplier_ready => ready_vector_integer_multiplier,

      vector_integer_multiplier_data_a_in_enable => data_a_in_enable_vector_integer_multiplier,
      vector_integer_multiplier_data_b_in_enable => data_b_in_enable_vector_integer_multiplier,

      vector_integer_multiplier_data_out_enable => data_out_enable_vector_integer_multiplier,

      -- DATA
      vector_integer_multiplier_size_in   => size_in_vector_integer_multiplier,
      vector_integer_multiplier_data_a_in => data_a_in_vector_integer_multiplier,
      vector_integer_multiplier_data_b_in => data_b_in_vector_integer_multiplier,

      vector_integer_multiplier_data_out     => data_out_vector_integer_multiplier,
      vector_integer_multiplier_overflow_out => overflow_out_vector_integer_multiplier,

      -- VECTOR DIVIDER
      -- CONTROL
      vector_integer_divider_start => start_vector_integer_divider,
      vector_integer_divider_ready => ready_vector_integer_divider,

      vector_integer_divider_data_a_in_enable => data_a_in_enable_vector_integer_divider,
      vector_integer_divider_data_b_in_enable => data_b_in_enable_vector_integer_divider,

      vector_integer_divider_data_out_enable => data_out_enable_vector_integer_divider,

      -- DATA
      vector_integer_divider_size_in   => size_in_vector_integer_divider,
      vector_integer_divider_data_a_in => data_a_in_vector_integer_divider,
      vector_integer_divider_data_b_in => data_b_in_vector_integer_divider,

      vector_integer_divider_data_out      => data_out_vector_integer_divider,
      vector_integer_divider_remainder_out => remainder_out_vector_integer_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX
      ------------------------------------------------------------------------------

      -- MATRIX ADDER
      -- CONTROL
      matrix_integer_adder_start => start_matrix_integer_adder,
      matrix_integer_adder_ready => ready_matrix_integer_adder,

      matrix_integer_adder_operation => operation_matrix_integer_adder,

      matrix_integer_adder_data_a_in_i_enable => data_a_in_i_enable_matrix_integer_adder,
      matrix_integer_adder_data_a_in_j_enable => data_a_in_j_enable_matrix_integer_adder,
      matrix_integer_adder_data_b_in_i_enable => data_b_in_i_enable_matrix_integer_adder,
      matrix_integer_adder_data_b_in_j_enable => data_b_in_j_enable_matrix_integer_adder,

      matrix_integer_adder_data_out_i_enable => data_out_i_enable_matrix_integer_adder,
      matrix_integer_adder_data_out_j_enable => data_out_j_enable_matrix_integer_adder,

      -- DATA
      matrix_integer_adder_size_i_in => size_i_in_matrix_integer_adder,
      matrix_integer_adder_size_j_in => size_j_in_matrix_integer_adder,
      matrix_integer_adder_data_a_in => data_a_in_matrix_integer_adder,
      matrix_integer_adder_data_b_in => data_b_in_matrix_integer_adder,

      matrix_integer_adder_data_out     => data_out_matrix_integer_adder,
      matrix_integer_adder_overflow_out => overflow_out_matrix_integer_adder,

      -- MATRIX MULTIPLIER
      -- CONTROL
      matrix_integer_multiplier_start => start_matrix_integer_multiplier,
      matrix_integer_multiplier_ready => ready_matrix_integer_multiplier,

      matrix_integer_multiplier_data_a_in_i_enable => data_a_in_i_enable_matrix_integer_multiplier,
      matrix_integer_multiplier_data_a_in_j_enable => data_a_in_j_enable_matrix_integer_multiplier,
      matrix_integer_multiplier_data_b_in_i_enable => data_b_in_i_enable_matrix_integer_multiplier,
      matrix_integer_multiplier_data_b_in_j_enable => data_b_in_j_enable_matrix_integer_multiplier,

      matrix_integer_multiplier_data_out_i_enable => data_out_i_enable_matrix_integer_multiplier,
      matrix_integer_multiplier_data_out_j_enable => data_out_j_enable_matrix_integer_multiplier,

      -- DATA
      matrix_integer_multiplier_size_i_in => size_i_in_matrix_integer_multiplier,
      matrix_integer_multiplier_size_j_in => size_j_in_matrix_integer_multiplier,
      matrix_integer_multiplier_data_a_in => data_a_in_matrix_integer_multiplier,
      matrix_integer_multiplier_data_b_in => data_b_in_matrix_integer_multiplier,

      matrix_integer_multiplier_data_out     => data_out_matrix_integer_multiplier,
      matrix_integer_multiplier_overflow_out => overflow_out_matrix_integer_multiplier,

      -- MATRIX DIVIDER
      -- CONTROL
      matrix_integer_divider_start => start_matrix_integer_divider,
      matrix_integer_divider_ready => ready_matrix_integer_divider,

      matrix_integer_divider_data_a_in_i_enable => data_a_in_i_enable_matrix_integer_divider,
      matrix_integer_divider_data_a_in_j_enable => data_a_in_j_enable_matrix_integer_divider,
      matrix_integer_divider_data_b_in_i_enable => data_b_in_i_enable_matrix_integer_divider,
      matrix_integer_divider_data_b_in_j_enable => data_b_in_j_enable_matrix_integer_divider,

      matrix_integer_divider_data_out_i_enable => data_out_i_enable_matrix_integer_divider,
      matrix_integer_divider_data_out_j_enable => data_out_j_enable_matrix_integer_divider,

      -- DATA
      matrix_integer_divider_size_i_in => size_i_in_matrix_integer_divider,
      matrix_integer_divider_size_j_in => size_j_in_matrix_integer_divider,
      matrix_integer_divider_data_a_in => data_a_in_matrix_integer_divider,
      matrix_integer_divider_data_b_in => data_b_in_matrix_integer_divider,

      matrix_integer_divider_data_out      => data_out_matrix_integer_divider,
      matrix_integer_divider_remainder_out => remainder_out_matrix_integer_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS TENSOR
      ------------------------------------------------------------------------------

      -- TENSOR ADDER
      -- CONTROL
      tensor_integer_adder_start => start_tensor_integer_adder,
      tensor_integer_adder_ready => ready_tensor_integer_adder,

      tensor_integer_adder_operation => operation_tensor_integer_adder,

      tensor_integer_adder_data_a_in_i_enable => data_a_in_i_enable_tensor_integer_adder,
      tensor_integer_adder_data_a_in_j_enable => data_a_in_j_enable_tensor_integer_adder,
      tensor_integer_adder_data_a_in_k_enable => data_a_in_k_enable_tensor_integer_adder,
      tensor_integer_adder_data_b_in_i_enable => data_b_in_i_enable_tensor_integer_adder,
      tensor_integer_adder_data_b_in_j_enable => data_b_in_j_enable_tensor_integer_adder,
      tensor_integer_adder_data_b_in_k_enable => data_b_in_k_enable_tensor_integer_adder,

      tensor_integer_adder_data_out_i_enable => data_out_i_enable_tensor_integer_adder,
      tensor_integer_adder_data_out_j_enable => data_out_j_enable_tensor_integer_adder,
      tensor_integer_adder_data_out_k_enable => data_out_k_enable_tensor_integer_adder,

      -- DATA
      tensor_integer_adder_size_i_in => size_i_in_tensor_integer_adder,
      tensor_integer_adder_size_j_in => size_j_in_tensor_integer_adder,
      tensor_integer_adder_size_k_in => size_k_in_tensor_integer_adder,
      tensor_integer_adder_data_a_in => data_a_in_tensor_integer_adder,
      tensor_integer_adder_data_b_in => data_b_in_tensor_integer_adder,

      tensor_integer_adder_data_out     => data_out_tensor_integer_adder,
      tensor_integer_adder_overflow_out => overflow_out_tensor_integer_adder,

      -- TENSOR MULTIPLIER
      -- CONTROL
      tensor_integer_multiplier_start => start_tensor_integer_multiplier,
      tensor_integer_multiplier_ready => ready_tensor_integer_multiplier,

      tensor_integer_multiplier_data_a_in_i_enable => data_a_in_i_enable_tensor_integer_multiplier,
      tensor_integer_multiplier_data_a_in_j_enable => data_a_in_j_enable_tensor_integer_multiplier,
      tensor_integer_multiplier_data_a_in_k_enable => data_a_in_k_enable_tensor_integer_multiplier,
      tensor_integer_multiplier_data_b_in_i_enable => data_b_in_i_enable_tensor_integer_multiplier,
      tensor_integer_multiplier_data_b_in_j_enable => data_b_in_j_enable_tensor_integer_multiplier,
      tensor_integer_multiplier_data_b_in_k_enable => data_b_in_k_enable_tensor_integer_multiplier,

      tensor_integer_multiplier_data_out_i_enable => data_out_i_enable_tensor_integer_multiplier,
      tensor_integer_multiplier_data_out_j_enable => data_out_j_enable_tensor_integer_multiplier,
      tensor_integer_multiplier_data_out_k_enable => data_out_k_enable_tensor_integer_multiplier,

      -- DATA
      tensor_integer_multiplier_size_i_in => size_i_in_tensor_integer_multiplier,
      tensor_integer_multiplier_size_j_in => size_j_in_tensor_integer_multiplier,
      tensor_integer_multiplier_size_k_in => size_k_in_tensor_integer_multiplier,
      tensor_integer_multiplier_data_a_in => data_a_in_tensor_integer_multiplier,
      tensor_integer_multiplier_data_b_in => data_b_in_tensor_integer_multiplier,

      tensor_integer_multiplier_data_out     => data_out_tensor_integer_multiplier,
      tensor_integer_multiplier_overflow_out => overflow_out_tensor_integer_multiplier,

      -- TENSOR DIVIDER
      -- CONTROL
      tensor_integer_divider_start => start_tensor_integer_divider,
      tensor_integer_divider_ready => ready_tensor_integer_divider,

      tensor_integer_divider_data_a_in_i_enable => data_a_in_i_enable_tensor_integer_divider,
      tensor_integer_divider_data_a_in_j_enable => data_a_in_j_enable_tensor_integer_divider,
      tensor_integer_divider_data_a_in_k_enable => data_a_in_k_enable_tensor_integer_divider,
      tensor_integer_divider_data_b_in_i_enable => data_b_in_i_enable_tensor_integer_divider,
      tensor_integer_divider_data_b_in_j_enable => data_b_in_j_enable_tensor_integer_divider,
      tensor_integer_divider_data_b_in_k_enable => data_b_in_k_enable_tensor_integer_divider,

      tensor_integer_divider_data_out_i_enable => data_out_i_enable_tensor_integer_divider,
      tensor_integer_divider_data_out_j_enable => data_out_j_enable_tensor_integer_divider,
      tensor_integer_divider_data_out_k_enable => data_out_k_enable_tensor_integer_divider,

      -- DATA
      tensor_integer_divider_size_i_in => size_i_in_tensor_integer_divider,
      tensor_integer_divider_size_j_in => size_j_in_tensor_integer_divider,
      tensor_integer_divider_size_k_in => size_k_in_tensor_integer_divider,
      tensor_integer_divider_data_a_in => data_a_in_tensor_integer_divider,
      tensor_integer_divider_data_b_in => data_b_in_tensor_integer_divider,

      tensor_integer_divider_data_out      => data_out_tensor_integer_divider,
      tensor_integer_divider_remainder_out => remainder_out_tensor_integer_divider
    );

  ------------------------------------------------------------------------------
  -- SCALAR
  ------------------------------------------------------------------------------

  -- SCALAR ADDER

  gen_scalar_integer_adder : if (ENABLE_ACCELERATOR_SCALAR_INTEGER_ADDER_TEST) generate

    -- Connect the scalar integer adder path to its stimulus and response signals.
    u_scalar_integer_adder : accelerator_scalar_integer_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_integer_adder,
        ready => ready_scalar_integer_adder,

        operation => operation_scalar_integer_adder,

        -- DATA
        data_a_in => data_a_in_scalar_integer_adder,
        data_b_in => data_b_in_scalar_integer_adder,

        data_out     => data_out_scalar_integer_adder,
        overflow_out => overflow_out_scalar_integer_adder
      );

  end generate gen_scalar_integer_adder;

  -- SCALAR MULTIPLIER

  gen_scalar_integer_multiplier : if (ENABLE_ACCELERATOR_SCALAR_INTEGER_MULTIPLIER_TEST) generate

    -- Connect the scalar integer multiplier path to its stimulus and response signals.
    u_scalar_integer_multiplier : accelerator_scalar_integer_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_integer_multiplier,
        ready => ready_scalar_integer_adder,

        -- DATA
        data_a_in => data_a_in_scalar_integer_multiplier,
        data_b_in => data_b_in_scalar_integer_multiplier,

        data_out     => data_out_scalar_integer_multiplier,
        overflow_out => overflow_out_scalar_integer_multiplier
      );

  end generate gen_scalar_integer_multiplier;

  -- SCALAR DIVIDER

  gen_scalar_integer_divider : if (ENABLE_ACCELERATOR_SCALAR_INTEGER_DIVIDER_TEST) generate

    -- Connect the scalar integer divider path to its stimulus and response signals.
    u_scalar_integer_divider : accelerator_scalar_integer_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_integer_divider,
        ready => ready_scalar_integer_divider,

        -- DATA
        data_a_in => data_a_in_scalar_integer_divider,
        data_b_in => data_b_in_scalar_integer_divider,

        data_out      => data_out_scalar_integer_divider,
        remainder_out => remainder_out_scalar_integer_divider
      );

  end generate gen_scalar_integer_divider;

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR ADDER

  gen_vector_integer_adder : if (ENABLE_ACCELERATOR_VECTOR_INTEGER_ADDER_TEST) generate

    -- Connect the vector integer adder path to its stimulus and response signals.
    u_vector_integer_adder : accelerator_vector_integer_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_integer_adder,
        ready => ready_vector_integer_adder,

        operation => operation_vector_integer_adder,

        data_a_in_enable => data_a_in_enable_vector_integer_adder,
        data_b_in_enable => data_b_in_enable_vector_integer_adder,

        data_out_enable => data_out_enable_vector_integer_adder,

        -- DATA
        SIZE_IN   => size_in_vector_integer_adder,
        data_a_in => data_a_in_vector_integer_adder,
        data_b_in => data_b_in_vector_integer_adder,

        data_out     => data_out_vector_integer_adder,
        overflow_out => overflow_out_vector_integer_adder
      );

  end generate gen_vector_integer_adder;

  -- VECTOR MULTIPLIER

  gen_vector_integer_multiplier : if (ENABLE_ACCELERATOR_VECTOR_INTEGER_MULTIPLIER_TEST) generate

    -- Connect the vector integer multiplier path to its stimulus and response signals.
    u_vector_integer_multiplier : accelerator_vector_integer_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_integer_multiplier,
        ready => ready_vector_integer_multiplier,

        data_a_in_enable => data_a_in_enable_vector_integer_multiplier,
        data_b_in_enable => data_b_in_enable_vector_integer_multiplier,

        data_out_enable => data_out_enable_vector_integer_multiplier,

        -- DATA
        SIZE_IN   => size_in_vector_integer_multiplier,
        data_a_in => data_a_in_vector_integer_multiplier,
        data_b_in => data_b_in_vector_integer_multiplier,

        data_out     => data_out_vector_integer_multiplier,
        overflow_out => overflow_out_vector_integer_multiplier
      );

  end generate gen_vector_integer_multiplier;

  -- VECTOR DIVIDER

  gen_vector_integer_divider : if (ENABLE_ACCELERATOR_VECTOR_INTEGER_DIVIDER_TEST) generate

    -- Connect the vector integer divider path to its stimulus and response signals.
    u_vector_integer_divider : accelerator_vector_integer_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_integer_divider,
        ready => ready_vector_integer_divider,

        data_a_in_enable => data_a_in_enable_vector_integer_divider,
        data_b_in_enable => data_b_in_enable_vector_integer_divider,

        data_out_enable => data_out_enable_vector_integer_divider,

        -- DATA
        SIZE_IN   => size_in_vector_integer_divider,
        data_a_in => data_a_in_vector_integer_divider,
        data_b_in => data_b_in_vector_integer_divider,

        data_out      => data_out_vector_integer_divider,
        remainder_out => remainder_out_vector_integer_divider
      );

  end generate gen_vector_integer_divider;

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX ADDER

  gen_matrix_integer_adder : if (ENABLE_ACCELERATOR_MATRIX_INTEGER_ADDER_TEST) generate

    -- Connect the matrix integer adder path to its stimulus and response signals.
    u_matrix_integer_adder : accelerator_matrix_integer_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_integer_adder,
        ready => ready_matrix_integer_adder,

        operation => operation_matrix_integer_adder,

        data_a_in_i_enable => data_a_in_i_enable_matrix_integer_adder,
        data_a_in_j_enable => data_a_in_j_enable_matrix_integer_adder,
        data_b_in_i_enable => data_b_in_i_enable_matrix_integer_adder,
        data_b_in_j_enable => data_b_in_j_enable_matrix_integer_adder,

        data_out_i_enable => data_out_i_enable_matrix_integer_adder,
        data_out_j_enable => data_out_j_enable_matrix_integer_adder,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_integer_adder,
        SIZE_J_IN => size_j_in_matrix_integer_adder,
        data_a_in => data_a_in_matrix_integer_adder,
        data_b_in => data_b_in_matrix_integer_adder,

        data_out     => data_out_matrix_integer_adder,
        overflow_out => overflow_out_matrix_integer_adder
      );

  end generate gen_matrix_integer_adder;

  -- MATRIX MULTIPLIER

  gen_matrix_integer_multiplier : if (ENABLE_ACCELERATOR_MATRIX_INTEGER_MULTIPLIER_TEST) generate

    -- Connect the matrix integer multiplier path to its stimulus and response signals.
    u_matrix_integer_multiplier : accelerator_matrix_integer_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_integer_multiplier,
        ready => ready_matrix_integer_multiplier,

        data_a_in_i_enable => data_a_in_i_enable_matrix_integer_multiplier,
        data_a_in_j_enable => data_a_in_j_enable_matrix_integer_multiplier,
        data_b_in_i_enable => data_b_in_i_enable_matrix_integer_multiplier,
        data_b_in_j_enable => data_b_in_j_enable_matrix_integer_multiplier,

        data_out_i_enable => data_out_i_enable_matrix_integer_multiplier,
        data_out_j_enable => data_out_j_enable_matrix_integer_multiplier,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_integer_multiplier,
        SIZE_J_IN => size_j_in_matrix_integer_multiplier,
        data_a_in => data_a_in_matrix_integer_multiplier,
        data_b_in => data_b_in_matrix_integer_multiplier,

        data_out     => data_out_matrix_integer_multiplier,
        overflow_out => overflow_out_matrix_integer_multiplier
      );

  end generate gen_matrix_integer_multiplier;

  -- MATRIX DIVIDER

  gen_matrix_integer_divider : if (ENABLE_ACCELERATOR_MATRIX_INTEGER_DIVIDER_TEST) generate

    -- Connect the matrix integer divider path to its stimulus and response signals.
    u_matrix_integer_divider : accelerator_matrix_integer_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_integer_divider,
        ready => ready_matrix_integer_divider,

        data_a_in_i_enable => data_a_in_i_enable_matrix_integer_divider,
        data_a_in_j_enable => data_a_in_j_enable_matrix_integer_divider,
        data_b_in_i_enable => data_b_in_i_enable_matrix_integer_divider,
        data_b_in_j_enable => data_b_in_j_enable_matrix_integer_divider,

        data_out_i_enable => data_out_i_enable_matrix_integer_divider,
        data_out_j_enable => data_out_j_enable_matrix_integer_divider,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_integer_divider,
        SIZE_J_IN => size_j_in_matrix_integer_divider,
        data_a_in => data_a_in_matrix_integer_divider,
        data_b_in => data_b_in_matrix_integer_divider,

        data_out      => data_out_matrix_integer_divider,
        remainder_out => remainder_out_matrix_integer_divider
      );

  end generate gen_matrix_integer_divider;

  ------------------------------------------------------------------------------
  -- TENSOR
  ------------------------------------------------------------------------------

  -- TENSOR ADDER

  gen_tensor_integer_adder : if (ENABLE_ACCELERATOR_TENSOR_INTEGER_ADDER_TEST) generate

    -- Connect the tensor integer adder path to its stimulus and response signals.
    u_tensor_integer_adder : accelerator_tensor_integer_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_integer_adder,
        ready => ready_tensor_integer_adder,

        operation => operation_tensor_integer_adder,

        data_a_in_i_enable => data_a_in_i_enable_tensor_integer_adder,
        data_a_in_j_enable => data_a_in_j_enable_tensor_integer_adder,
        data_a_in_k_enable => data_a_in_k_enable_tensor_integer_adder,
        data_b_in_i_enable => data_b_in_i_enable_tensor_integer_adder,
        data_b_in_j_enable => data_b_in_j_enable_tensor_integer_adder,
        data_b_in_k_enable => data_b_in_k_enable_tensor_integer_adder,

        data_out_i_enable => data_out_i_enable_tensor_integer_adder,
        data_out_j_enable => data_out_j_enable_tensor_integer_adder,
        data_out_k_enable => data_out_k_enable_tensor_integer_adder,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_integer_adder,
        SIZE_J_IN => size_j_in_tensor_integer_adder,
        SIZE_K_IN => size_k_in_tensor_integer_adder,
        data_a_in => data_a_in_tensor_integer_adder,
        data_b_in => data_b_in_tensor_integer_adder,

        data_out     => data_out_tensor_integer_adder,
        overflow_out => overflow_out_tensor_integer_adder
      );

  end generate gen_tensor_integer_adder;

  -- TENSOR MULTIPLIER

  gen_tensor_integer_multiplier : if (ENABLE_ACCELERATOR_TENSOR_INTEGER_MULTIPLIER_TEST) generate

    -- Connect the tensor integer multiplier path to its stimulus and response signals.
    u_tensor_integer_multiplier : accelerator_tensor_integer_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_integer_multiplier,
        ready => ready_tensor_integer_multiplier,

        data_a_in_i_enable => data_a_in_i_enable_tensor_integer_multiplier,
        data_a_in_j_enable => data_a_in_j_enable_tensor_integer_multiplier,
        data_a_in_k_enable => data_a_in_k_enable_tensor_integer_multiplier,
        data_b_in_i_enable => data_b_in_i_enable_tensor_integer_multiplier,
        data_b_in_j_enable => data_b_in_j_enable_tensor_integer_multiplier,
        data_b_in_k_enable => data_b_in_k_enable_tensor_integer_multiplier,

        data_out_i_enable => data_out_i_enable_tensor_integer_multiplier,
        data_out_j_enable => data_out_j_enable_tensor_integer_multiplier,
        data_out_k_enable => data_out_k_enable_tensor_integer_multiplier,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_integer_multiplier,
        SIZE_J_IN => size_j_in_tensor_integer_multiplier,
        SIZE_K_IN => size_k_in_tensor_integer_multiplier,
        data_a_in => data_a_in_tensor_integer_multiplier,
        data_b_in => data_b_in_tensor_integer_multiplier,

        data_out     => data_out_tensor_integer_multiplier,
        overflow_out => overflow_out_tensor_integer_multiplier
      );

  end generate gen_tensor_integer_multiplier;

  -- TENSOR DIVIDER

  gen_tensor_integer_divider : if (ENABLE_ACCELERATOR_TENSOR_INTEGER_DIVIDER_TEST) generate

    -- Connect the tensor integer divider path to its stimulus and response signals.
    u_tensor_integer_divider : accelerator_tensor_integer_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_integer_divider,
        ready => ready_tensor_integer_divider,

        data_a_in_i_enable => data_a_in_i_enable_tensor_integer_divider,
        data_a_in_j_enable => data_a_in_j_enable_tensor_integer_divider,
        data_a_in_k_enable => data_a_in_k_enable_tensor_integer_divider,
        data_b_in_i_enable => data_b_in_i_enable_tensor_integer_divider,
        data_b_in_j_enable => data_b_in_j_enable_tensor_integer_divider,
        data_b_in_k_enable => data_b_in_k_enable_tensor_integer_divider,

        data_out_i_enable => data_out_i_enable_tensor_integer_divider,
        data_out_j_enable => data_out_j_enable_tensor_integer_divider,
        data_out_k_enable => data_out_k_enable_tensor_integer_divider,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_integer_divider,
        SIZE_J_IN => size_j_in_tensor_integer_divider,
        SIZE_K_IN => size_k_in_tensor_integer_divider,
        data_a_in => data_a_in_tensor_integer_divider,
        data_b_in => data_b_in_tensor_integer_divider,

        data_out      => data_out_tensor_integer_divider,
        remainder_out => remainder_out_tensor_integer_divider
      );

  end generate gen_tensor_integer_divider;

end accelerator_integer_testbench_architecture;
