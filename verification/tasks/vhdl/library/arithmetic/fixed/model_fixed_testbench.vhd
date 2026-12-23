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
  use work.model_fixed_pkg.all;

-- Connect the fixed stimulus to the selected test instances.

entity model_fixed_testbench is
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
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_1    : boolean := false;

    -- VECTOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_VECTOR_FIXED_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FIXED_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FIXED_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_FIXED_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FIXED_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FIXED_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_FIXED_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FIXED_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_FIXED_DIVIDER_CASE_1    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_2      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_2 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_2    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_3      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_3 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_3    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_4      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_4 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_4    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_5      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_5 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_5    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_6      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_6 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_6    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_7      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_7 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_7    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_8      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_8 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_8    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_9      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_9 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_9    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_10      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_10 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_10    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_11      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_11 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_11    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_12      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_12 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_12    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_13      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_13 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_13    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_14      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_14 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_14    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_CASE_15      : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_CASE_15 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_CASE_15    : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_MATRIX_FIXED_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FIXED_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FIXED_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_FIXED_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FIXED_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FIXED_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_FIXED_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FIXED_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_FIXED_DIVIDER_CASE_1    : boolean := false;

    -- TENSOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_TENSOR_FIXED_ADDER_TEST      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FIXED_MULTIPLIER_TEST : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FIXED_DIVIDER_TEST    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_FIXED_ADDER_CASE_0      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FIXED_MULTIPLIER_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FIXED_DIVIDER_CASE_0    : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_FIXED_ADDER_CASE_1      : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FIXED_MULTIPLIER_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_FIXED_DIVIDER_CASE_1    : boolean := false
  );
