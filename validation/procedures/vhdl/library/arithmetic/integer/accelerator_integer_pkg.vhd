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

-- Declare the integer test data and stimulus interface.
package accelerator_integer_pkg is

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

  -- INTEGERS
  -- Encode positive test values as bit patterns.
  constant INT_P_ZERO  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(0, DATA_SIZE));
  constant INT_P_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(1, DATA_SIZE));
  constant INT_P_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(2, DATA_SIZE));
  constant INT_P_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(3, DATA_SIZE));
  constant INT_P_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(4, DATA_SIZE));
  constant INT_P_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(5, DATA_SIZE));
  constant INT_P_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(6, DATA_SIZE));
  constant INT_P_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(7, DATA_SIZE));
  constant INT_P_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(8, DATA_SIZE));
  constant INT_P_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(9, DATA_SIZE));

  -- Encode negative test values as bit patterns.
  constant INT_N_ONE   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-1, DATA_SIZE));
  constant INT_N_TWO   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-2, DATA_SIZE));
  constant INT_N_THREE : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-3, DATA_SIZE));
  constant INT_N_FOUR  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-4, DATA_SIZE));
  constant INT_N_FIVE  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-5, DATA_SIZE));
  constant INT_N_SIX   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-6, DATA_SIZE));
  constant INT_N_SEVEN : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-7, DATA_SIZE));
  constant INT_N_EIGHT : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-8, DATA_SIZE));
  constant INT_N_NINE  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_signed(-9, DATA_SIZE));

  -- Integer Buffer
  constant TENSOR_SAMPLE_A : tensor_buffer := (((INT_P_TWO, INT_P_ONE, INT_P_THREE, INT_P_FOUR), (INT_P_TWO, INT_P_ONE, INT_P_ONE, INT_P_TWO), (INT_P_NINE, INT_P_ONE, INT_P_FOUR, INT_P_TWO), (INT_P_ONE, INT_P_SIX, INT_P_ONE, INT_P_TWO)), ((INT_P_FOUR, INT_P_NINE, INT_P_FOUR, INT_P_EIGHT), (INT_P_TWO, INT_P_TWO, INT_P_ONE, INT_P_ONE), (INT_P_THREE, INT_P_ONE, INT_P_SIX, INT_P_FIVE), (INT_P_FOUR, INT_P_FOUR, INT_P_FIVE, INT_P_EIGHT)), ((INT_P_EIGHT, INT_P_ONE, INT_P_SIX, INT_P_TWO), (INT_P_EIGHT, INT_P_FIVE, INT_P_SIX, INT_P_TWO), (INT_P_NINE, INT_P_ONE, INT_P_FIVE, INT_P_NINE), (INT_P_ONE, INT_P_FOUR, INT_P_ONE, INT_P_FOUR)), ((INT_P_ONE, INT_P_THREE, INT_P_ONE, INT_P_TWO), (INT_P_EIGHT, INT_P_FOUR, INT_P_ONE, INT_P_EIGHT), (INT_P_FIVE, INT_P_EIGHT, INT_P_THREE, INT_P_FOUR), (INT_P_ONE, INT_P_FOUR, INT_N_THREE, INT_P_EIGHT)));
  constant TENSOR_SAMPLE_B : tensor_buffer := (((INT_P_TWO, INT_P_FIVE, INT_P_THREE, INT_P_ONE), (INT_P_ONE, INT_P_FOUR, INT_P_ONE, INT_P_FOUR), (INT_P_TWO, INT_P_FOUR, INT_P_NINE, INT_P_EIGHT), (INT_P_FOUR, INT_P_TWO, INT_P_ONE, INT_P_TWO)), ((INT_P_THREE, INT_P_ONE, INT_P_FIVE, INT_P_SIX), (INT_P_FIVE, INT_P_FOUR, INT_P_EIGHT, INT_P_FOUR), (INT_P_FOUR, INT_P_FIVE, INT_P_FOUR, INT_P_ONE), (INT_P_FIVE, INT_P_SIX, INT_P_EIGHT, INT_P_FIVE)), ((INT_P_EIGHT, INT_P_NINE, INT_P_ONE, INT_P_FIVE), (INT_P_ONE, INT_P_TWO, INT_P_SIX, INT_P_ONE), (INT_P_NINE, INT_P_FOUR, INT_P_EIGHT, INT_P_ONE), (INT_P_FIVE, INT_P_FOUR, INT_P_EIGHT, INT_P_FOUR)), ((INT_P_FIVE, INT_P_FOUR, INT_N_NINE, INT_P_ONE), (INT_P_THREE, INT_P_EIGHT, INT_P_FOUR, INT_P_FOUR), (INT_P_THREE, INT_P_six, INT_P_FOUR, INT_P_SIX), (INT_P_ONE, INT_P_EIGHT, INT_N_ONE, INT_P_EIGHT)));

  -- Provide paired matrix operands for the test cases.
  constant MATRIX_SAMPLE_A : matrix_buffer := ((INT_P_ONE, INT_N_ONE, INT_P_FOUR, INT_P_ONE), (INT_P_THREE, INT_P_SIX, INT_N_ONE, INT_N_NINE), (INT_P_SEVEN, INT_P_FOUR, INT_P_EIGHT, INT_P_FOUR), (INT_P_FIVE, INT_P_SIX, INT_P_THREE, INT_P_NINE));
  constant MATRIX_SAMPLE_B : matrix_buffer := ((INT_P_ONE, INT_P_TWO, INT_P_SEVEN, INT_P_SIX), (INT_P_FOUR, INT_P_NINE, INT_P_TWO, INT_P_ONE), (INT_P_ONE, INT_P_FIVE, INT_P_THREE, INT_P_SIX), (INT_P_EIGHT, INT_P_FOUR, INT_N_ONE, INT_P_FOUR));

  -- Provide paired vector operands for the test cases.
  constant VECTOR_SAMPLE_A : vector_buffer := (INT_P_FOUR, INT_N_ONE, INT_P_SEVEN, INT_N_THREE);
  constant VECTOR_SAMPLE_B : vector_buffer := (INT_P_THREE, INT_P_SIX, INT_N_NINE, INT_N_ONE);

  -- Provide paired scalar operands for the test cases.
  constant SCALAR_SAMPLE_A : std_logic_vector(DATA_SIZE - 1 downto 0) := INT_P_NINE;
  constant SCALAR_SAMPLE_B : std_logic_vector(DATA_SIZE - 1 downto 0) := INT_N_FOUR;

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Expose the active test and case names in waveforms.
  signal monitor_test : string(70 downto 1) := "                                                                      ";
  signal monitor_case : string(70 downto 1) := "                                                                      ";

  -- SCALAR-FUNCTIONALITY
  signal stimulus_accelerator_scalar_integer_adder_test      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_test : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_test    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_integer_adder_case_0      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_0    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_integer_adder_case_1      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_1    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_integer_adder_case_2      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_2 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_2    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_integer_adder_case_3      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_3 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_3    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_integer_adder_case_4      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_4 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_4    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_integer_adder_case_5      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_5 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_5    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_integer_adder_case_6      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_6 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_6    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_scalar_integer_adder_case_7      : boolean := false;
  signal stimulus_accelerator_scalar_integer_multiplier_case_7 : boolean := false;
  signal stimulus_accelerator_scalar_integer_divider_case_7    : boolean := false;

  -- VECTOR-FUNCTIONALITY
  signal stimulus_accelerator_vector_integer_adder_test      : boolean := false;
  signal stimulus_accelerator_vector_integer_multiplier_test : boolean := false;
  signal stimulus_accelerator_vector_integer_divider_test    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_vector_integer_adder_case_0      : boolean := false;
  signal stimulus_accelerator_vector_integer_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_vector_integer_divider_case_0    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_vector_integer_adder_case_1      : boolean := false;
  signal stimulus_accelerator_vector_integer_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_vector_integer_divider_case_1    : boolean := false;

  -- MATRIX-FUNCTIONALITY
  signal stimulus_accelerator_matrix_integer_adder_test      : boolean := false;
  signal stimulus_accelerator_matrix_integer_multiplier_test : boolean := false;
  signal stimulus_accelerator_matrix_integer_divider_test    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_matrix_integer_adder_case_0      : boolean := false;
  signal stimulus_accelerator_matrix_integer_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_matrix_integer_divider_case_0    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_matrix_integer_adder_case_1      : boolean := false;
  signal stimulus_accelerator_matrix_integer_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_matrix_integer_divider_case_1    : boolean := false;

  -- TENSOR-FUNCTIONALITY
  signal stimulus_accelerator_tensor_integer_adder_test      : boolean := false;
  signal stimulus_accelerator_tensor_integer_multiplier_test : boolean := false;
  signal stimulus_accelerator_tensor_integer_divider_test    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_tensor_integer_adder_case_0      : boolean := false;
  signal stimulus_accelerator_tensor_integer_multiplier_case_0 : boolean := false;
  signal stimulus_accelerator_tensor_integer_divider_case_0    : boolean := false;

  -- Enable the selected stimulus cases.
  signal stimulus_accelerator_tensor_integer_adder_case_1      : boolean := false;
  signal stimulus_accelerator_tensor_integer_multiplier_case_1 : boolean := false;
  signal stimulus_accelerator_tensor_integer_divider_case_1    : boolean := false;

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  component accelerator_integer_stimulus is
    generic (
      -- SYSTEM-SIZE
      DATA_SIZE    : integer := 128;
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
      -- STIMULUS INTEGER SCALAR
      ------------------------------------------------------------------------------

      -- SCALAR ADDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      scalar_integer_adder_start : out   std_logic;
      scalar_integer_adder_ready : in    std_logic;

      -- Select the arithmetic operation for this operand pair.
      scalar_integer_adder_operation : out   std_logic;

      -- DATA
      -- Carry the operand bits between the stimulus and the data path.
      scalar_integer_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_integer_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      scalar_integer_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_integer_adder_overflow_out : in    std_logic;

      -- SCALAR MULTIPLIER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      scalar_integer_multiplier_start : out   std_logic;
      scalar_integer_multiplier_ready : in    std_logic;

      -- DATA
      -- Carry the operand bits between the stimulus and the data path.
      scalar_integer_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_integer_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      scalar_integer_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_integer_multiplier_overflow_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- SCALAR DIVIDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      scalar_integer_divider_start : out   std_logic;
      scalar_integer_divider_ready : in    std_logic;

      -- DATA
      -- Carry the operand bits between the stimulus and the data path.
      scalar_integer_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_integer_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      scalar_integer_divider_data_out      : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      scalar_integer_divider_remainder_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      ------------------------------------------------------------------------------
      -- STIMULUS INTEGER VECTOR
      ------------------------------------------------------------------------------

      -- VECTOR ADDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      vector_integer_adder_start : out   std_logic;
      vector_integer_adder_ready : in    std_logic;

      -- Select the arithmetic operation for this operand pair.
      vector_integer_adder_operation : out   std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      vector_integer_adder_data_a_in_enable : out   std_logic;
      vector_integer_adder_data_b_in_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      vector_integer_adder_data_out_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      vector_integer_adder_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_integer_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_integer_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      vector_integer_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_integer_adder_overflow_out : in    std_logic;

      -- VECTOR MULTIPLIER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      vector_integer_multiplier_start : out   std_logic;
      vector_integer_multiplier_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      vector_integer_multiplier_data_a_in_enable : out   std_logic;
      vector_integer_multiplier_data_b_in_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      vector_integer_multiplier_data_out_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      vector_integer_multiplier_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_integer_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_integer_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      vector_integer_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_integer_multiplier_overflow_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- VECTOR DIVIDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      vector_integer_divider_start : out   std_logic;
      vector_integer_divider_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      vector_integer_divider_data_a_in_enable : out   std_logic;
      vector_integer_divider_data_b_in_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      vector_integer_divider_data_out_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      vector_integer_divider_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      vector_integer_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_integer_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      vector_integer_divider_data_out      : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      vector_integer_divider_remainder_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      ------------------------------------------------------------------------------
      -- STIMULUS INTEGER MATRIX
      ------------------------------------------------------------------------------

      -- MATRIX ADDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      matrix_integer_adder_start : out   std_logic;
      matrix_integer_adder_ready : in    std_logic;

      -- Select the arithmetic operation for this operand pair.
      matrix_integer_adder_operation : out   std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      matrix_integer_adder_data_a_in_i_enable : out   std_logic;
      matrix_integer_adder_data_a_in_j_enable : out   std_logic;
      matrix_integer_adder_data_b_in_i_enable : out   std_logic;
      matrix_integer_adder_data_b_in_j_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      matrix_integer_adder_data_out_i_enable : in    std_logic;
      matrix_integer_adder_data_out_j_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      matrix_integer_adder_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_integer_adder_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_integer_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_integer_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      matrix_integer_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_integer_adder_overflow_out : in    std_logic;

      -- MATRIX MULTIPLIER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      matrix_integer_multiplier_start : out   std_logic;
      matrix_integer_multiplier_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      matrix_integer_multiplier_data_a_in_i_enable : out   std_logic;
      matrix_integer_multiplier_data_a_in_j_enable : out   std_logic;
      matrix_integer_multiplier_data_b_in_i_enable : out   std_logic;
      matrix_integer_multiplier_data_b_in_j_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      matrix_integer_multiplier_data_out_i_enable : in    std_logic;
      matrix_integer_multiplier_data_out_j_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      matrix_integer_multiplier_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_integer_multiplier_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_integer_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_integer_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      matrix_integer_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_integer_multiplier_overflow_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- MATRIX DIVIDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      matrix_integer_divider_start : out   std_logic;
      matrix_integer_divider_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      matrix_integer_divider_data_a_in_i_enable : out   std_logic;
      matrix_integer_divider_data_a_in_j_enable : out   std_logic;
      matrix_integer_divider_data_b_in_i_enable : out   std_logic;
      matrix_integer_divider_data_b_in_j_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      matrix_integer_divider_data_out_i_enable : in    std_logic;
      matrix_integer_divider_data_out_j_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      matrix_integer_divider_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_integer_divider_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      matrix_integer_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_integer_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      matrix_integer_divider_data_out      : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      matrix_integer_divider_remainder_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      ------------------------------------------------------------------------------
      -- STIMULUS INTEGER TENSOR
      ------------------------------------------------------------------------------

      -- TENSOR ADDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      tensor_integer_adder_start : out   std_logic;
      tensor_integer_adder_ready : in    std_logic;

      -- Select the arithmetic operation for this operand pair.
      tensor_integer_adder_operation : out   std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      tensor_integer_adder_data_a_in_i_enable : out   std_logic;
      tensor_integer_adder_data_a_in_j_enable : out   std_logic;
      tensor_integer_adder_data_a_in_k_enable : out   std_logic;
      tensor_integer_adder_data_b_in_i_enable : out   std_logic;
      tensor_integer_adder_data_b_in_j_enable : out   std_logic;
      tensor_integer_adder_data_b_in_k_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      tensor_integer_adder_data_out_i_enable : in    std_logic;
      tensor_integer_adder_data_out_j_enable : in    std_logic;
      tensor_integer_adder_data_out_k_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      tensor_integer_adder_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_adder_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_adder_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_adder_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_integer_adder_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      tensor_integer_adder_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_integer_adder_overflow_out : in    std_logic;

      -- TENSOR MULTIPLIER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      tensor_integer_multiplier_start : out   std_logic;
      tensor_integer_multiplier_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      tensor_integer_multiplier_data_a_in_i_enable : out   std_logic;
      tensor_integer_multiplier_data_a_in_j_enable : out   std_logic;
      tensor_integer_multiplier_data_a_in_k_enable : out   std_logic;
      tensor_integer_multiplier_data_b_in_i_enable : out   std_logic;
      tensor_integer_multiplier_data_b_in_j_enable : out   std_logic;
      tensor_integer_multiplier_data_b_in_k_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      tensor_integer_multiplier_data_out_i_enable : in    std_logic;
      tensor_integer_multiplier_data_out_j_enable : in    std_logic;
      tensor_integer_multiplier_data_out_k_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      tensor_integer_multiplier_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_multiplier_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_multiplier_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_multiplier_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_integer_multiplier_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      tensor_integer_multiplier_data_out     : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_integer_multiplier_overflow_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- TENSOR DIVIDER
      -- CONTROL
      -- Coordinate operation launch and completion with the test driver.
      tensor_integer_divider_start : out   std_logic;
      tensor_integer_divider_ready : in    std_logic;

      -- Qualify input elements at the corresponding dimension boundaries.
      tensor_integer_divider_data_a_in_i_enable : out   std_logic;
      tensor_integer_divider_data_a_in_j_enable : out   std_logic;
      tensor_integer_divider_data_a_in_k_enable : out   std_logic;
      tensor_integer_divider_data_b_in_i_enable : out   std_logic;
      tensor_integer_divider_data_b_in_j_enable : out   std_logic;
      tensor_integer_divider_data_b_in_k_enable : out   std_logic;

      -- Qualify output elements at the corresponding dimension boundaries.
      tensor_integer_divider_data_out_i_enable : in    std_logic;
      tensor_integer_divider_data_out_j_enable : in    std_logic;
      tensor_integer_divider_data_out_k_enable : in    std_logic;

      -- DATA
      -- Specify the bounds of the current sample sequence.
      tensor_integer_divider_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_divider_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_divider_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
      tensor_integer_divider_data_a_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_integer_divider_data_b_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Carry the result bits back to the test driver.
      tensor_integer_divider_data_out      : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      tensor_integer_divider_remainder_out : in    std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

------------------------------------------------------------------------------
-- Functions
------------------------------------------------------------------------------

end accelerator_integer_pkg;
