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

-- Declare the float test data and stimulus interface.
package accelerator_float_pkg is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- SYSTEM-SIZE

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- SYSTEM-SIZE
  constant X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x in 0 to X-1
  constant Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y in 0 to Y-1
  constant N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j in 0 to N-1
  constant W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k in 0 to W-1
  constant L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l in 0 to L-1
  constant R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- i in 0 to R-1

  -- FLOATS
  -- Encode positive test values as bit patterns.
  constant FLOAT_P_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"0000000000000000";
  constant FLOAT_P_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"3FF199999999999A";
  constant FLOAT_P_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"400199999999999A";
  constant FLOAT_P_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := X"400A666666666666";
  constant FLOAT_P_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401199999999999A";
  constant FLOAT_P_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"4016000000000000";
  constant FLOAT_P_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401A666666666666";
  constant FLOAT_P_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := X"401ECCCCCCCCCCCD";
  constant FLOAT_P_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := X"402199999999999A";
  constant FLOAT_P_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"4023CCCCCCCCCCCD";
  constant FLOAT_P_INF   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"7FF0000000000000";

  -- Encode negative test values as bit patterns.
  constant FLOAT_N_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"8000000000000000";
  constant FLOAT_N_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"BFF199999999999A";
  constant FLOAT_N_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C00199999999999A";
  constant FLOAT_N_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C00A666666666666";
  constant FLOAT_N_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01199999999999A";
  constant FLOAT_N_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C016000000000000";
  constant FLOAT_N_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01A666666666666";
  constant FLOAT_N_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C01ECCCCCCCCCCCD";
  constant FLOAT_N_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C02199999999999A";
  constant FLOAT_N_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := X"C023CCCCCCCCCCCD";
  constant FLOAT_N_INF   : std_logic_vector(DATA_SIZE - 1 downto 0) := X"FFF0000000000000";

  -- Float Buffer
  constant TENSOR_SAMPLE_A : tensor_buffer := (((FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_THREE, FLOAT_P_FOUR), (FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_ONE, FLOAT_P_TWO), (FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_TWO), (FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_ONE, FLOAT_P_TWO)), ((FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_FOUR, FLOAT_P_EIGHT), (FLOAT_P_TWO, FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_FIVE), (FLOAT_P_FOUR, FLOAT_P_FOUR, FLOAT_P_FIVE, FLOAT_P_EIGHT)), ((FLOAT_P_EIGHT, FLOAT_P_ONE, FLOAT_P_SIX, FLOAT_P_TWO), (FLOAT_P_EIGHT, FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_TWO), (FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_NINE), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_FOUR)), ((FLOAT_P_ONE, FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_TWO), (FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_EIGHT), (FLOAT_P_FIVE, FLOAT_P_EIGHT, FLOAT_P_THREE, FLOAT_P_FOUR), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_N_THREE, FLOAT_P_EIGHT)));
  constant TENSOR_SAMPLE_B : tensor_buffer := (((FLOAT_P_TWO, FLOAT_P_FIVE, FLOAT_P_THREE, FLOAT_P_ONE), (FLOAT_P_ONE, FLOAT_P_FOUR, FLOAT_P_ONE, FLOAT_P_FOUR), (FLOAT_P_TWO, FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_EIGHT), (FLOAT_P_FOUR, FLOAT_P_TWO, FLOAT_P_ONE, FLOAT_P_TWO)), ((FLOAT_P_THREE, FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_SIX), (FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR), (FLOAT_P_FOUR, FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_ONE), (FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_EIGHT, FLOAT_P_FIVE)), ((FLOAT_P_EIGHT, FLOAT_P_NINE, FLOAT_P_ONE, FLOAT_P_FIVE), (FLOAT_P_ONE, FLOAT_P_TWO, FLOAT_P_SIX, FLOAT_P_ONE), (FLOAT_P_NINE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_ONE), (FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR)), ((FLOAT_P_FIVE, FLOAT_P_FOUR, FLOAT_N_NINE, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_P_FOUR), (FLOAT_P_THREE, FLOAT_P_six, FLOAT_P_FOUR, FLOAT_P_SIX), (FLOAT_P_ONE, FLOAT_P_EIGHT, FLOAT_N_ONE, FLOAT_P_EIGHT)));

  -- Provide paired matrix operands for the test cases.
  constant MATRIX_SAMPLE_A : matrix_buffer := ((FLOAT_P_ONE, FLOAT_N_ONE, FLOAT_P_FOUR, FLOAT_P_ONE), (FLOAT_P_THREE, FLOAT_P_SIX, FLOAT_N_ONE, FLOAT_N_NINE), (FLOAT_P_SEVEN, FLOAT_P_FOUR, FLOAT_P_EIGHT, FLOAT_P_FOUR), (FLOAT_P_FIVE, FLOAT_P_SIX, FLOAT_P_THREE, FLOAT_P_NINE));
  constant MATRIX_SAMPLE_B : matrix_buffer := ((FLOAT_P_ONE, FLOAT_P_TWO, FLOAT_P_SEVEN, FLOAT_P_SIX), (FLOAT_P_FOUR, FLOAT_P_NINE, FLOAT_P_TWO, FLOAT_P_ONE), (FLOAT_P_ONE, FLOAT_P_FIVE, FLOAT_P_THREE, FLOAT_P_SIX), (FLOAT_P_EIGHT, FLOAT_P_FOUR, FLOAT_N_ONE, FLOAT_P_FOUR));

  -- Provide paired vector operands for the test cases.
  constant VECTOR_SAMPLE_A : vector_buffer := (FLOAT_P_FOUR, FLOAT_N_ONE, FLOAT_P_SEVEN, FLOAT_N_THREE);
  constant VECTOR_SAMPLE_B : vector_buffer := (FLOAT_P_THREE, FLOAT_P_SIX, FLOAT_N_NINE, FLOAT_N_ONE);

  -- Provide paired scalar operands for the test cases.
  constant SCALAR_SAMPLE_A : std_logic_vector(DATA_SIZE - 1 downto 0) := FLOAT_P_NINE;
  constant SCALAR_SAMPLE_B : std_logic_vector(DATA_SIZE - 1 downto 0) := FLOAT_N_FOUR;

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Expose the active test and case names in waveforms.
  signal monitor_test : string(70 downto 1) := "                                                                      ";
  signal monitor_case : string(70 downto 1) := "                                                                      ";

  -- SCALAR-FUNCTIONALITY
  signal stimulus_accelerator_scalar_adder_test      : boolean := false;
  signal stimulus_accelerator_scalar_multiplier_test : boolean := false;
  signal stimulus_accelerator_scalar_divider_test    : boolean := false;

  -- Enable the selected stimulus tests.
  signal stimulus_accelerator_scalar_float_adder_test      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_test : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_test    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_0      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_0    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_1      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_1    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_2      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_2 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_2    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_3      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_3 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_3    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_4      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_4 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_4    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_5      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_5 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_5    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_6      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_6 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_6    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_7      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_7 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_7    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_8      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_8 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_8    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_9      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_9 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_9    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_10      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_10 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_10    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_11      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_11 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_11    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_12      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_12 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_12    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_13      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_13 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_13    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_14      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_14 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_14    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_float_adder_case_15      : boolean := false;
  signal stimulus_accelerator_scalar_float_multiplier_case_15 : boolean := false;
  signal stimulus_accelerator_scalar_float_divider_case_15    : boolean := false;

  -- VECTOR-FUNCTIONALITY
  signal stimulus_accelerator_vector_float_adder_test      : boolean := false;
  signal stimulus_accelerator_vector_float_multiplier_test : boolean := false;
  signal stimulus_accelerator_vector_float_divider_test    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_vector_float_adder_case_0      : boolean := false;
  signal stimulus_accelerator_vector_float_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_vector_float_divider_case_0    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_vector_float_adder_case_1      : boolean := false;
  signal stimulus_accelerator_vector_float_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_vector_float_divider_case_1    : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_matrix_float_adder_test      : boolean := false;
  signal stimulus_accelerator_matrix_float_multiplier_test : boolean := false;
  signal stimulus_accelerator_matrix_float_divider_test    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_matrix_float_adder_case_0      : boolean := false;
  signal stimulus_accelerator_matrix_float_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_matrix_float_divider_case_0    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_matrix_float_adder_case_1      : boolean := false;
  signal stimulus_accelerator_matrix_float_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_matrix_float_divider_case_1    : boolean := false;

  -- TENSOR-FUNCTIONALITY
  signal stimulus_accelerator_tensor_float_adder_test      : boolean := false;
  signal stimulus_accelerator_tensor_float_multiplier_test : boolean := false;
  signal stimulus_accelerator_tensor_float_divider_test    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_tensor_float_adder_case_0      : boolean := false;
  signal stimulus_accelerator_tensor_float_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_tensor_float_divider_case_0    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_tensor_float_adder_case_1      : boolean := false;
  signal stimulus_accelerator_tensor_float_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_tensor_float_divider_case_1    : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_float_stimulus is
    generic (
      -- SYSTEM-SIZE
      DATA_SIZE    : integer := 64;
      CONTROL_SIZE : integer := 4;

      X : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- x in 0 to X-1
      Y : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- y in 0 to Y-1
      N : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- j in 0 to N-1
      W : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- k in 0 to W-1
      L : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE)); -- l in 0 to L-1
      R : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(64, DATA_SIZE))  -- i in 0 to R-1
    );
    port (
      -- GLOBAL
      -- Time the stimulus and reset sequence with the test clock.
      clk : out   std_logic;
      rst : out   std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS SCALAR FLOAT
      ------------------------------------------------------------------------------

      -- SCALAR FLOAT ADDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      scalar_float_adder_start : out   std_logic;
      scalar_float_adder_ready : in    std_logic;

      -- Select the arithmetic operation for this operand pair.
      scalar_float_adder_operation : out   std_logic;

      -- DATA
      -- Carry the operand bits between the stimulus and the data path.
      scalar_float_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_adder_overflow_out : in    std_logic;

      -- SCALAR FLOAT MULTIPLIER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      scalar_float_multiplier_start : out   std_logic;
      scalar_float_multiplier_ready : in    std_logic;

      -- DATA
      -- Carry the operand bits between the stimulus and the data path.
      scalar_float_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_multiplier_overflow_out : in    std_logic;

      -- SCALAR FLOAT DIVIDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      scalar_float_divider_start : out   std_logic;
      scalar_float_divider_ready : in    std_logic;

      -- DATA
      -- Carry the operand bits between the stimulus and the data path.
      scalar_float_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_float_divider_overflow_out : in    std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR FLOAT
      ------------------------------------------------------------------------------

      -- VECTOR FLOAT ADDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      vector_float_adder_start : out   std_logic;
      vector_float_adder_ready : in    std_logic;

      -- Select the arithmetic operation for this operand pair.
      vector_float_adder_operation : out   std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      vector_float_adder_data_a_in_enable : out   std_logic;
      vector_float_adder_data_b_in_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      vector_float_adder_data_out_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      vector_float_adder_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_float_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_adder_overflow_out : in    std_logic;

      -- VECTOR FLOAT MULTIPLIER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      vector_float_multiplier_start : out   std_logic;
      vector_float_multiplier_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      vector_float_multiplier_data_a_in_enable : out   std_logic;
      vector_float_multiplier_data_b_in_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      vector_float_multiplier_data_out_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      vector_float_multiplier_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_float_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_multiplier_overflow_out : in    std_logic;

      -- VECTOR FLOAT DIVIDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      vector_float_divider_start : out   std_logic;
      vector_float_divider_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      vector_float_divider_data_a_in_enable : out   std_logic;
      vector_float_divider_data_b_in_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      vector_float_divider_data_out_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      vector_float_divider_size_in      : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_float_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_float_divider_overflow_out : in    std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX FLOAT
      ------------------------------------------------------------------------------

      -- MATRIX FLOAT ADDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      matrix_float_adder_start : out   std_logic;
      matrix_float_adder_ready : in    std_logic;

      -- Select the arithmetic operation for this operand pair.
      matrix_float_adder_operation : out   std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      matrix_float_adder_data_a_in_i_enable : out   std_logic;
      matrix_float_adder_data_a_in_j_enable : out   std_logic;
      matrix_float_adder_data_b_in_i_enable : out   std_logic;
      matrix_float_adder_data_b_in_j_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      matrix_float_adder_data_out_i_enable : in    std_logic;
      matrix_float_adder_data_out_j_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      matrix_float_adder_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_float_adder_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_float_adder_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_adder_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_adder_overflow_out : in    std_logic;

      -- MATRIX FLOAT MULTIPLIER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      matrix_float_multiplier_start : out   std_logic;
      matrix_float_multiplier_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      matrix_float_multiplier_data_a_in_i_enable : out   std_logic;
      matrix_float_multiplier_data_a_in_j_enable : out   std_logic;
      matrix_float_multiplier_data_b_in_i_enable : out   std_logic;
      matrix_float_multiplier_data_b_in_j_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      matrix_float_multiplier_data_out_i_enable : in    std_logic;
      matrix_float_multiplier_data_out_j_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      matrix_float_multiplier_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_float_multiplier_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_float_multiplier_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_multiplier_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_multiplier_overflow_out : in    std_logic;

      -- MATRIX FLOAT DIVIDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      matrix_float_divider_start : out   std_logic;
      matrix_float_divider_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      matrix_float_divider_data_a_in_i_enable : out   std_logic;
      matrix_float_divider_data_a_in_j_enable : out   std_logic;
      matrix_float_divider_data_b_in_i_enable : out   std_logic;
      matrix_float_divider_data_b_in_j_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      matrix_float_divider_data_out_i_enable : in    std_logic;
      matrix_float_divider_data_out_j_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      matrix_float_divider_size_i_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_float_divider_size_j_in    : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_float_divider_data_a_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_divider_data_b_in    : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_float_divider_overflow_out : in    std_logic;

      ------------------------------------------------------------------------------
      -- STIMULUS TENSOR FLOAT
      ------------------------------------------------------------------------------

      -- TENSOR ADDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      tensor_float_adder_start : out   std_logic;
      tensor_float_adder_ready : in    std_logic;

      -- Select the arithmetic operation for this operand pair.
      tensor_float_adder_operation : out   std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      tensor_float_adder_data_a_in_i_enable : out   std_logic;
      tensor_float_adder_data_a_in_j_enable : out   std_logic;
      tensor_float_adder_data_a_in_k_enable : out   std_logic;
      tensor_float_adder_data_b_in_i_enable : out   std_logic;
      tensor_float_adder_data_b_in_j_enable : out   std_logic;
      tensor_float_adder_data_b_in_k_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      tensor_float_adder_data_out_i_enable : in    std_logic;
      tensor_float_adder_data_out_j_enable : in    std_logic;
      tensor_float_adder_data_out_k_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      tensor_float_adder_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_adder_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_adder_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_float_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      tensor_float_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_float_adder_overflow_out : in    std_logic;

      -- TENSOR MULTIPLIER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      tensor_float_multiplier_start : out   std_logic;
      tensor_float_multiplier_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      tensor_float_multiplier_data_a_in_i_enable : out   std_logic;
      tensor_float_multiplier_data_a_in_j_enable : out   std_logic;
      tensor_float_multiplier_data_a_in_k_enable : out   std_logic;
      tensor_float_multiplier_data_b_in_i_enable : out   std_logic;
      tensor_float_multiplier_data_b_in_j_enable : out   std_logic;
      tensor_float_multiplier_data_b_in_k_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      tensor_float_multiplier_data_out_i_enable : in    std_logic;
      tensor_float_multiplier_data_out_j_enable : in    std_logic;
      tensor_float_multiplier_data_out_k_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      tensor_float_multiplier_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_multiplier_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_multiplier_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_float_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      tensor_float_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_float_multiplier_overflow_out : in    std_logic;

      -- TENSOR DIVIDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      tensor_float_divider_start : out   std_logic;
      tensor_float_divider_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      tensor_float_divider_data_a_in_i_enable : out   std_logic;
      tensor_float_divider_data_a_in_j_enable : out   std_logic;
      tensor_float_divider_data_a_in_k_enable : out   std_logic;
      tensor_float_divider_data_b_in_i_enable : out   std_logic;
      tensor_float_divider_data_b_in_j_enable : out   std_logic;
      tensor_float_divider_data_b_in_k_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      tensor_float_divider_data_out_i_enable : in    std_logic;
      tensor_float_divider_data_out_j_enable : in    std_logic;
      tensor_float_divider_data_out_k_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      tensor_float_divider_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_divider_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_divider_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_float_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_float_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      tensor_float_divider_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_float_divider_overflow_out : in    std_logic
    );
  end component;

------------------------------------------------------------------------------
-- Functions
------------------------------------------------------------------------------

end accelerator_float_pkg;