end model_fixed_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture model_fixed_testbench_architecture of model_fixed_testbench is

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

  -- SCALAR FIXED ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_fixed_adder : std_logic;
  signal ready_scalar_fixed_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_scalar_fixed_adder : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_fixed_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_fixed_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_fixed_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_fixed_adder : std_logic;

  -- SCALAR FIXED MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_fixed_multiplier : std_logic;
  signal ready_scalar_fixed_multiplier : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_fixed_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_fixed_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_fixed_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_fixed_multiplier : std_logic;

  -- SCALAR FIXED DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_fixed_divider : std_logic;
  signal ready_scalar_fixed_divider : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_a_in_scalar_fixed_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_fixed_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_scalar_fixed_divider     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_scalar_fixed_divider : std_logic;

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR FIXED ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_fixed_adder : std_logic;
  signal ready_vector_fixed_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_vector_fixed_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_fixed_adder : std_logic;
  signal data_b_in_enable_vector_fixed_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_fixed_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_fixed_adder   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_fixed_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_fixed_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_fixed_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_vector_fixed_adder : std_logic;

  -- VECTOR FIXED MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_fixed_multiplier : std_logic;
  signal ready_vector_fixed_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_fixed_multiplier : std_logic;
  signal data_b_in_enable_vector_fixed_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_fixed_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_fixed_multiplier   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_fixed_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_fixed_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_fixed_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_vector_fixed_multiplier : std_logic;

  -- VECTOR FIXED DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_fixed_divider : std_logic;
  signal ready_vector_fixed_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_fixed_divider : std_logic;
  signal data_b_in_enable_vector_fixed_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_fixed_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_fixed_divider   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_fixed_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_fixed_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_vector_fixed_divider     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_vector_fixed_divider : std_logic;

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX FIXED ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_fixed_adder : std_logic;
  signal ready_matrix_fixed_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_matrix_fixed_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_fixed_adder : std_logic;
  signal data_a_in_j_enable_matrix_fixed_adder : std_logic;
  signal data_b_in_i_enable_matrix_fixed_adder : std_logic;
  signal data_b_in_j_enable_matrix_fixed_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_fixed_adder : std_logic;
  signal data_out_j_enable_matrix_fixed_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_fixed_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_fixed_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_fixed_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_fixed_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_fixed_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_matrix_fixed_adder : std_logic;

  -- MATRIX FIXED MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_fixed_multiplier : std_logic;
  signal ready_matrix_fixed_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_fixed_multiplier : std_logic;
  signal data_a_in_j_enable_matrix_fixed_multiplier : std_logic;
  signal data_b_in_i_enable_matrix_fixed_multiplier : std_logic;
  signal data_b_in_j_enable_matrix_fixed_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_fixed_multiplier : std_logic;
  signal data_out_j_enable_matrix_fixed_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_fixed_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_fixed_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_fixed_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_fixed_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_fixed_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_matrix_fixed_multiplier : std_logic;

  -- MATRIX FIXED DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_fixed_divider : std_logic;
  signal ready_matrix_fixed_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_fixed_divider : std_logic;
  signal data_a_in_j_enable_matrix_fixed_divider : std_logic;
  signal data_b_in_i_enable_matrix_fixed_divider : std_logic;
  signal data_b_in_j_enable_matrix_fixed_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_fixed_divider : std_logic;
  signal data_out_j_enable_matrix_fixed_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_fixed_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_fixed_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_fixed_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_fixed_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_matrix_fixed_divider     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_matrix_fixed_divider : std_logic;

  ------------------------------------------------------------------------------
  -- TENSOR
  ------------------------------------------------------------------------------

  -- TENSOR FIXED ADDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_fixed_adder : std_logic;
  signal ready_tensor_fixed_adder : std_logic;

  -- Select the arithmetic operation for this operand pair.
  signal operation_tensor_fixed_adder : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_fixed_adder : std_logic;
  signal data_a_in_j_enable_tensor_fixed_adder : std_logic;
  signal data_a_in_k_enable_tensor_fixed_adder : std_logic;
  signal data_b_in_i_enable_tensor_fixed_adder : std_logic;
  signal data_b_in_j_enable_tensor_fixed_adder : std_logic;
  signal data_b_in_k_enable_tensor_fixed_adder : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_fixed_adder : std_logic;
  signal data_out_j_enable_tensor_fixed_adder : std_logic;
  signal data_out_k_enable_tensor_fixed_adder : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_fixed_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_fixed_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_fixed_adder : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_fixed_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_fixed_adder : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_fixed_adder     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_tensor_fixed_adder : std_logic;

  -- TENSOR FIXED MULTIPLIER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_fixed_multiplier : std_logic;
  signal ready_tensor_fixed_multiplier : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_fixed_multiplier : std_logic;
  signal data_a_in_j_enable_tensor_fixed_multiplier : std_logic;
  signal data_a_in_k_enable_tensor_fixed_multiplier : std_logic;
  signal data_b_in_i_enable_tensor_fixed_multiplier : std_logic;
  signal data_b_in_j_enable_tensor_fixed_multiplier : std_logic;
  signal data_b_in_k_enable_tensor_fixed_multiplier : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_fixed_multiplier : std_logic;
  signal data_out_j_enable_tensor_fixed_multiplier : std_logic;
  signal data_out_k_enable_tensor_fixed_multiplier : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_fixed_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_fixed_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_fixed_multiplier : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_fixed_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_fixed_multiplier : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_fixed_multiplier     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_tensor_fixed_multiplier : std_logic;

  -- TENSOR FIXED DIVIDER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_fixed_divider : std_logic;
  signal ready_tensor_fixed_divider : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_fixed_divider : std_logic;
  signal data_a_in_j_enable_tensor_fixed_divider : std_logic;
  signal data_a_in_k_enable_tensor_fixed_divider : std_logic;
  signal data_b_in_i_enable_tensor_fixed_divider : std_logic;
  signal data_b_in_j_enable_tensor_fixed_divider : std_logic;
  signal data_b_in_k_enable_tensor_fixed_divider : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_fixed_divider : std_logic;
  signal data_out_j_enable_tensor_fixed_divider : std_logic;
  signal data_out_k_enable_tensor_fixed_divider : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_fixed_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_fixed_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_fixed_divider : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_fixed_divider : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_fixed_divider : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_tensor_fixed_divider     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal overflow_out_tensor_fixed_divider : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Drive the fixed cases through the shared test signals.
  u_fixed_stimulus : model_fixed_stimulus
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
      -- STIMULUS SCALAR FIXED
      ------------------------------------------------------------------------------

      -- SCALAR FIXED ADDER
      -- CONTROL
      scalar_fixed_adder_start => start_scalar_fixed_adder,
      scalar_fixed_adder_ready => ready_scalar_fixed_adder,

      scalar_fixed_adder_operation => operation_scalar_fixed_adder,

      -- DATA
      scalar_fixed_adder_data_a_in    => data_a_in_scalar_fixed_adder,
      scalar_fixed_adder_data_b_in    => data_b_in_scalar_fixed_adder,
      scalar_fixed_adder_data_out     => data_out_scalar_fixed_adder,
      scalar_fixed_adder_overflow_out => overflow_out_scalar_fixed_adder,

      -- SCALAR FIXED MULTIPLIER
      -- CONTROL
      scalar_fixed_multiplier_start => start_scalar_fixed_multiplier,
      scalar_fixed_multiplier_ready => ready_scalar_fixed_multiplier,

      -- DATA
      scalar_fixed_multiplier_data_a_in    => data_a_in_scalar_fixed_multiplier,
      scalar_fixed_multiplier_data_b_in    => data_b_in_scalar_fixed_multiplier,
      scalar_fixed_multiplier_data_out     => data_out_scalar_fixed_multiplier,
      scalar_fixed_multiplier_overflow_out => overflow_out_scalar_fixed_multiplier,

      -- SCALAR FIXED DIVIDER
      -- CONTROL
      scalar_fixed_divider_start => start_scalar_fixed_divider,
      scalar_fixed_divider_ready => ready_scalar_fixed_divider,

      -- DATA
      scalar_fixed_divider_data_a_in    => data_a_in_scalar_fixed_divider,
      scalar_fixed_divider_data_b_in    => data_b_in_scalar_fixed_divider,
      scalar_fixed_divider_data_out     => data_out_scalar_fixed_divider,
      scalar_fixed_divider_overflow_out => overflow_out_scalar_fixed_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR FIXED
      ------------------------------------------------------------------------------

      -- VECTOR FIXED ADDER
      -- CONTROL
      vector_fixed_adder_start => start_vector_fixed_adder,
      vector_fixed_adder_ready => ready_vector_fixed_adder,

      vector_fixed_adder_operation => operation_vector_fixed_adder,

      vector_fixed_adder_data_a_in_enable => data_a_in_enable_vector_fixed_adder,
      vector_fixed_adder_data_b_in_enable => data_b_in_enable_vector_fixed_adder,

      vector_fixed_adder_data_out_enable => data_out_enable_vector_fixed_adder,

      -- DATA
      vector_fixed_adder_size_in      => size_in_vector_fixed_adder,
      vector_fixed_adder_data_a_in    => data_a_in_vector_fixed_adder,
      vector_fixed_adder_data_b_in    => data_b_in_vector_fixed_adder,
      vector_fixed_adder_data_out     => data_out_vector_fixed_adder,
      vector_fixed_adder_overflow_out => overflow_out_vector_fixed_adder,

      -- VECTOR FIXED MULTIPLIER
      -- CONTROL
      vector_fixed_multiplier_start => start_vector_fixed_multiplier,
      vector_fixed_multiplier_ready => ready_vector_fixed_multiplier,

      vector_fixed_multiplier_data_a_in_enable => data_a_in_enable_vector_fixed_multiplier,
      vector_fixed_multiplier_data_b_in_enable => data_b_in_enable_vector_fixed_multiplier,

      vector_fixed_multiplier_data_out_enable => data_out_enable_vector_fixed_multiplier,

      -- DATA
      vector_fixed_multiplier_size_in      => size_in_vector_fixed_multiplier,
      vector_fixed_multiplier_data_a_in    => data_a_in_vector_fixed_multiplier,
      vector_fixed_multiplier_data_b_in    => data_b_in_vector_fixed_multiplier,
      vector_fixed_multiplier_data_out     => data_out_vector_fixed_multiplier,
      vector_fixed_multiplier_overflow_out => overflow_out_vector_fixed_multiplier,

      -- VECTOR FIXED DIVIDER
      -- CONTROL
      vector_fixed_divider_start => start_vector_fixed_divider,
      vector_fixed_divider_ready => ready_vector_fixed_divider,

      vector_fixed_divider_data_a_in_enable => data_a_in_enable_vector_fixed_divider,
      vector_fixed_divider_data_b_in_enable => data_b_in_enable_vector_fixed_divider,

      vector_fixed_divider_data_out_enable => data_out_enable_vector_fixed_divider,

      -- DATA
      vector_fixed_divider_size_in      => size_in_vector_fixed_divider,
      vector_fixed_divider_data_a_in    => data_a_in_vector_fixed_divider,
      vector_fixed_divider_data_b_in    => data_b_in_vector_fixed_divider,
      vector_fixed_divider_data_out     => data_out_vector_fixed_divider,
      vector_fixed_divider_overflow_out => overflow_out_vector_fixed_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX FIXED
      ------------------------------------------------------------------------------

      -- MATRIX FIXED ADDER
      -- CONTROL
      matrix_fixed_adder_start => start_matrix_fixed_adder,
      matrix_fixed_adder_ready => ready_matrix_fixed_adder,

      matrix_fixed_adder_operation => operation_matrix_fixed_adder,

      matrix_fixed_adder_data_a_in_i_enable => data_a_in_i_enable_matrix_fixed_adder,
      matrix_fixed_adder_data_a_in_j_enable => data_a_in_j_enable_matrix_fixed_adder,
      matrix_fixed_adder_data_b_in_i_enable => data_b_in_i_enable_matrix_fixed_adder,
      matrix_fixed_adder_data_b_in_j_enable => data_b_in_j_enable_matrix_fixed_adder,

      matrix_fixed_adder_data_out_i_enable => data_out_i_enable_matrix_fixed_adder,
      matrix_fixed_adder_data_out_j_enable => data_out_j_enable_matrix_fixed_adder,

      -- DATA
      matrix_fixed_adder_size_i_in    => size_i_in_matrix_fixed_adder,
      matrix_fixed_adder_size_j_in    => size_j_in_matrix_fixed_adder,
      matrix_fixed_adder_data_a_in    => data_a_in_matrix_fixed_adder,
      matrix_fixed_adder_data_b_in    => data_b_in_matrix_fixed_adder,
      matrix_fixed_adder_data_out     => data_out_matrix_fixed_adder,
      matrix_fixed_adder_overflow_out => overflow_out_matrix_fixed_adder,

      -- MATRIX FIXED MULTIPLIER
      -- CONTROL
      matrix_fixed_multiplier_start => start_matrix_fixed_multiplier,
      matrix_fixed_multiplier_ready => ready_matrix_fixed_multiplier,

      matrix_fixed_multiplier_data_a_in_i_enable => data_a_in_i_enable_matrix_fixed_multiplier,
      matrix_fixed_multiplier_data_a_in_j_enable => data_a_in_j_enable_matrix_fixed_multiplier,
      matrix_fixed_multiplier_data_b_in_i_enable => data_b_in_i_enable_matrix_fixed_multiplier,
      matrix_fixed_multiplier_data_b_in_j_enable => data_b_in_j_enable_matrix_fixed_multiplier,

      matrix_fixed_multiplier_data_out_i_enable => data_out_i_enable_matrix_fixed_multiplier,
      matrix_fixed_multiplier_data_out_j_enable => data_out_j_enable_matrix_fixed_multiplier,

      -- DATA
      matrix_fixed_multiplier_size_i_in    => size_i_in_matrix_fixed_multiplier,
      matrix_fixed_multiplier_size_j_in    => size_j_in_matrix_fixed_multiplier,
      matrix_fixed_multiplier_data_a_in    => data_a_in_matrix_fixed_multiplier,
      matrix_fixed_multiplier_data_b_in    => data_b_in_matrix_fixed_multiplier,
      matrix_fixed_multiplier_data_out     => data_out_matrix_fixed_multiplier,
      matrix_fixed_multiplier_overflow_out => overflow_out_matrix_fixed_multiplier,

      -- MATRIX FIXED DIVIDER
      -- CONTROL
      matrix_fixed_divider_start => start_matrix_fixed_divider,
      matrix_fixed_divider_ready => ready_matrix_fixed_divider,

      matrix_fixed_divider_data_a_in_i_enable => data_a_in_i_enable_matrix_fixed_divider,
      matrix_fixed_divider_data_a_in_j_enable => data_a_in_j_enable_matrix_fixed_divider,
      matrix_fixed_divider_data_b_in_i_enable => data_b_in_i_enable_matrix_fixed_divider,
      matrix_fixed_divider_data_b_in_j_enable => data_b_in_j_enable_matrix_fixed_divider,

      matrix_fixed_divider_data_out_i_enable => data_out_i_enable_matrix_fixed_divider,
      matrix_fixed_divider_data_out_j_enable => data_out_j_enable_matrix_fixed_divider,

      -- DATA
      matrix_fixed_divider_size_i_in    => size_i_in_matrix_fixed_divider,
      matrix_fixed_divider_size_j_in    => size_j_in_matrix_fixed_divider,
      matrix_fixed_divider_data_a_in    => data_a_in_matrix_fixed_divider,
      matrix_fixed_divider_data_b_in    => data_b_in_matrix_fixed_divider,
      matrix_fixed_divider_data_out     => data_out_matrix_fixed_divider,
      matrix_fixed_divider_overflow_out => overflow_out_matrix_fixed_divider,

      ------------------------------------------------------------------------------
      -- STIMULUS TENSOR
      ------------------------------------------------------------------------------

      -- TENSOR FIXED ADDER
      -- CONTROL
      tensor_fixed_adder_start => start_tensor_fixed_adder,
      tensor_fixed_adder_ready => ready_tensor_fixed_adder,

      tensor_fixed_adder_operation => operation_tensor_fixed_adder,

      tensor_fixed_adder_data_a_in_i_enable => data_a_in_i_enable_tensor_fixed_adder,
      tensor_fixed_adder_data_a_in_j_enable => data_a_in_j_enable_tensor_fixed_adder,
      tensor_fixed_adder_data_a_in_k_enable => data_a_in_k_enable_tensor_fixed_adder,
      tensor_fixed_adder_data_b_in_i_enable => data_b_in_i_enable_tensor_fixed_adder,
      tensor_fixed_adder_data_b_in_j_enable => data_b_in_j_enable_tensor_fixed_adder,
      tensor_fixed_adder_data_b_in_k_enable => data_b_in_k_enable_tensor_fixed_adder,

      tensor_fixed_adder_data_out_i_enable => data_out_i_enable_tensor_fixed_adder,
      tensor_fixed_adder_data_out_j_enable => data_out_j_enable_tensor_fixed_adder,
      tensor_fixed_adder_data_out_k_enable => data_out_k_enable_tensor_fixed_adder,

      -- DATA
      tensor_fixed_adder_size_i_in => size_i_in_tensor_fixed_adder,
      tensor_fixed_adder_size_j_in => size_j_in_tensor_fixed_adder,
      tensor_fixed_adder_size_k_in => size_k_in_tensor_fixed_adder,
      tensor_fixed_adder_data_a_in => data_a_in_tensor_fixed_adder,
      tensor_fixed_adder_data_b_in => data_b_in_tensor_fixed_adder,

      tensor_fixed_adder_data_out     => data_out_tensor_fixed_adder,
      tensor_fixed_adder_overflow_out => overflow_out_tensor_fixed_adder,

      -- TENSOR FIXED MULTIPLIER
      -- CONTROL
      tensor_fixed_multiplier_start => start_tensor_fixed_multiplier,
      tensor_fixed_multiplier_ready => ready_tensor_fixed_multiplier,

      tensor_fixed_multiplier_data_a_in_i_enable => data_a_in_i_enable_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_a_in_j_enable => data_a_in_j_enable_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_a_in_k_enable => data_a_in_k_enable_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_b_in_i_enable => data_b_in_i_enable_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_b_in_j_enable => data_b_in_j_enable_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_b_in_k_enable => data_b_in_k_enable_tensor_fixed_multiplier,

      tensor_fixed_multiplier_data_out_i_enable => data_out_i_enable_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_out_j_enable => data_out_j_enable_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_out_k_enable => data_out_k_enable_tensor_fixed_multiplier,

      -- DATA
      tensor_fixed_multiplier_size_i_in => size_i_in_tensor_fixed_multiplier,
      tensor_fixed_multiplier_size_j_in => size_j_in_tensor_fixed_multiplier,
      tensor_fixed_multiplier_size_k_in => size_k_in_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_a_in => data_a_in_tensor_fixed_multiplier,
      tensor_fixed_multiplier_data_b_in => data_b_in_tensor_fixed_multiplier,

      tensor_fixed_multiplier_data_out     => data_out_tensor_fixed_multiplier,
      tensor_fixed_multiplier_overflow_out => overflow_out_tensor_fixed_multiplier,

      -- TENSOR FIXED DIVIDER
      -- CONTROL
      tensor_fixed_divider_start => start_tensor_fixed_divider,
      tensor_fixed_divider_ready => ready_tensor_fixed_divider,

      tensor_fixed_divider_data_a_in_i_enable => data_a_in_i_enable_tensor_fixed_divider,
      tensor_fixed_divider_data_a_in_j_enable => data_a_in_j_enable_tensor_fixed_divider,
      tensor_fixed_divider_data_a_in_k_enable => data_a_in_k_enable_tensor_fixed_divider,
      tensor_fixed_divider_data_b_in_i_enable => data_b_in_i_enable_tensor_fixed_divider,
      tensor_fixed_divider_data_b_in_j_enable => data_b_in_j_enable_tensor_fixed_divider,
      tensor_fixed_divider_data_b_in_k_enable => data_b_in_k_enable_tensor_fixed_divider,

      tensor_fixed_divider_data_out_i_enable => data_out_i_enable_tensor_fixed_divider,
      tensor_fixed_divider_data_out_j_enable => data_out_j_enable_tensor_fixed_divider,
      tensor_fixed_divider_data_out_k_enable => data_out_k_enable_tensor_fixed_divider,

      -- DATA
      tensor_fixed_divider_size_i_in => size_i_in_tensor_fixed_divider,
      tensor_fixed_divider_size_j_in => size_j_in_tensor_fixed_divider,
      tensor_fixed_divider_size_k_in => size_k_in_tensor_fixed_divider,
      tensor_fixed_divider_data_a_in => data_a_in_tensor_fixed_divider,
      tensor_fixed_divider_data_b_in => data_b_in_tensor_fixed_divider,

      tensor_fixed_divider_data_out     => data_out_tensor_fixed_divider,
      tensor_fixed_divider_overflow_out => overflow_out_tensor_fixed_divider
    );

  ------------------------------------------------------------------------------
  -- SCALAR
  ------------------------------------------------------------------------------

  -- SCALAR FIXED ADDER

  gen_scalar_fixed_adder : if (ENABLE_ACCELERATOR_SCALAR_FIXED_ADDER_TEST) generate

    -- Connect the scalar fixed adder path to its stimulus and response signals.
    u_scalar_fixed_adder : model_scalar_fixed_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_fixed_adder,
        ready => ready_scalar_fixed_adder,

        operation => operation_scalar_fixed_adder,

        -- DATA
        data_a_in => data_a_in_scalar_fixed_adder,
        data_b_in => data_b_in_scalar_fixed_adder,

        data_out => data_out_scalar_fixed_adder
      );

  end generate gen_scalar_fixed_adder;

  -- SCALAR FIXED MULTIPLIER

  gen_scalar_fixed_multiplier : if (ENABLE_ACCELERATOR_SCALAR_FIXED_MULTIPLIER_TEST) generate

    -- Connect the scalar fixed multiplier path to its stimulus and response signals.
    u_scalar_fixed_multiplier : model_scalar_fixed_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_fixed_multiplier,
        ready => ready_scalar_fixed_multiplier,

        -- DATA
        data_a_in => data_a_in_scalar_fixed_multiplier,
        data_b_in => data_b_in_scalar_fixed_multiplier,

        data_out     => data_out_scalar_fixed_multiplier,
        overflow_out => overflow_out_scalar_fixed_multiplier
      );

  end generate gen_scalar_fixed_multiplier;

  -- SCALAR FIXED DIVIDER

  gen_scalar_fixed_divider : if (ENABLE_ACCELERATOR_SCALAR_FIXED_DIVIDER_TEST) generate

    -- Connect the scalar fixed divider path to its stimulus and response signals.
    u_scalar_fixed_divider : model_scalar_fixed_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_fixed_divider,
        ready => ready_scalar_fixed_divider,

        -- DATA
        data_a_in => data_a_in_scalar_fixed_divider,
        data_b_in => data_b_in_scalar_fixed_divider,

        data_out     => data_out_scalar_fixed_divider,
        overflow_out => overflow_out_scalar_fixed_divider
      );

  end generate gen_scalar_fixed_divider;

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR FIXED ADDER

  gen_vector_fixed_adder : if (ENABLE_ACCELERATOR_VECTOR_FIXED_ADDER_TEST) generate

    -- Connect the vector fixed adder path to its stimulus and response signals.
    u_vector_fixed_adder : model_vector_fixed_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_fixed_adder,
        ready => ready_vector_fixed_adder,

        operation => operation_vector_fixed_adder,

        data_a_in_enable => data_a_in_enable_vector_fixed_adder,
        data_b_in_enable => data_b_in_enable_vector_fixed_adder,

        data_out_enable => data_out_enable_vector_fixed_adder,

        -- DATA
        SIZE_IN   => size_in_vector_fixed_adder,
        data_a_in => data_a_in_vector_fixed_adder,
        data_b_in => data_b_in_vector_fixed_adder,

        data_out     => data_out_vector_fixed_adder,
        overflow_out => overflow_out_vector_fixed_adder
      );

  end generate gen_vector_fixed_adder;

  -- VECTOR FIXED MULTIPLIER

  gen_vector_fixed_multiplier : if (ENABLE_ACCELERATOR_VECTOR_FIXED_MULTIPLIER_TEST) generate

    -- Connect the vector fixed multiplier path to its stimulus and response signals.
    u_vector_fixed_multiplier : model_vector_fixed_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_fixed_multiplier,
        ready => ready_vector_fixed_multiplier,

        data_a_in_enable => data_a_in_enable_vector_fixed_multiplier,
        data_b_in_enable => data_b_in_enable_vector_fixed_multiplier,

        data_out_enable => data_out_enable_vector_fixed_multiplier,

        -- DATA
        SIZE_IN   => size_in_vector_fixed_multiplier,
        data_a_in => data_a_in_vector_fixed_multiplier,
        data_b_in => data_b_in_vector_fixed_multiplier,

        data_out     => data_out_vector_fixed_multiplier,
        overflow_out => overflow_out_vector_fixed_multiplier
      );

  end generate gen_vector_fixed_multiplier;

  -- VECTOR FIXED DIVIDER

  gen_vector_fixed_divider : if (ENABLE_ACCELERATOR_VECTOR_FIXED_DIVIDER_TEST) generate

    -- Connect the vector fixed divider path to its stimulus and response signals.
    u_vector_fixed_divider : model_vector_fixed_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_fixed_divider,
        ready => ready_vector_fixed_divider,

        data_a_in_enable => data_a_in_enable_vector_fixed_divider,
        data_b_in_enable => data_b_in_enable_vector_fixed_divider,

        data_out_enable => data_out_enable_vector_fixed_divider,

        -- DATA
        SIZE_IN   => size_in_vector_fixed_divider,
        data_a_in => data_a_in_vector_fixed_divider,
        data_b_in => data_b_in_vector_fixed_divider,

        data_out     => data_out_vector_fixed_divider,
        overflow_out => overflow_out_vector_fixed_divider
      );

  end generate gen_vector_fixed_divider;

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX FIXED ADDER

  gen_matrix_fixed_adder : if (ENABLE_ACCELERATOR_MATRIX_FIXED_ADDER_TEST) generate

    -- Connect the matrix fixed adder path to its stimulus and response signals.
    u_matrix_fixed_adder : model_matrix_fixed_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_fixed_adder,
        ready => ready_matrix_fixed_adder,

        operation => operation_matrix_fixed_adder,

        data_a_in_i_enable => data_a_in_i_enable_matrix_fixed_adder,
        data_a_in_j_enable => data_a_in_j_enable_matrix_fixed_adder,
        data_b_in_i_enable => data_b_in_i_enable_matrix_fixed_adder,
        data_b_in_j_enable => data_b_in_j_enable_matrix_fixed_adder,

        data_out_i_enable => data_out_i_enable_matrix_fixed_adder,
        data_out_j_enable => data_out_j_enable_matrix_fixed_adder,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_fixed_adder,
        SIZE_J_IN => size_j_in_matrix_fixed_adder,
        data_a_in => data_a_in_matrix_fixed_adder,
        data_b_in => data_b_in_matrix_fixed_adder,

        data_out     => data_out_matrix_fixed_adder,
        overflow_out => overflow_out_matrix_fixed_adder
      );

  end generate gen_matrix_fixed_adder;

  -- MATRIX FIXED MULTIPLIER

  gen_matrix_fixed_multiplier : if (ENABLE_ACCELERATOR_MATRIX_FIXED_MULTIPLIER_TEST) generate

    -- Connect the matrix fixed multiplier path to its stimulus and response signals.
    u_matrix_fixed_multiplier : model_matrix_fixed_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_fixed_multiplier,
        ready => ready_matrix_fixed_multiplier,

        data_a_in_i_enable => data_a_in_i_enable_matrix_fixed_multiplier,
        data_a_in_j_enable => data_a_in_j_enable_matrix_fixed_multiplier,
        data_b_in_i_enable => data_b_in_i_enable_matrix_fixed_multiplier,
        data_b_in_j_enable => data_b_in_j_enable_matrix_fixed_multiplier,

        data_out_i_enable => data_out_i_enable_matrix_fixed_multiplier,
        data_out_j_enable => data_out_j_enable_matrix_fixed_multiplier,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_fixed_multiplier,
        SIZE_J_IN => size_j_in_matrix_fixed_multiplier,
        data_a_in => data_a_in_matrix_fixed_multiplier,
        data_b_in => data_b_in_matrix_fixed_multiplier,

        data_out     => data_out_matrix_fixed_multiplier,
        overflow_out => overflow_out_matrix_fixed_multiplier
      );

  end generate gen_matrix_fixed_multiplier;

  -- MATRIX FIXED DIVIDER

  gen_matrix_fixed_divider : if (ENABLE_ACCELERATOR_MATRIX_FIXED_DIVIDER_TEST) generate

    -- Connect the matrix fixed divider path to its stimulus and response signals.
    u_matrix_fixed_divider : model_matrix_fixed_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_fixed_divider,
        ready => ready_matrix_fixed_divider,

        data_a_in_i_enable => data_a_in_i_enable_matrix_fixed_divider,
        data_a_in_j_enable => data_a_in_j_enable_matrix_fixed_divider,
        data_b_in_i_enable => data_b_in_i_enable_matrix_fixed_divider,
        data_b_in_j_enable => data_b_in_j_enable_matrix_fixed_divider,

        data_out_i_enable => data_out_i_enable_matrix_fixed_divider,
        data_out_j_enable => data_out_j_enable_matrix_fixed_divider,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_fixed_divider,
        SIZE_J_IN => size_j_in_matrix_fixed_divider,
        data_a_in => data_a_in_matrix_fixed_divider,
        data_b_in => data_b_in_matrix_fixed_divider,

        data_out     => data_out_matrix_fixed_divider,
        overflow_out => overflow_out_matrix_fixed_divider
      );

  end generate gen_matrix_fixed_divider;

  ------------------------------------------------------------------------------
  -- TENSOR
  ------------------------------------------------------------------------------

  -- TENSOR FIXED ADDER

  gen_tensor_fixed_adder : if (ENABLE_ACCELERATOR_TENSOR_FIXED_ADDER_TEST) generate

    -- Connect the tensor fixed adder path to its stimulus and response signals.
    u_tensor_fixed_adder : model_tensor_fixed_adder
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_fixed_adder,
        ready => ready_tensor_fixed_adder,

        operation => operation_tensor_fixed_adder,

        data_a_in_i_enable => data_a_in_i_enable_tensor_fixed_adder,
        data_a_in_j_enable => data_a_in_j_enable_tensor_fixed_adder,
        data_a_in_k_enable => data_a_in_k_enable_tensor_fixed_adder,
        data_b_in_i_enable => data_b_in_i_enable_tensor_fixed_adder,
        data_b_in_j_enable => data_b_in_j_enable_tensor_fixed_adder,
        data_b_in_k_enable => data_b_in_k_enable_tensor_fixed_adder,

        data_out_i_enable => data_out_i_enable_tensor_fixed_adder,
        data_out_j_enable => data_out_j_enable_tensor_fixed_adder,
        data_out_k_enable => data_out_k_enable_tensor_fixed_adder,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_fixed_adder,
        SIZE_J_IN => size_j_in_tensor_fixed_adder,
        SIZE_K_IN => size_k_in_tensor_fixed_adder,
        data_a_in => data_a_in_tensor_fixed_adder,
        data_b_in => data_b_in_tensor_fixed_adder,

        data_out     => data_out_tensor_fixed_adder,
        overflow_out => overflow_out_tensor_fixed_adder
      );

  end generate gen_tensor_fixed_adder;

  -- TENSOR FIXED MULTIPLIER

  gen_tensor_fixed_multiplier : if (ENABLE_ACCELERATOR_TENSOR_FIXED_MULTIPLIER_TEST) generate

    -- Connect the tensor fixed multiplier path to its stimulus and response signals.
    u_tensor_fixed_multiplier : model_tensor_fixed_multiplier
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_fixed_multiplier,
        ready => ready_tensor_fixed_multiplier,

        data_a_in_i_enable => data_a_in_i_enable_tensor_fixed_multiplier,
        data_a_in_j_enable => data_a_in_j_enable_tensor_fixed_multiplier,
        data_a_in_k_enable => data_a_in_k_enable_tensor_fixed_multiplier,
        data_b_in_i_enable => data_b_in_i_enable_tensor_fixed_multiplier,
        data_b_in_j_enable => data_b_in_j_enable_tensor_fixed_multiplier,
        data_b_in_k_enable => data_b_in_k_enable_tensor_fixed_multiplier,

        data_out_i_enable => data_out_i_enable_tensor_fixed_multiplier,
        data_out_j_enable => data_out_j_enable_tensor_fixed_multiplier,
        data_out_k_enable => data_out_k_enable_tensor_fixed_multiplier,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_fixed_multiplier,
        SIZE_J_IN => size_j_in_tensor_fixed_multiplier,
        SIZE_K_IN => size_k_in_tensor_fixed_multiplier,
        data_a_in => data_a_in_tensor_fixed_multiplier,
        data_b_in => data_b_in_tensor_fixed_multiplier,

        data_out     => data_out_tensor_fixed_multiplier,
        overflow_out => overflow_out_tensor_fixed_multiplier
      );

  end generate gen_tensor_fixed_multiplier;

  -- TENSOR FIXED DIVIDER

  gen_tensor_fixed_divider : if (ENABLE_ACCELERATOR_TENSOR_FIXED_DIVIDER_TEST) generate

    -- Connect the tensor fixed divider path to its stimulus and response signals.
    u_tensor_fixed_divider : model_tensor_fixed_divider
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_fixed_divider,
        ready => ready_tensor_fixed_divider,

        data_a_in_i_enable => data_a_in_i_enable_tensor_fixed_divider,
        data_a_in_j_enable => data_a_in_j_enable_tensor_fixed_divider,
        data_a_in_k_enable => data_a_in_k_enable_tensor_fixed_divider,
        data_b_in_i_enable => data_b_in_i_enable_tensor_fixed_divider,
        data_b_in_j_enable => data_b_in_j_enable_tensor_fixed_divider,
        data_b_in_k_enable => data_b_in_k_enable_tensor_fixed_divider,

        data_out_i_enable => data_out_i_enable_tensor_fixed_divider,
        data_out_j_enable => data_out_j_enable_tensor_fixed_divider,
        data_out_k_enable => data_out_k_enable_tensor_fixed_divider,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_fixed_divider,
        SIZE_J_IN => size_j_in_tensor_fixed_divider,
        SIZE_K_IN => size_k_in_tensor_fixed_divider,
        data_a_in => data_a_in_tensor_fixed_divider,
        data_b_in => data_b_in_tensor_fixed_divider,

        data_out     => data_out_tensor_fixed_divider,
        overflow_out => overflow_out_tensor_fixed_divider
      );

  end generate gen_tensor_fixed_divider;

end model_fixed_testbench_architecture;
