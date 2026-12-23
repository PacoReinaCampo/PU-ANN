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
  use work.accelerator_float_pkg.all;

-- Connect the float stimulus to the selected test instances.

entity accelerator_float_testbench is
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
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_1    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_2      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_2 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_2    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_3      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_3 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_3    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_4      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_4 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_4    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_5      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_5 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_5    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_6      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_6 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_6    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_7      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_7 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_7    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_8      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_8 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_8    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_9      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_9 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_9    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_10      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_10 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_10    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_11      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_11 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_11    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_12      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_12 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_12    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_13      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_13 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_13    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_14      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_14 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_14    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_CASE_15      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_CASE_15 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_CASE_15    : boolean := false;

    -- VECTOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_VECTOR_FLOAT_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FLOAT_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_FLOAT_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FLOAT_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_FLOAT_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FLOAT_DIVIDER_CASE_1    : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_MATRIX_FLOAT_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FLOAT_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_FLOAT_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FLOAT_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_FLOAT_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FLOAT_DIVIDER_CASE_1    : boolean := false;

    -- TENSOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_TENSOR_FLOAT_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FLOAT_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_FLOAT_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FLOAT_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_FLOAT_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FLOAT_DIVIDER_CASE_1    : boolean := false
  );
end accelerator_float_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_float_testbench_architecture of accelerator_float_testbench is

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

  -- SCALAR FLOAT ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_float_adder : std_logic;
  signal ready_scalar_float_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_scalar_float_adder : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_float_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_float_adder : std_logic;

  -- SCALAR FLOAT MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_float_multiplier : std_logic;
  signal ready_scalar_float_multiplier : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_float_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_float_multiplier : std_logic;

  -- SCALAR FLOAT DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_float_divider : std_logic;
  signal ready_scalar_float_divider : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_float_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_float_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_float_divider     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_float_divider : std_logic;

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR FLOAT ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_float_adder : std_logic;
  signal ready_vector_float_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_vector_float_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_float_adder : std_logic;
  signal data_b_in_enable_vector_float_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_float_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_float_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_float_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_vector_float_adder : std_logic;

  -- VECTOR FLOAT MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_float_multiplier : std_logic;
  signal ready_vector_float_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_float_multiplier : std_logic;
  signal data_b_in_enable_vector_float_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_float_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_float_multiplier   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_float_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_vector_float_multiplier : std_logic;

  -- VECTOR FLOAT DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_float_divider : std_logic;
  signal ready_vector_float_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_float_divider : std_logic;
  signal data_b_in_enable_vector_float_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_float_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_float_divider   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_float_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_float_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_float_divider     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_vector_float_divider : std_logic;

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX FLOAT ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_float_adder : std_logic;
  signal ready_matrix_float_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_matrix_float_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_float_adder : std_logic;
  signal data_a_in_j_enable_matrix_float_adder : std_logic;
  signal data_b_in_i_enable_matrix_float_adder : std_logic;
  signal data_b_in_j_enable_matrix_float_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_float_adder : std_logic;
  signal data_out_j_enable_matrix_float_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_float_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_float_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_float_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_matrix_float_adder : std_logic;

  -- MATRIX FLOAT MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_float_multiplier : std_logic;
  signal ready_matrix_float_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_float_multiplier : std_logic;
  signal data_a_in_j_enable_matrix_float_multiplier : std_logic;
  signal data_b_in_i_enable_matrix_float_multiplier : std_logic;
  signal data_b_in_j_enable_matrix_float_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_float_multiplier : std_logic;
  signal data_out_j_enable_matrix_float_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_float_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_float_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_float_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_matrix_float_multiplier : std_logic;

  -- MATRIX FLOAT DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_float_divider : std_logic;
  signal ready_matrix_float_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_float_divider : std_logic;
  signal data_a_in_j_enable_matrix_float_divider : std_logic;
  signal data_b_in_i_enable_matrix_float_divider : std_logic;
  signal data_b_in_j_enable_matrix_float_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_float_divider : std_logic;
  signal data_out_j_enable_matrix_float_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_float_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_float_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_float_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_float_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_float_divider     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_matrix_float_divider : std_logic;

  ------------------------------------------------------------------------------
  -- TENSOR
  ------------------------------------------------------------------------------

  -- TENSOR FLOAT ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_float_adder : std_logic;
  signal ready_tensor_float_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_tensor_float_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_float_adder : std_logic;
  signal data_a_in_j_enable_tensor_float_adder : std_logic;
  signal data_a_in_k_enable_tensor_float_adder : std_logic;
  signal data_b_in_i_enable_tensor_float_adder : std_logic;
  signal data_b_in_j_enable_tensor_float_adder : std_logic;
  signal data_b_in_k_enable_tensor_float_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_float_adder : std_logic;
  signal data_out_j_enable_tensor_float_adder : std_logic;
  signal data_out_k_enable_tensor_float_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_float_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_float_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_float_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_float_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_tensor_float_adder : std_logic;

  -- TENSOR FLOAT MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_float_multiplier : std_logic;
  signal ready_tensor_float_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_float_multiplier : std_logic;
  signal data_a_in_j_enable_tensor_float_multiplier : std_logic;
  signal data_a_in_k_enable_tensor_float_multiplier : std_logic;
  signal data_b_in_i_enable_tensor_float_multiplier : std_logic;
  signal data_b_in_j_enable_tensor_float_multiplier : std_logic;
  signal data_b_in_k_enable_tensor_float_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_float_multiplier : std_logic;
  signal data_out_j_enable_tensor_float_multiplier : std_logic;
  signal data_out_k_enable_tensor_float_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_float_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_float_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_float_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_float_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_float_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_tensor_float_multiplier : std_logic;

  -- TENSOR FLOAT DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_float_divider : std_logic;
  signal ready_tensor_float_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_float_divider : std_logic;
  signal data_a_in_j_enable_tensor_float_divider : std_logic;
  signal data_a_in_k_enable_tensor_float_divider : std_logic;
  signal data_b_in_i_enable_tensor_float_divider : std_logic;
  signal data_b_in_j_enable_tensor_float_divider : std_logic;
  signal data_b_in_k_enable_tensor_float_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_float_divider : std_logic;
  signal data_out_j_enable_tensor_float_divider : std_logic;
  signal data_out_k_enable_tensor_float_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_float_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_float_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_float_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_float_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_float_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_float_divider     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_tensor_float_divider : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Drive the float cases through the shared test signals.
  u_float_stimulus : accelerator_float_stimulus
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
      -- STIMULUS SCALAR FLOAT
      ------------------------------------------------------------------------------

      -- SCALAR FLOAT ADDER
      -- CONTROL
      scalar_float_adder_start => start_scalar_float_adder,
      scalar_float_adder_ready => ready_scalar_float_adder,

      scalar_float_adder_operation => operation_scalar_float_adder,

      -- DATA
      scalar_float_adder_data_a_in    => data_a_in_scalar_float_adder,
      scalar_float_adder_data_b_in    => data_b_in_scalar_float_adder,
      scalar_float_adder_data_out     => data_out_scalar_float_adder,
      scalar_float_adder_overflow_out => overflow_out_scalar_float_adder,

      -- SCALAR FLOAT MULTIPLIER
      -- CONTROL
      scalar_float_multiplier_start => start_scalar_float_multiplier,
      scalar_float_multiplier_ready => ready_scalar_float_multiplier,

      -- DATA
      scalar_float_multiplier_data_a_in    => data_a_in_scalar_float_multiplier,
      scalar_float_multiplier_data_b_in    => data_b_in_scalar_float_multiplier,
      scalar_float_multiplier_data_out     => data_out_scalar_float_multiplier,
      scalar_float_multiplier_overflow_out => overflow_out_scalar_float_multiplier,

      -- SCALAR FLOAT DIVIDER
      -- CONTROL
      scalar_float_divider_start => start_scalar_float_divider,
      scalar_float_divider_ready => ready_scalar_float_divider,

      -- DATA
      scalar_float_divider_data_a_in    => data_a_in_scalar_float_divider,
      scalar_float_divider_data_b_in    => data_b_in_scalar_float_divider,
      scalar_float_divider_data_out     => data_out_scalar_float_divider,
      scalar_float_divider_overflow_out => overflow_out_scalar_float_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR FLOAT
      ------------------------------------------------------------------------------

      -- VECTOR FLOAT ADDER
      -- CONTROL
      vector_float_adder_start => start_vector_float_adder,
      vector_float_adder_ready => ready_vector_float_adder,

      vector_float_adder_operation => operation_vector_float_adder,

      vector_float_adder_data_a_in_enable => data_a_in_enable_vector_float_adder,
      vector_float_adder_data_b_in_enable => data_b_in_enable_vector_float_adder,

      vector_float_adder_data_out_enable => data_out_enable_vector_float_adder,

      -- DATA
      vector_float_adder_size_in      => size_in_vector_float_adder,
      vector_float_adder_data_a_in    => data_a_in_vector_float_adder,
      vector_float_adder_data_b_in    => data_b_in_vector_float_adder,
      vector_float_adder_data_out     => data_out_vector_float_adder,
      vector_float_adder_overflow_out => overflow_out_vector_float_adder,

      -- VECTOR FLOAT MULTIPLIER
      -- CONTROL
      vector_float_multiplier_start => start_vector_float_multiplier,
      vector_float_multiplier_ready => ready_vector_float_multiplier,

      vector_float_multiplier_data_a_in_enable => data_a_in_enable_vector_float_multiplier,
      vector_float_multiplier_data_b_in_enable => data_b_in_enable_vector_float_multiplier,

      vector_float_multiplier_data_out_enable => data_out_enable_vector_float_multiplier,

      -- DATA
      vector_float_multiplier_size_in      => size_in_vector_float_multiplier,
      vector_float_multiplier_data_a_in    => data_a_in_vector_float_multiplier,
      vector_float_multiplier_data_b_in    => data_b_in_vector_float_multiplier,
      vector_float_multiplier_data_out     => data_out_vector_float_multiplier,
      vector_float_multiplier_overflow_out => overflow_out_vector_float_multiplier,

      -- VECTOR FLOAT DIVIDER
      -- CONTROL
      vector_float_divider_start => start_vector_float_divider,
      vector_float_divider_ready => ready_vector_float_divider,

      vector_float_divider_data_a_in_enable => data_a_in_enable_vector_float_divider,
      vector_float_divider_data_b_in_enable => data_b_in_enable_vector_float_divider,

      vector_float_divider_data_out_enable => data_out_enable_vector_float_divider,

      -- DATA
      vector_float_divider_size_in      => size_in_vector_float_divider,
      vector_float_divider_data_a_in    => data_a_in_vector_float_divider,
      vector_float_divider_data_b_in    => data_b_in_vector_float_divider,
      vector_float_divider_data_out     => data_out_vector_float_divider,
      vector_float_divider_overflow_out => overflow_out_vector_float_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX FLOAT
      ------------------------------------------------------------------------------

      -- MATRIX FLOAT ADDER
      -- CONTROL
      matrix_float_adder_start => start_matrix_float_adder,
      matrix_float_adder_ready => ready_matrix_float_adder,

      matrix_float_adder_operation => operation_matrix_float_adder,

      matrix_float_adder_data_a_in_i_enable => data_a_in_i_enable_matrix_float_adder,
      matrix_float_adder_data_a_in_j_enable => data_a_in_j_enable_matrix_float_adder,
      matrix_float_adder_data_b_in_i_enable => data_b_in_i_enable_matrix_float_adder,
      matrix_float_adder_data_b_in_j_enable => data_b_in_j_enable_matrix_float_adder,

      matrix_float_adder_data_out_i_enable => data_out_i_enable_matrix_float_adder,
      matrix_float_adder_data_out_j_enable => data_out_j_enable_matrix_float_adder,

      -- DATA
      matrix_float_adder_size_i_in    => size_i_in_matrix_float_adder,
      matrix_float_adder_size_j_in    => size_j_in_matrix_float_adder,
      matrix_float_adder_data_a_in    => data_a_in_matrix_float_adder,
      matrix_float_adder_data_b_in    => data_b_in_matrix_float_adder,
      matrix_float_adder_data_out     => data_out_matrix_float_adder,
      matrix_float_adder_overflow_out => overflow_out_matrix_float_adder,

      -- MATRIX FLOAT MULTIPLIER
      -- CONTROL
      matrix_float_multiplier_start => start_matrix_float_multiplier,
      matrix_float_multiplier_ready => ready_matrix_float_multiplier,

      matrix_float_multiplier_data_a_in_i_enable => data_a_in_i_enable_matrix_float_multiplier,
      matrix_float_multiplier_data_a_in_j_enable => data_a_in_j_enable_matrix_float_multiplier,
      matrix_float_multiplier_data_b_in_i_enable => data_b_in_i_enable_matrix_float_multiplier,
      matrix_float_multiplier_data_b_in_j_enable => data_b_in_j_enable_matrix_float_multiplier,

      matrix_float_multiplier_data_out_i_enable => data_out_i_enable_matrix_float_multiplier,
      matrix_float_multiplier_data_out_j_enable => data_out_j_enable_matrix_float_multiplier,

      -- DATA
      matrix_float_multiplier_size_i_in    => size_i_in_matrix_float_multiplier,
      matrix_float_multiplier_size_j_in    => size_j_in_matrix_float_multiplier,
      matrix_float_multiplier_data_a_in    => data_a_in_matrix_float_multiplier,
      matrix_float_multiplier_data_b_in    => data_b_in_matrix_float_multiplier,
      matrix_float_multiplier_data_out     => data_out_matrix_float_multiplier,
      matrix_float_multiplier_overflow_out => overflow_out_matrix_float_multiplier,

      -- MATRIX FLOAT DIVIDER
      -- CONTROL
      matrix_float_divider_start => start_matrix_float_divider,
      matrix_float_divider_ready => ready_matrix_float_divider,

      matrix_float_divider_data_a_in_i_enable => data_a_in_i_enable_matrix_float_divider,
      matrix_float_divider_data_a_in_j_enable => data_a_in_j_enable_matrix_float_divider,
      matrix_float_divider_data_b_in_i_enable => data_b_in_i_enable_matrix_float_divider,
      matrix_float_divider_data_b_in_j_enable => data_b_in_j_enable_matrix_float_divider,

      matrix_float_divider_data_out_i_enable => data_out_i_enable_matrix_float_divider,
      matrix_float_divider_data_out_j_enable => data_out_j_enable_matrix_float_divider,

      -- DATA
      matrix_float_divider_size_i_in    => size_i_in_matrix_float_divider,
      matrix_float_divider_size_j_in    => size_j_in_matrix_float_divider,
      matrix_float_divider_data_a_in    => data_a_in_matrix_float_divider,
      matrix_float_divider_data_b_in    => data_b_in_matrix_float_divider,
      matrix_float_divider_data_out     => data_out_matrix_float_divider,
      matrix_float_divider_overflow_out => overflow_out_matrix_float_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS TENSOR
      ------------------------------------------------------------------------------

      -- TENSOR FLOAT ADDER
      -- CONTROL
      tensor_float_adder_start => start_tensor_float_adder,
      tensor_float_adder_ready => ready_tensor_float_adder,

      tensor_float_adder_operation => operation_tensor_float_adder,

      tensor_float_adder_data_a_in_i_enable => data_a_in_i_enable_tensor_float_adder,
      tensor_float_adder_data_a_in_j_enable => data_a_in_j_enable_tensor_float_adder,
      tensor_float_adder_data_a_in_k_enable => data_a_in_k_enable_tensor_float_adder,
      tensor_float_adder_data_b_in_i_enable => data_b_in_i_enable_tensor_float_adder,
      tensor_float_adder_data_b_in_j_enable => data_b_in_j_enable_tensor_float_adder,
      tensor_float_adder_data_b_in_k_enable => data_b_in_k_enable_tensor_float_adder,

      tensor_float_adder_data_out_i_enable => data_out_i_enable_tensor_float_adder,
      tensor_float_adder_data_out_j_enable => data_out_j_enable_tensor_float_adder,
      tensor_float_adder_data_out_k_enable => data_out_k_enable_tensor_float_adder,

      -- DATA
      tensor_float_adder_size_i_in => size_i_in_tensor_float_adder,
      tensor_float_adder_size_j_in => size_j_in_tensor_float_adder,
      tensor_float_adder_size_k_in => size_k_in_tensor_float_adder,
      tensor_float_adder_data_a_in => data_a_in_tensor_float_adder,
      tensor_float_adder_data_b_in => data_b_in_tensor_float_adder,

      tensor_float_adder_data_out     => data_out_tensor_float_adder,
      tensor_float_adder_overflow_out => overflow_out_tensor_float_adder,

      -- TENSOR FLOAT MULTIPLIER
      -- CONTROL
      tensor_float_multiplier_start => start_tensor_float_multiplier,
      tensor_float_multiplier_ready => ready_tensor_float_multiplier,

      tensor_float_multiplier_data_a_in_i_enable => data_a_in_i_enable_tensor_float_multiplier,
      tensor_float_multiplier_data_a_in_j_enable => data_a_in_j_enable_tensor_float_multiplier,
      tensor_float_multiplier_data_a_in_k_enable => data_a_in_k_enable_tensor_float_multiplier,
      tensor_float_multiplier_data_b_in_i_enable => data_b_in_i_enable_tensor_float_multiplier,
      tensor_float_multiplier_data_b_in_j_enable => data_b_in_j_enable_tensor_float_multiplier,
      tensor_float_multiplier_data_b_in_k_enable => data_b_in_k_enable_tensor_float_multiplier,

      tensor_float_multiplier_data_out_i_enable => data_out_i_enable_tensor_float_multiplier,
      tensor_float_multiplier_data_out_j_enable => data_out_j_enable_tensor_float_multiplier,
      tensor_float_multiplier_data_out_k_enable => data_out_k_enable_tensor_float_multiplier,

      -- DATA
      tensor_float_multiplier_size_i_in => size_i_in_tensor_float_multiplier,
      tensor_float_multiplier_size_j_in => size_j_in_tensor_float_multiplier,
      tensor_float_multiplier_size_k_in => size_k_in_tensor_float_multiplier,
      tensor_float_multiplier_data_a_in => data_a_in_tensor_float_multiplier,
      tensor_float_multiplier_data_b_in => data_b_in_tensor_float_multiplier,

      tensor_float_multiplier_data_out     => data_out_tensor_float_multiplier,
      tensor_float_multiplier_overflow_out => overflow_out_tensor_float_multiplier,

      -- TENSOR FLOAT DIVIDER
      -- CONTROL
      tensor_float_divider_start => start_tensor_float_divider,
      tensor_float_divider_ready => ready_tensor_float_divider,

      tensor_float_divider_data_a_in_i_enable => data_a_in_i_enable_tensor_float_divider,
      tensor_float_divider_data_a_in_j_enable => data_a_in_j_enable_tensor_float_divider,
      tensor_float_divider_data_a_in_k_enable => data_a_in_k_enable_tensor_float_divider,
      tensor_float_divider_data_b_in_i_enable => data_b_in_i_enable_tensor_float_divider,
      tensor_float_divider_data_b_in_j_enable => data_b_in_j_enable_tensor_float_divider,
      tensor_float_divider_data_b_in_k_enable => data_b_in_k_enable_tensor_float_divider,

      tensor_float_divider_data_out_i_enable => data_out_i_enable_tensor_float_divider,
      tensor_float_divider_data_out_j_enable => data_out_j_enable_tensor_float_divider,
      tensor_float_divider_data_out_k_enable => data_out_k_enable_tensor_float_divider,

      -- DATA
      tensor_float_divider_size_i_in => size_i_in_tensor_float_divider,
      tensor_float_divider_size_j_in => size_j_in_tensor_float_divider,
      tensor_float_divider_size_k_in => size_k_in_tensor_float_divider,
      tensor_float_divider_data_a_in => data_a_in_tensor_float_divider,
      tensor_float_divider_data_b_in => data_b_in_tensor_float_divider,

      tensor_float_divider_data_out     => data_out_tensor_float_divider,
      tensor_float_divider_overflow_out => overflow_out_tensor_float_divider
    );

  ------------------------------------------------------------------------------
  -- SCALAR
  ------------------------------------------------------------------------------

  -- SCALAR FLOAT ADDER

  gen_scalar_float_adder : if (ENABLE_ACCELERATOR_SCALAR_FLOAT_ADDER_TEST) generate

    -- Connect the scalar float adder path to its stimulus and response signals.
    u_scalar_float_adder : accelerator_scalar_float_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_float_adder,
        ready => ready_scalar_float_adder,

        operation => operation_scalar_float_adder,

        -- DATA
        data_a_in => data_a_in_scalar_float_adder,
        data_b_in => data_b_in_scalar_float_adder,

        data_out => data_out_scalar_float_adder
      );

  end generate gen_scalar_float_adder;

  -- SCALAR FLOAT MULTIPLIER

  gen_scalar_float_multiplier : if (ENABLE_ACCELERATOR_SCALAR_FLOAT_MULTIPLIER_TEST) generate

    -- Connect the scalar float multiplier path to its stimulus and response signals.
    u_scalar_float_multiplier : accelerator_scalar_float_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_float_multiplier,
        ready => ready_scalar_float_multiplier,

        -- DATA
        data_a_in => data_a_in_scalar_float_multiplier,
        data_b_in => data_b_in_scalar_float_multiplier,

        data_out     => data_out_scalar_float_multiplier,
        overflow_out => overflow_out_scalar_float_multiplier
      );

  end generate gen_scalar_float_multiplier;

  -- SCALAR FLOAT DIVIDER

  gen_scalar_float_divider : if (ENABLE_ACCELERATOR_SCALAR_FLOAT_DIVIDER_TEST) generate

    -- Connect the scalar float divider path to its stimulus and response signals.
    u_scalar_float_divider : accelerator_scalar_float_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_float_divider,
        ready => ready_scalar_float_divider,

        -- DATA
        data_a_in => data_a_in_scalar_float_divider,
        data_b_in => data_b_in_scalar_float_divider,

        data_out     => data_out_scalar_float_divider,
        overflow_out => overflow_out_scalar_float_divider
      );

  end generate gen_scalar_float_divider;

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR FLOAT ADDER

  gen_vector_float_adder : if (ENABLE_ACCELERATOR_VECTOR_FLOAT_ADDER_TEST) generate

    -- Connect the vector float adder path to its stimulus and response signals.
    u_vector_float_adder : accelerator_vector_float_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_float_adder,
        ready => ready_vector_float_adder,

        operation => operation_vector_float_adder,

        data_a_in_enable => data_a_in_enable_vector_float_adder,
        data_b_in_enable => data_b_in_enable_vector_float_adder,

        data_out_enable => data_out_enable_vector_float_adder,

        -- DATA
        SIZE_IN   => size_in_vector_float_adder,
        data_a_in => data_a_in_vector_float_adder,
        data_b_in => data_b_in_vector_float_adder,

        data_out     => data_out_vector_float_adder,
        overflow_out => overflow_out_vector_float_adder
      );

  end generate gen_vector_float_adder;

  -- VECTOR FLOAT MULTIPLIER

  gen_vector_float_multiplier : if (ENABLE_ACCELERATOR_VECTOR_FLOAT_MULTIPLIER_TEST) generate

    -- Connect the vector float multiplier path to its stimulus and response signals.
    u_vector_float_multiplier : accelerator_vector_float_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_float_multiplier,
        ready => ready_vector_float_multiplier,

        data_a_in_enable => data_a_in_enable_vector_float_multiplier,
        data_b_in_enable => data_b_in_enable_vector_float_multiplier,

        data_out_enable => data_out_enable_vector_float_multiplier,

        -- DATA
        SIZE_IN   => size_in_vector_float_multiplier,
        data_a_in => data_a_in_vector_float_multiplier,
        data_b_in => data_b_in_vector_float_multiplier,

        data_out     => data_out_vector_float_multiplier,
        overflow_out => overflow_out_vector_float_multiplier
      );

  end generate gen_vector_float_multiplier;

  -- VECTOR FLOAT DIVIDER

  gen_vector_float_divider : if (ENABLE_ACCELERATOR_VECTOR_FLOAT_DIVIDER_TEST) generate

    -- Connect the vector float divider path to its stimulus and response signals.
    u_vector_float_divider : accelerator_vector_float_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_float_divider,
        ready => ready_vector_float_divider,

        data_a_in_enable => data_a_in_enable_vector_float_divider,
        data_b_in_enable => data_b_in_enable_vector_float_divider,

        data_out_enable => data_out_enable_vector_float_divider,

        -- DATA
        SIZE_IN   => size_in_vector_float_divider,
        data_a_in => data_a_in_vector_float_divider,
        data_b_in => data_b_in_vector_float_divider,

        data_out     => data_out_vector_float_divider,
        overflow_out => overflow_out_vector_float_divider
      );

  end generate gen_vector_float_divider;

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX FLOAT ADDER

  gen_matrix_float_adder : if (ENABLE_ACCELERATOR_MATRIX_FLOAT_ADDER_TEST) generate

    -- Connect the matrix float adder path to its stimulus and response signals.
    u_matrix_float_adder : accelerator_matrix_float_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_float_adder,
        ready => ready_matrix_float_adder,

        operation => operation_matrix_float_adder,

        data_a_in_i_enable => data_a_in_i_enable_matrix_float_adder,
        data_a_in_j_enable => data_a_in_j_enable_matrix_float_adder,
        data_b_in_i_enable => data_b_in_i_enable_matrix_float_adder,
        data_b_in_j_enable => data_b_in_j_enable_matrix_float_adder,

        data_out_i_enable => data_out_i_enable_matrix_float_adder,
        data_out_j_enable => data_out_j_enable_matrix_float_adder,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_float_adder,
        SIZE_J_IN => size_j_in_matrix_float_adder,
        data_a_in => data_a_in_matrix_float_adder,
        data_b_in => data_b_in_matrix_float_adder,

        data_out     => data_out_matrix_float_adder,
        overflow_out => overflow_out_matrix_float_adder
      );

  end generate gen_matrix_float_adder;

  -- MATRIX FLOAT MULTIPLIER

  gen_matrix_float_multiplier : if (ENABLE_ACCELERATOR_MATRIX_FLOAT_MULTIPLIER_TEST) generate

    -- Connect the matrix float multiplier path to its stimulus and response signals.
    u_matrix_float_multiplier : accelerator_matrix_float_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_float_multiplier,
        ready => ready_matrix_float_multiplier,

        data_a_in_i_enable => data_a_in_i_enable_matrix_float_multiplier,
        data_a_in_j_enable => data_a_in_j_enable_matrix_float_multiplier,
        data_b_in_i_enable => data_b_in_i_enable_matrix_float_multiplier,
        data_b_in_j_enable => data_b_in_j_enable_matrix_float_multiplier,

        data_out_i_enable => data_out_i_enable_matrix_float_multiplier,
        data_out_j_enable => data_out_j_enable_matrix_float_multiplier,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_float_multiplier,
        SIZE_J_IN => size_j_in_matrix_float_multiplier,
        data_a_in => data_a_in_matrix_float_multiplier,
        data_b_in => data_b_in_matrix_float_multiplier,

        data_out     => data_out_matrix_float_multiplier,
        overflow_out => overflow_out_matrix_float_multiplier
      );

  end generate gen_matrix_float_multiplier;

  -- MATRIX FLOAT DIVIDER

  gen_matrix_float_divider : if (ENABLE_ACCELERATOR_MATRIX_FLOAT_DIVIDER_TEST) generate

    -- Connect the matrix float divider path to its stimulus and response signals.
    u_matrix_float_divider : accelerator_matrix_float_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_float_divider,
        ready => ready_matrix_float_divider,

        data_a_in_i_enable => data_a_in_i_enable_matrix_float_divider,
        data_a_in_j_enable => data_a_in_j_enable_matrix_float_divider,
        data_b_in_i_enable => data_b_in_i_enable_matrix_float_divider,
        data_b_in_j_enable => data_b_in_j_enable_matrix_float_divider,

        data_out_i_enable => data_out_i_enable_matrix_float_divider,
        data_out_j_enable => data_out_j_enable_matrix_float_divider,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_float_divider,
        SIZE_J_IN => size_j_in_matrix_float_divider,
        data_a_in => data_a_in_matrix_float_divider,
        data_b_in => data_b_in_matrix_float_divider,

        data_out     => data_out_matrix_float_divider,
        overflow_out => overflow_out_matrix_float_divider
      );

  end generate gen_matrix_float_divider;

  ------------------------------------------------------------------------------
  -- TENSOR
  ------------------------------------------------------------------------------

  -- TENSOR FLOAT ADDER

  gen_tensor_float_adder : if (ENABLE_ACCELERATOR_TENSOR_FLOAT_ADDER_TEST) generate

    -- Connect the tensor float adder path to its stimulus and response signals.
    u_tensor_float_adder : accelerator_tensor_float_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_float_adder,
        ready => ready_tensor_float_adder,

        operation => operation_tensor_float_adder,

        data_a_in_i_enable => data_a_in_i_enable_tensor_float_adder,
        data_a_in_j_enable => data_a_in_j_enable_tensor_float_adder,
        data_a_in_k_enable => data_a_in_k_enable_tensor_float_adder,
        data_b_in_i_enable => data_b_in_i_enable_tensor_float_adder,
        data_b_in_j_enable => data_b_in_j_enable_tensor_float_adder,
        data_b_in_k_enable => data_b_in_k_enable_tensor_float_adder,

        data_out_i_enable => data_out_i_enable_tensor_float_adder,
        data_out_j_enable => data_out_j_enable_tensor_float_adder,
        data_out_k_enable => data_out_k_enable_tensor_float_adder,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_float_adder,
        SIZE_J_IN => size_j_in_tensor_float_adder,
        SIZE_K_IN => size_k_in_tensor_float_adder,
        data_a_in => data_a_in_tensor_float_adder,
        data_b_in => data_b_in_tensor_float_adder,

        data_out     => data_out_tensor_float_adder,
        overflow_out => overflow_out_tensor_float_adder
      );

  end generate gen_tensor_float_adder;

  -- TENSOR FLOAT MULTIPLIER

  gen_tensor_float_multiplier : if (ENABLE_ACCELERATOR_TENSOR_FLOAT_MULTIPLIER_TEST) generate

    -- Connect the tensor float multiplier path to its stimulus and response signals.
    u_tensor_float_multiplier : accelerator_tensor_float_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_float_multiplier,
        ready => ready_tensor_float_multiplier,

        data_a_in_i_enable => data_a_in_i_enable_tensor_float_multiplier,
        data_a_in_j_enable => data_a_in_j_enable_tensor_float_multiplier,
        data_a_in_k_enable => data_a_in_k_enable_tensor_float_multiplier,
        data_b_in_i_enable => data_b_in_i_enable_tensor_float_multiplier,
        data_b_in_j_enable => data_b_in_j_enable_tensor_float_multiplier,
        data_b_in_k_enable => data_b_in_k_enable_tensor_float_multiplier,

        data_out_i_enable => data_out_i_enable_tensor_float_multiplier,
        data_out_j_enable => data_out_j_enable_tensor_float_multiplier,
        data_out_k_enable => data_out_k_enable_tensor_float_multiplier,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_float_multiplier,
        SIZE_J_IN => size_j_in_tensor_float_multiplier,
        SIZE_K_IN => size_k_in_tensor_float_multiplier,
        data_a_in => data_a_in_tensor_float_multiplier,
        data_b_in => data_b_in_tensor_float_multiplier,

        data_out     => data_out_tensor_float_multiplier,
        overflow_out => overflow_out_tensor_float_multiplier
      );

  end generate gen_tensor_float_multiplier;

  -- TENSOR FLOAT DIVIDER

  gen_tensor_float_divider : if (ENABLE_ACCELERATOR_TENSOR_FLOAT_DIVIDER_TEST) generate

    -- Connect the tensor float divider path to its stimulus and response signals.
    u_tensor_float_divider : accelerator_tensor_float_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_float_divider,
        ready => ready_tensor_float_divider,

        data_a_in_i_enable => data_a_in_i_enable_tensor_float_divider,
        data_a_in_j_enable => data_a_in_j_enable_tensor_float_divider,
        data_a_in_k_enable => data_a_in_k_enable_tensor_float_divider,
        data_b_in_i_enable => data_b_in_i_enable_tensor_float_divider,
        data_b_in_j_enable => data_b_in_j_enable_tensor_float_divider,
        data_b_in_k_enable => data_b_in_k_enable_tensor_float_divider,

        data_out_i_enable => data_out_i_enable_tensor_float_divider,
        data_out_j_enable => data_out_j_enable_tensor_float_divider,
        data_out_k_enable => data_out_k_enable_tensor_float_divider,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_float_divider,
        SIZE_J_IN => size_j_in_tensor_float_divider,
        SIZE_K_IN => size_k_in_tensor_float_divider,
        data_a_in => data_a_in_tensor_float_divider,
        data_b_in => data_b_in_tensor_float_divider,

        data_out     => data_out_tensor_float_divider,
        overflow_out => overflow_out_tensor_float_divider
      );

  end generate gen_tensor_float_divider;

end accelerator_float_testbench_architecture;
