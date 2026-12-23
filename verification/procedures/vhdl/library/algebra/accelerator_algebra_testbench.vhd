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
  use work.accelerator_math_vhdl_pkg.all;
  use work.accelerator_algebra_pkg.all;

-- Connect the algebra stimulus to the selected test instances.

entity accelerator_algebra_testbench is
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

    -- VECTOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_DOT_PRODUCT_TEST              : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_CONVOLUTION_TEST       : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_COSINE_SIMILARITY_TEST : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_MULTIPLICATION_TEST    : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SUMMATION_TEST         : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_MODULE_TEST            : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_DOT_PRODUCT_CASE_0              : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_CONVOLUTION_CASE_0       : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_COSINE_SIMILARITY_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_MULTIPLICATION_CASE_0    : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SUMMATION_CASE_0         : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_MODULE_CASE_0            : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_DOT_PRODUCT_CASE_1              : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_CONVOLUTION_CASE_1       : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_COSINE_SIMILARITY_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_MULTIPLICATION_CASE_1    : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SUMMATION_CASE_1         : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_MODULE_CASE_1            : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_MATRIX_CONVOLUTION_TEST        : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_VECTOR_CONVOLUTION_TEST : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INVERSE_TEST            : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_MULTIPLICATION_TEST     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_PRODUCT_TEST            : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_VECTOR_PRODUCT_TEST     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SUMMATION_TEST          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_TRANSPOSE_TEST          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_CONVOLUTION_CASE_0        : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_VECTOR_CONVOLUTION_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INVERSE_CASE_0            : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_MULTIPLICATION_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_PRODUCT_CASE_0            : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_VECTOR_PRODUCT_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SUMMATION_CASE_0          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_TRANSPOSE_CASE_0          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_CONVOLUTION_CASE_1        : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_VECTOR_CONVOLUTION_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INVERSE_CASE_1            : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_MULTIPLICATION_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_PRODUCT_CASE_1            : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_VECTOR_PRODUCT_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SUMMATION_CASE_1          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_TRANSPOSE_CASE_1          : boolean := false;

    -- TENSOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_TENSOR_CONVOLUTION_TEST        : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_MATRIX_CONVOLUTION_TEST : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INVERSE_TEST            : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_PRODUCT_TEST            : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_MATRIX_PRODUCT_TEST     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_TRANSPOSE_TEST          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_CONVOLUTION_CASE_0        : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_MATRIX_CONVOLUTION_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INVERSE_CASE_0            : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_PRODUCT_CASE_0            : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_MATRIX_PRODUCT_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_TRANSPOSE_CASE_0          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_CONVOLUTION_CASE_1        : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_MATRIX_CONVOLUTION_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INVERSE_CASE_1            : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_PRODUCT_CASE_1            : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_MATRIX_PRODUCT_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_TRANSPOSE_CASE_1          : boolean := false
  );
end accelerator_algebra_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_algebra_testbench_architecture of accelerator_algebra_testbench is

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- GLOBAL
  -- Time the stimulus and reset sequence with the test clock.
  signal clk : std_logic;
  signal rst : std_logic;

  -- DOT PRODUCT
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_dot_product : std_logic;
  signal ready_dot_product : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_dot_product : std_logic;
  signal data_b_in_enable_dot_product : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_dot_product : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal length_in_dot_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_dot_product : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_dot_product : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_dot_product  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR CONVOLUTION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_convolution : std_logic;
  signal ready_vector_convolution : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_convolution : std_logic;
  signal data_b_in_enable_vector_convolution : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_enable_vector_convolution : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_convolution : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal length_in_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_convolution : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_convolution : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_convolution  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR COSINE_SIMILARITY
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_cosine_similarity : std_logic;
  signal ready_vector_cosine_similarity : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_enable_vector_cosine_similarity : std_logic;
  signal data_b_in_enable_vector_cosine_similarity : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_enable_vector_cosine_similarity : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_cosine_similarity : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal length_in_vector_cosine_similarity : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_vector_cosine_similarity : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_vector_cosine_similarity : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_cosine_similarity  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR MULTIPLICATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_multiplication : std_logic;
  signal ready_vector_multiplication : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_length_enable_vector_multiplication : std_logic;
  signal data_in_enable_vector_multiplication        : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_length_enable_vector_multiplication : std_logic;
  signal data_enable_vector_multiplication        : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_multiplication : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_multiplication   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_vector_multiplication : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_multiplication   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_multiplication  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR SUMMATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_summation : std_logic;
  signal ready_vector_summation : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_length_enable_vector_summation : std_logic;
  signal data_in_enable_vector_summation        : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_length_enable_vector_summation : std_logic;
  signal data_enable_vector_summation        : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_summation : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_summation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_vector_summation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_summation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_summation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR MODULE
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_module : std_logic;
  signal ready_vector_module : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_module : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_enable_vector_module : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_module : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal length_in_vector_module : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_module   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_module  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX CONVOLUTION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_convolution : std_logic;
  signal ready_matrix_convolution : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_convolution : std_logic;
  signal data_a_in_j_enable_matrix_convolution : std_logic;
  signal data_b_in_i_enable_matrix_convolution : std_logic;
  signal data_b_in_j_enable_matrix_convolution : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_convolution : std_logic;
  signal data_j_enable_matrix_convolution : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_convolution : std_logic;
  signal data_out_j_enable_matrix_convolution : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_a_i_in_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_i_in_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_j_in_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX VECTOR CONVOLUTION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_vector_convolution : std_logic;
  signal ready_matrix_vector_convolution : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_vector_convolution : std_logic;
  signal data_a_in_j_enable_matrix_vector_convolution : std_logic;
  signal data_b_in_enable_matrix_vector_convolution   : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_vector_convolution : std_logic;
  signal data_j_enable_matrix_vector_convolution : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_matrix_vector_convolution : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_a_i_in_matrix_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_matrix_vector_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_in_matrix_vector_convolution   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_vector_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_vector_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_vector_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX INVERSE
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_inverse : std_logic;
  signal ready_matrix_inverse : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_inverse : std_logic;
  signal data_in_j_enable_matrix_inverse : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_inverse : std_logic;
  signal data_j_enable_matrix_inverse : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_inverse : std_logic;
  signal data_out_j_enable_matrix_inverse : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_inverse : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_inverse : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_inverse   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_inverse  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX MULTIPLICATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_multiplication : std_logic;
  signal ready_matrix_multiplication : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_length_enable_matrix_multiplication : std_logic;
  signal data_in_i_enable_matrix_multiplication      : std_logic;
  signal data_in_j_enable_matrix_multiplication      : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_length_enable_matrix_multiplication : std_logic;
  signal data_i_enable_matrix_multiplication      : std_logic;
  signal data_j_enable_matrix_multiplication      : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_multiplication : std_logic;
  signal data_out_j_enable_matrix_multiplication : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_multiplication : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_multiplication : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_matrix_multiplication : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_multiplication   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_multiplication  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX PRODUCT
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_product : std_logic;
  signal ready_matrix_product : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_product : std_logic;
  signal data_a_in_j_enable_matrix_product : std_logic;
  signal data_b_in_i_enable_matrix_product : std_logic;
  signal data_b_in_j_enable_matrix_product : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_product : std_logic;
  signal data_j_enable_matrix_product : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_product : std_logic;
  signal data_out_j_enable_matrix_product : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_a_i_in_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_i_in_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_j_in_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_product    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX VECTOR PRODUCT
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_vector_product : std_logic;
  signal ready_matrix_vector_product : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_matrix_vector_product : std_logic;
  signal data_a_in_j_enable_matrix_vector_product : std_logic;
  signal data_b_in_enable_matrix_vector_product   : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_vector_product : std_logic;
  signal data_j_enable_matrix_vector_product : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_matrix_vector_product : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_a_i_in_matrix_vector_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_matrix_vector_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_in_matrix_vector_product   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_matrix_vector_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_matrix_vector_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_vector_product    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX SUMMATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_summation : std_logic;
  signal ready_matrix_summation : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_length_enable_matrix_summation : std_logic;
  signal data_in_i_enable_matrix_summation      : std_logic;
  signal data_in_j_enable_matrix_summation      : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_length_enable_matrix_summation : std_logic;
  signal data_i_enable_matrix_summation      : std_logic;
  signal data_j_enable_matrix_summation      : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_summation : std_logic;
  signal data_out_j_enable_matrix_summation : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_summation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_summation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_matrix_summation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_summation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_summation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX TRANSPOSE
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_transpose : std_logic;
  signal ready_matrix_transpose : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_transpose : std_logic;
  signal data_in_j_enable_matrix_transpose : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_transpose : std_logic;
  signal data_j_enable_matrix_transpose : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_transpose : std_logic;
  signal data_out_j_enable_matrix_transpose : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_transpose : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_transpose : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_transpose   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_transpose  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR CONVOLUTION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_convolution : std_logic;
  signal ready_tensor_convolution : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_convolution : std_logic;
  signal data_a_in_j_enable_tensor_convolution : std_logic;
  signal data_a_in_k_enable_tensor_convolution : std_logic;
  signal data_b_in_i_enable_tensor_convolution : std_logic;
  signal data_b_in_j_enable_tensor_convolution : std_logic;
  signal data_b_in_k_enable_tensor_convolution : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_convolution : std_logic;
  signal data_j_enable_tensor_convolution : std_logic;
  signal data_k_enable_tensor_convolution : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_convolution : std_logic;
  signal data_out_j_enable_tensor_convolution : std_logic;
  signal data_out_k_enable_tensor_convolution : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_a_i_in_tensor_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_tensor_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_k_in_tensor_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_i_in_tensor_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_j_in_tensor_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_k_in_tensor_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR MATRIX CONVOLUTION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_matrix_convolution : std_logic;
  signal ready_tensor_matrix_convolution : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_matrix_convolution : std_logic;
  signal data_a_in_j_enable_tensor_matrix_convolution : std_logic;
  signal data_a_in_k_enable_tensor_matrix_convolution : std_logic;
  signal data_b_in_i_enable_tensor_matrix_convolution : std_logic;
  signal data_b_in_j_enable_tensor_matrix_convolution : std_logic;
  signal data_b_in_k_enable_tensor_matrix_convolution : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_matrix_convolution : std_logic;
  signal data_j_enable_tensor_matrix_convolution : std_logic;
  signal data_k_enable_tensor_matrix_convolution : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_matrix_convolution : std_logic;
  signal data_out_j_enable_tensor_matrix_convolution : std_logic;
  signal data_out_k_enable_tensor_matrix_convolution : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_a_i_in_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_k_in_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_i_in_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_j_in_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_k_in_tensor_matrix_convolution : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_matrix_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_matrix_convolution   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_matrix_convolution    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR INVERSE
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_inverse : std_logic;
  signal ready_tensor_inverse : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_tensor_inverse : std_logic;
  signal data_in_j_enable_tensor_inverse : std_logic;
  signal data_in_k_enable_tensor_inverse : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_inverse : std_logic;
  signal data_j_enable_tensor_inverse : std_logic;
  signal data_k_enable_tensor_inverse : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_inverse : std_logic;
  signal data_out_j_enable_tensor_inverse : std_logic;
  signal data_out_k_enable_tensor_inverse : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_inverse : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_inverse : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_inverse : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_tensor_inverse   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_inverse  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR PRODUCT
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_product : std_logic;
  signal ready_tensor_product : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_product : std_logic;
  signal data_a_in_j_enable_tensor_product : std_logic;
  signal data_a_in_k_enable_tensor_product : std_logic;
  signal data_b_in_i_enable_tensor_product : std_logic;
  signal data_b_in_j_enable_tensor_product : std_logic;
  signal data_b_in_k_enable_tensor_product : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_product : std_logic;
  signal data_j_enable_tensor_product : std_logic;
  signal data_k_enable_tensor_product : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_product : std_logic;
  signal data_out_j_enable_tensor_product : std_logic;
  signal data_out_k_enable_tensor_product : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_a_i_in_tensor_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_tensor_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_k_in_tensor_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_i_in_tensor_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_j_in_tensor_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_k_in_tensor_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_product    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR MATRIX PRODUCT
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_matrix_product : std_logic;
  signal ready_tensor_matrix_product : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_a_in_i_enable_tensor_matrix_product : std_logic;
  signal data_a_in_j_enable_tensor_matrix_product : std_logic;
  signal data_a_in_k_enable_tensor_matrix_product : std_logic;
  signal data_b_in_i_enable_tensor_matrix_product : std_logic;
  signal data_b_in_j_enable_tensor_matrix_product : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_matrix_product : std_logic;
  signal data_j_enable_tensor_matrix_product : std_logic;
  signal data_k_enable_tensor_matrix_product : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_matrix_product : std_logic;
  signal data_out_j_enable_tensor_matrix_product : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_a_i_in_tensor_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_j_in_tensor_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_a_k_in_tensor_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_i_in_tensor_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_b_j_in_tensor_matrix_product : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_a_in_tensor_matrix_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_tensor_matrix_product   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_matrix_product    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR TRANSPOSE
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_transpose : std_logic;
  signal ready_tensor_transpose : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_tensor_transpose : std_logic;
  signal data_in_j_enable_tensor_transpose : std_logic;
  signal data_in_k_enable_tensor_transpose : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_transpose : std_logic;
  signal data_j_enable_tensor_transpose : std_logic;
  signal data_k_enable_tensor_transpose : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_transpose : std_logic;
  signal data_out_j_enable_tensor_transpose : std_logic;
  signal data_out_k_enable_tensor_transpose : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_transpose : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_transpose : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_transpose : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_tensor_transpose   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_transpose  : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Drive the algebra cases through the shared test signals.
  u_algebra_stimulus : accelerator_algebra_stimulus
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

      -- DOT PRODUCT
      -- CONTROL
      dot_product_start => start_dot_product,
      dot_product_ready => ready_dot_product,

      dot_product_data_a_in_enable => data_a_in_enable_dot_product,
      dot_product_data_b_in_enable => data_b_in_enable_dot_product,

      dot_product_data_out_enable => data_out_enable_dot_product,

      -- DATA
      dot_product_length_in => length_in_dot_product,
      dot_product_data_a_in => data_a_in_dot_product,
      dot_product_data_b_in => data_b_in_dot_product,
      dot_product_data_out  => data_out_dot_product,

      -- VECTOR CONVOLUTION
      -- CONTROL
      vector_convolution_start => start_vector_convolution,
      vector_convolution_ready => ready_vector_convolution,

      vector_convolution_data_a_in_enable => data_a_in_enable_vector_convolution,
      vector_convolution_data_b_in_enable => data_b_in_enable_vector_convolution,

      vector_convolution_data_enable => data_enable_vector_convolution,

      vector_convolution_data_out_enable => data_out_enable_vector_convolution,

      -- DATA
      vector_convolution_length_in => length_in_vector_convolution,
      vector_convolution_data_a_in => data_a_in_vector_convolution,
      vector_convolution_data_b_in => data_b_in_vector_convolution,
      vector_convolution_data_out  => data_out_vector_convolution,

      -- VECTOR COSINE_SIMILARITY
      -- CONTROL
      vector_cosine_similarity_start => start_vector_cosine_similarity,
      vector_cosine_similarity_ready => ready_vector_cosine_similarity,

      vector_cosine_similarity_data_a_in_enable => data_a_in_enable_vector_cosine_similarity,
      vector_cosine_similarity_data_b_in_enable => data_b_in_enable_vector_cosine_similarity,

      vector_cosine_similarity_data_out_enable => data_out_enable_vector_cosine_similarity,

      -- DATA
      vector_cosine_similarity_length_in => length_in_vector_cosine_similarity,
      vector_cosine_similarity_data_a_in => data_a_in_vector_cosine_similarity,
      vector_cosine_similarity_data_b_in => data_b_in_vector_cosine_similarity,
      vector_cosine_similarity_data_out  => data_out_vector_cosine_similarity,

      -- VECTOR MULTIPLICATION
      -- CONTROL
      vector_multiplication_start => start_vector_multiplication,
      vector_multiplication_ready => ready_vector_multiplication,

      vector_multiplication_data_in_length_enable => data_in_length_enable_vector_multiplication,
      vector_multiplication_data_in_enable        => data_in_enable_vector_multiplication,

      vector_multiplication_data_length_enable => data_length_enable_vector_multiplication,
      vector_multiplication_data_enable        => data_enable_vector_multiplication,

      vector_multiplication_data_out_enable => data_out_enable_vector_multiplication,

      -- DATA
      vector_multiplication_size_in   => size_in_vector_multiplication,
      vector_multiplication_length_in => length_in_vector_multiplication,
      vector_multiplication_data_in   => data_in_vector_multiplication,
      vector_multiplication_data_out  => data_out_vector_multiplication,

      -- VECTOR SUMMATION
      -- CONTROL
      vector_summation_start => start_vector_summation,
      vector_summation_ready => ready_vector_summation,

      vector_summation_data_in_length_enable => data_in_length_enable_vector_summation,
      vector_summation_data_in_enable        => data_in_enable_vector_summation,

      vector_summation_data_length_enable => data_length_enable_vector_summation,
      vector_summation_data_enable        => data_enable_vector_summation,

      vector_summation_data_out_enable => data_out_enable_vector_summation,

      -- DATA
      vector_summation_size_in   => size_in_vector_summation,
      vector_summation_length_in => length_in_vector_summation,
      vector_summation_data_in   => data_in_vector_summation,
      vector_summation_data_out  => data_out_vector_summation,

      -- VECTOR MODULE
      -- CONTROL
      vector_module_start => start_vector_module,
      vector_module_ready => ready_vector_module,

      vector_module_data_in_enable => data_in_enable_vector_module,

      vector_module_data_enable => data_enable_vector_module,

      vector_module_data_out_enable => data_out_enable_vector_module,

      -- DATA
      vector_module_length_in => length_in_vector_module,
      vector_module_data_in   => data_in_vector_module,
      vector_module_data_out  => data_out_vector_module,

      -- MATRIX CONVOLUTION
      -- CONTROL
      matrix_convolution_start => start_matrix_convolution,
      matrix_convolution_ready => ready_matrix_convolution,

      matrix_convolution_data_a_in_i_enable => data_a_in_i_enable_matrix_convolution,
      matrix_convolution_data_a_in_j_enable => data_a_in_j_enable_matrix_convolution,
      matrix_convolution_data_b_in_i_enable => data_b_in_i_enable_matrix_convolution,
      matrix_convolution_data_b_in_j_enable => data_b_in_j_enable_matrix_convolution,

      matrix_convolution_data_i_enable => data_i_enable_matrix_convolution,
      matrix_convolution_data_j_enable => data_j_enable_matrix_convolution,

      matrix_convolution_data_out_i_enable => data_out_i_enable_matrix_convolution,
      matrix_convolution_data_out_j_enable => data_out_j_enable_matrix_convolution,

      -- DATA
      matrix_convolution_size_a_i_in => size_a_i_in_matrix_convolution,
      matrix_convolution_size_a_j_in => size_a_j_in_matrix_convolution,
      matrix_convolution_size_b_i_in => size_b_i_in_matrix_convolution,
      matrix_convolution_size_b_j_in => size_b_j_in_matrix_convolution,
      matrix_convolution_data_a_in   => data_a_in_matrix_convolution,
      matrix_convolution_data_b_in   => data_b_in_matrix_convolution,
      matrix_convolution_data_out    => data_out_matrix_convolution,

      -- MATRIX VECTOR CONVOLUTION
      -- CONTROL
      matrix_vector_convolution_start => start_matrix_vector_convolution,
      matrix_vector_convolution_ready => ready_matrix_vector_convolution,

      matrix_vector_convolution_data_a_in_i_enable => data_a_in_i_enable_matrix_vector_convolution,
      matrix_vector_convolution_data_a_in_j_enable => data_a_in_j_enable_matrix_vector_convolution,
      matrix_vector_convolution_data_b_in_enable   => data_b_in_enable_matrix_vector_convolution,

      matrix_vector_convolution_data_i_enable => data_i_enable_matrix_vector_convolution,
      matrix_vector_convolution_data_j_enable => data_j_enable_matrix_vector_convolution,

      matrix_vector_convolution_data_out_enable => data_out_enable_matrix_vector_convolution,

      -- DATA
      matrix_vector_convolution_size_a_i_in => size_a_i_in_matrix_vector_convolution,
      matrix_vector_convolution_size_a_j_in => size_a_j_in_matrix_vector_convolution,
      matrix_vector_convolution_size_b_in   => size_b_in_matrix_vector_convolution,
      matrix_vector_convolution_data_a_in   => data_a_in_matrix_vector_convolution,
      matrix_vector_convolution_data_b_in   => data_b_in_matrix_vector_convolution,
      matrix_vector_convolution_data_out    => data_out_matrix_vector_convolution,

      -- MATRIX INVERSE
      -- CONTROL
      matrix_inverse_start => start_matrix_inverse,
      matrix_inverse_ready => ready_matrix_inverse,

      matrix_inverse_data_in_i_enable => data_in_i_enable_matrix_inverse,
      matrix_inverse_data_in_j_enable => data_in_j_enable_matrix_inverse,

      matrix_inverse_data_i_enable => data_i_enable_matrix_inverse,
      matrix_inverse_data_j_enable => data_j_enable_matrix_inverse,

      matrix_inverse_data_out_i_enable => data_out_i_enable_matrix_inverse,
      matrix_inverse_data_out_j_enable => data_out_j_enable_matrix_inverse,

      -- DATA
      matrix_inverse_size_i_in => size_i_in_matrix_inverse,
      matrix_inverse_size_j_in => size_j_in_matrix_inverse,
      matrix_inverse_data_in   => data_in_matrix_inverse,
      matrix_inverse_data_out  => data_out_matrix_inverse,

      -- MATRIX MULTIPLICATION
      -- CONTROL
      matrix_multiplication_start => start_matrix_multiplication,
      matrix_multiplication_ready => ready_matrix_multiplication,

      matrix_multiplication_data_in_length_enable => data_in_length_enable_matrix_multiplication,
      matrix_multiplication_data_in_i_enable      => data_in_i_enable_matrix_multiplication,
      matrix_multiplication_data_in_j_enable      => data_in_j_enable_matrix_multiplication,

      matrix_multiplication_data_length_enable => data_length_enable_matrix_multiplication,
      matrix_multiplication_data_i_enable      => data_i_enable_matrix_multiplication,
      matrix_multiplication_data_j_enable      => data_j_enable_matrix_multiplication,

      matrix_multiplication_data_out_i_enable => data_out_i_enable_matrix_multiplication,
      matrix_multiplication_data_out_j_enable => data_out_j_enable_matrix_multiplication,

      -- DATA
      matrix_multiplication_size_i_in => size_i_in_matrix_multiplication,
      matrix_multiplication_size_j_in => size_j_in_matrix_multiplication,
      matrix_multiplication_length_in => length_in_matrix_multiplication,
      matrix_multiplication_data_in   => data_in_matrix_multiplication,
      matrix_multiplication_data_out  => data_out_matrix_multiplication,

      -- MATRIX PRODUCT
      -- CONTROL
      matrix_product_start => start_matrix_product,
      matrix_product_ready => ready_matrix_product,

      matrix_product_data_a_in_i_enable => data_a_in_i_enable_matrix_product,
      matrix_product_data_a_in_j_enable => data_a_in_j_enable_matrix_product,
      matrix_product_data_b_in_i_enable => data_b_in_i_enable_matrix_product,
      matrix_product_data_b_in_j_enable => data_b_in_j_enable_matrix_product,

      matrix_product_data_i_enable => data_i_enable_matrix_product,
      matrix_product_data_j_enable => data_j_enable_matrix_product,

      matrix_product_data_out_i_enable => data_out_i_enable_matrix_product,
      matrix_product_data_out_j_enable => data_out_j_enable_matrix_product,

      -- DATA
      matrix_product_size_a_i_in => size_a_i_in_matrix_product,
      matrix_product_size_a_j_in => size_a_j_in_matrix_product,
      matrix_product_size_b_i_in => size_b_i_in_matrix_product,
      matrix_product_size_b_j_in => size_b_j_in_matrix_product,
      matrix_product_data_a_in   => data_a_in_matrix_product,
      matrix_product_data_b_in   => data_b_in_matrix_product,
      matrix_product_data_out    => data_out_matrix_product,

      -- MATRIX VECTOR PRODUCT
      -- CONTROL
      matrix_vector_product_start => start_matrix_vector_product,
      matrix_vector_product_ready => ready_matrix_vector_product,

      matrix_vector_product_data_a_in_i_enable => data_a_in_i_enable_matrix_vector_product,
      matrix_vector_product_data_a_in_j_enable => data_a_in_j_enable_matrix_vector_product,
      matrix_vector_product_data_b_in_enable   => data_b_in_enable_matrix_vector_product,

      matrix_vector_product_data_i_enable => data_i_enable_matrix_vector_product,
      matrix_vector_product_data_j_enable => data_j_enable_matrix_vector_product,

      matrix_vector_product_data_out_enable => data_out_enable_matrix_vector_product,

      -- DATA
      matrix_vector_product_size_a_i_in => size_a_i_in_matrix_vector_product,
      matrix_vector_product_size_a_j_in => size_a_j_in_matrix_vector_product,
      matrix_vector_product_size_b_in   => size_b_in_matrix_vector_product,
      matrix_vector_product_data_a_in   => data_a_in_matrix_vector_product,
      matrix_vector_product_data_b_in   => data_b_in_matrix_vector_product,
      matrix_vector_product_data_out    => data_out_matrix_vector_product,

      -- MATRIX SUMMATION
      -- CONTROL
      matrix_summation_start => start_matrix_summation,
      matrix_summation_ready => ready_matrix_summation,

      matrix_summation_data_in_length_enable => data_in_length_enable_matrix_summation,
      matrix_summation_data_in_i_enable      => data_in_i_enable_matrix_summation,
      matrix_summation_data_in_j_enable      => data_in_j_enable_matrix_summation,

      matrix_summation_data_length_enable => data_length_enable_matrix_summation,
      matrix_summation_data_i_enable      => data_i_enable_matrix_summation,
      matrix_summation_data_j_enable      => data_j_enable_matrix_summation,

      matrix_summation_data_out_i_enable => data_out_i_enable_matrix_summation,
      matrix_summation_data_out_j_enable => data_out_j_enable_matrix_summation,

      -- DATA
      matrix_summation_size_i_in => size_i_in_matrix_summation,
      matrix_summation_size_j_in => size_j_in_matrix_summation,
      matrix_summation_length_in => length_in_matrix_summation,
      matrix_summation_data_in   => data_in_matrix_summation,
      matrix_summation_data_out  => data_out_matrix_summation,

      -- MATRIX TRANSPOSE
      -- CONTROL
      matrix_transpose_start => start_matrix_transpose,
      matrix_transpose_ready => ready_matrix_transpose,

      matrix_transpose_data_in_i_enable => data_in_i_enable_matrix_transpose,
      matrix_transpose_data_in_j_enable => data_in_j_enable_matrix_transpose,

      matrix_transpose_data_i_enable => data_i_enable_matrix_transpose,
      matrix_transpose_data_j_enable => data_j_enable_matrix_transpose,

      matrix_transpose_data_out_i_enable => data_out_i_enable_matrix_transpose,
      matrix_transpose_data_out_j_enable => data_out_j_enable_matrix_transpose,

      -- DATA
      matrix_transpose_size_i_in => size_i_in_matrix_transpose,
      matrix_transpose_size_j_in => size_j_in_matrix_transpose,
      matrix_transpose_data_in   => data_in_matrix_transpose,
      matrix_transpose_data_out  => data_out_matrix_transpose,

      -- TENSOR CONVOLUTION
      -- CONTROL
      tensor_convolution_start => start_tensor_convolution,
      tensor_convolution_ready => ready_tensor_convolution,

      tensor_convolution_data_a_in_i_enable => data_a_in_i_enable_tensor_convolution,
      tensor_convolution_data_a_in_j_enable => data_a_in_j_enable_tensor_convolution,
      tensor_convolution_data_a_in_k_enable => data_a_in_k_enable_tensor_convolution,
      tensor_convolution_data_b_in_i_enable => data_b_in_i_enable_tensor_convolution,
      tensor_convolution_data_b_in_j_enable => data_b_in_j_enable_tensor_convolution,
      tensor_convolution_data_b_in_k_enable => data_b_in_k_enable_tensor_convolution,

      tensor_convolution_data_i_enable => data_i_enable_tensor_convolution,
      tensor_convolution_data_j_enable => data_j_enable_tensor_convolution,
      tensor_convolution_data_k_enable => data_k_enable_tensor_convolution,

      tensor_convolution_data_out_i_enable => data_out_i_enable_tensor_convolution,
      tensor_convolution_data_out_j_enable => data_out_j_enable_tensor_convolution,
      tensor_convolution_data_out_k_enable => data_out_k_enable_tensor_convolution,

      -- DATA
      tensor_convolution_size_a_i_in => size_a_i_in_tensor_convolution,
      tensor_convolution_size_a_j_in => size_a_j_in_tensor_convolution,
      tensor_convolution_size_a_k_in => size_a_k_in_tensor_convolution,
      tensor_convolution_size_b_i_in => size_b_i_in_tensor_convolution,
      tensor_convolution_size_b_j_in => size_b_j_in_tensor_convolution,
      tensor_convolution_size_b_k_in => size_b_k_in_tensor_convolution,
      tensor_convolution_data_a_in   => data_a_in_tensor_convolution,
      tensor_convolution_data_b_in   => data_b_in_tensor_convolution,
      tensor_convolution_data_out    => data_out_tensor_convolution,

      -- TENSOR MATRIX CONVOLUTION
      -- CONTROL
      tensor_matrix_convolution_start => start_tensor_matrix_convolution,
      tensor_matrix_convolution_ready => ready_tensor_matrix_convolution,

      tensor_matrix_convolution_data_a_in_i_enable => data_a_in_i_enable_tensor_matrix_convolution,
      tensor_matrix_convolution_data_a_in_j_enable => data_a_in_j_enable_tensor_matrix_convolution,
      tensor_matrix_convolution_data_a_in_k_enable => data_a_in_k_enable_tensor_matrix_convolution,
      tensor_matrix_convolution_data_b_in_i_enable => data_b_in_i_enable_tensor_matrix_convolution,
      tensor_matrix_convolution_data_b_in_j_enable => data_b_in_j_enable_tensor_matrix_convolution,

      tensor_matrix_convolution_data_i_enable => data_i_enable_tensor_matrix_convolution,
      tensor_matrix_convolution_data_j_enable => data_j_enable_tensor_matrix_convolution,
      tensor_matrix_convolution_data_k_enable => data_k_enable_tensor_matrix_convolution,

      tensor_matrix_convolution_data_out_i_enable => data_out_i_enable_tensor_matrix_convolution,
      tensor_matrix_convolution_data_out_j_enable => data_out_j_enable_tensor_matrix_convolution,

      -- DATA
      tensor_matrix_convolution_size_a_i_in => size_a_i_in_tensor_matrix_convolution,
      tensor_matrix_convolution_size_a_j_in => size_a_j_in_tensor_matrix_convolution,
      tensor_matrix_convolution_size_a_k_in => size_a_k_in_tensor_matrix_convolution,
      tensor_matrix_convolution_size_b_i_in => size_b_i_in_tensor_matrix_convolution,
      tensor_matrix_convolution_size_b_j_in => size_b_j_in_tensor_matrix_convolution,
      tensor_matrix_convolution_data_a_in   => data_a_in_tensor_matrix_convolution,
      tensor_matrix_convolution_data_b_in   => data_b_in_tensor_matrix_convolution,
      tensor_matrix_convolution_data_out    => data_out_tensor_matrix_convolution,

      -- TENSOR INVERSE
      -- CONTROL
      tensor_inverse_start => start_tensor_inverse,
      tensor_inverse_ready => ready_tensor_inverse,

      tensor_inverse_data_in_i_enable => data_in_i_enable_tensor_inverse,
      tensor_inverse_data_in_j_enable => data_in_j_enable_tensor_inverse,
      tensor_inverse_data_in_k_enable => data_in_k_enable_tensor_inverse,

      tensor_inverse_data_i_enable => data_i_enable_tensor_inverse,
      tensor_inverse_data_j_enable => data_j_enable_tensor_inverse,
      tensor_inverse_data_k_enable => data_k_enable_tensor_inverse,

      tensor_inverse_data_out_i_enable => data_out_i_enable_tensor_inverse,
      tensor_inverse_data_out_j_enable => data_out_j_enable_tensor_inverse,
      tensor_inverse_data_out_k_enable => data_out_k_enable_tensor_inverse,

      -- DATA
      tensor_inverse_size_i_in => size_i_in_tensor_inverse,
      tensor_inverse_size_j_in => size_j_in_tensor_inverse,
      tensor_inverse_size_k_in => size_k_in_tensor_inverse,
      tensor_inverse_data_in   => data_in_tensor_inverse,
      tensor_inverse_data_out  => data_out_tensor_inverse,

      -- TENSOR PRODUCT
      -- CONTROL
      tensor_product_start => start_tensor_product,
      tensor_product_ready => ready_tensor_product,

      tensor_product_data_a_in_i_enable => data_a_in_i_enable_tensor_product,
      tensor_product_data_a_in_j_enable => data_a_in_j_enable_tensor_product,
      tensor_product_data_a_in_k_enable => data_a_in_k_enable_tensor_product,
      tensor_product_data_b_in_i_enable => data_b_in_i_enable_tensor_product,
      tensor_product_data_b_in_j_enable => data_b_in_j_enable_tensor_product,
      tensor_product_data_b_in_k_enable => data_b_in_k_enable_tensor_product,

      tensor_product_data_i_enable => data_i_enable_tensor_product,
      tensor_product_data_j_enable => data_j_enable_tensor_product,
      tensor_product_data_k_enable => data_k_enable_tensor_product,

      tensor_product_data_out_i_enable => data_out_i_enable_tensor_product,
      tensor_product_data_out_j_enable => data_out_j_enable_tensor_product,
      tensor_product_data_out_k_enable => data_out_k_enable_tensor_product,

      -- DATA
      tensor_product_size_a_i_in => size_a_i_in_tensor_product,
      tensor_product_size_a_j_in => size_a_j_in_tensor_product,
      tensor_product_size_a_k_in => size_a_k_in_tensor_product,
      tensor_product_size_b_i_in => size_b_i_in_tensor_product,
      tensor_product_size_b_j_in => size_b_j_in_tensor_product,
      tensor_product_size_b_k_in => size_b_k_in_tensor_product,
      tensor_product_data_a_in   => data_a_in_tensor_product,
      tensor_product_data_b_in   => data_b_in_tensor_product,
      tensor_product_data_out    => data_out_tensor_product,

      -- TENSOR MATRIX PRODUCT
      -- CONTROL
      tensor_matrix_product_start => start_tensor_matrix_product,
      tensor_matrix_product_ready => ready_tensor_matrix_product,

      tensor_matrix_product_data_a_in_i_enable => data_a_in_i_enable_tensor_matrix_product,
      tensor_matrix_product_data_a_in_j_enable => data_a_in_j_enable_tensor_matrix_product,
      tensor_matrix_product_data_a_in_k_enable => data_a_in_k_enable_tensor_matrix_product,
      tensor_matrix_product_data_b_in_i_enable => data_b_in_i_enable_tensor_matrix_product,
      tensor_matrix_product_data_b_in_j_enable => data_b_in_j_enable_tensor_matrix_product,

      tensor_matrix_product_data_i_enable => data_i_enable_tensor_matrix_product,
      tensor_matrix_product_data_j_enable => data_j_enable_tensor_matrix_product,
      tensor_matrix_product_data_k_enable => data_k_enable_tensor_matrix_product,

      tensor_matrix_product_data_out_i_enable => data_out_i_enable_tensor_matrix_product,
      tensor_matrix_product_data_out_j_enable => data_out_j_enable_tensor_matrix_product,

      -- DATA
      tensor_matrix_product_size_a_i_in => size_a_i_in_tensor_matrix_product,
      tensor_matrix_product_size_a_j_in => size_a_j_in_tensor_matrix_product,
      tensor_matrix_product_size_a_k_in => size_a_k_in_tensor_matrix_product,
      tensor_matrix_product_size_b_i_in => size_b_i_in_tensor_matrix_product,
      tensor_matrix_product_size_b_j_in => size_b_j_in_tensor_matrix_product,
      tensor_matrix_product_data_a_in   => data_a_in_tensor_matrix_product,
      tensor_matrix_product_data_b_in   => data_b_in_tensor_matrix_product,
      tensor_matrix_product_data_out    => data_out_tensor_matrix_product,

      -- TENSOR TRANSPOSE
      -- CONTROL
      tensor_transpose_start => start_tensor_transpose,
      tensor_transpose_ready => ready_tensor_transpose,

      tensor_transpose_data_in_i_enable => data_in_i_enable_tensor_transpose,
      tensor_transpose_data_in_j_enable => data_in_j_enable_tensor_transpose,
      tensor_transpose_data_in_k_enable => data_in_k_enable_tensor_transpose,

      tensor_transpose_data_i_enable => data_i_enable_tensor_transpose,
      tensor_transpose_data_j_enable => data_j_enable_tensor_transpose,
      tensor_transpose_data_k_enable => data_k_enable_tensor_transpose,

      tensor_transpose_data_out_i_enable => data_out_i_enable_tensor_transpose,
      tensor_transpose_data_out_j_enable => data_out_j_enable_tensor_transpose,
      tensor_transpose_data_out_k_enable => data_out_k_enable_tensor_transpose,

      -- DATA
      tensor_transpose_size_i_in => size_i_in_tensor_transpose,
      tensor_transpose_size_j_in => size_j_in_tensor_transpose,
      tensor_transpose_size_k_in => size_k_in_tensor_transpose,
      tensor_transpose_data_in   => data_in_tensor_transpose,
      tensor_transpose_data_out  => data_out_tensor_transpose
    );

  -- DOT PRODUCT

  gen_dot_product : if (ENABLE_ACCELERATOR_DOT_PRODUCT_TEST) generate

    -- Connect the dot product path to its stimulus and response signals.
    u_dot_product : accelerator_dot_product
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_dot_product,
        ready => ready_dot_product,

        data_a_in_enable => data_a_in_enable_dot_product,
        data_b_in_enable => data_b_in_enable_dot_product,

        data_out_enable => data_out_enable_dot_product,

        -- DATA
        length_in => length_in_dot_product,
        data_a_in => data_a_in_dot_product,
        data_b_in => data_b_in_dot_product,
        data_out  => data_out_dot_product
      );

  end generate gen_dot_product;

  -- VECTOR CONVOLUTION

  gen_vector_convolution : if (ENABLE_ACCELERATOR_VECTOR_CONVOLUTION_TEST) generate

    -- Connect the vector convolution path to its stimulus and response signals.
    u_vector_convolution : accelerator_vector_convolution
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_convolution,
        ready => ready_vector_convolution,

        data_a_in_enable => data_a_in_enable_vector_convolution,
        data_b_in_enable => data_b_in_enable_vector_convolution,

        data_enable => data_enable_vector_convolution,

        data_out_enable => data_out_enable_vector_convolution,

        -- DATA
        length_in => length_in_vector_convolution,
        data_a_in => data_a_in_vector_convolution,
        data_b_in => data_b_in_vector_convolution,
        data_out  => data_out_vector_convolution
      );

  end generate gen_vector_convolution;

  -- VECTOR COSINE_SIMILARITY

  gen_vector_cosine_similarity : if (ENABLE_ACCELERATOR_VECTOR_COSINE_SIMILARITY_TEST) generate

    -- Connect the vector cosine similarity path to its stimulus and response signals.
    u_vector_cosine_similarity : accelerator_vector_cosine_similarity
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_cosine_similarity,
        ready => ready_vector_cosine_similarity,

        data_a_in_enable => data_a_in_enable_vector_cosine_similarity,
        data_b_in_enable => data_b_in_enable_vector_cosine_similarity,

        data_out_enable => data_out_enable_vector_cosine_similarity,

        -- DATA
        length_in => length_in_vector_cosine_similarity,
        data_a_in => data_a_in_vector_cosine_similarity,
        data_b_in => data_b_in_vector_cosine_similarity,
        data_out  => data_out_vector_cosine_similarity
      );

  end generate gen_vector_cosine_similarity;

  -- VECTOR MULTIPLICATION

  gen_vector_multiplication : if (ENABLE_ACCELERATOR_VECTOR_MULTIPLICATION_TEST) generate

    -- Connect the vector multiplication path to its stimulus and response signals.
    u_vector_multiplication : accelerator_vector_multiplication
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_multiplication,
        ready => ready_vector_multiplication,

        data_in_length_enable => data_in_length_enable_vector_multiplication,
        data_in_enable        => data_in_enable_vector_multiplication,

        data_length_enable => data_length_enable_vector_multiplication,
        data_enable        => data_enable_vector_multiplication,

        data_out_enable => data_out_enable_vector_multiplication,

        -- DATA
        SIZE_IN   => size_in_vector_multiplication,
        length_in => length_in_vector_multiplication,
        data_in   => data_in_vector_multiplication,
        data_out  => data_out_vector_multiplication
      );

  end generate gen_vector_multiplication;

  -- VECTOR SUMMATION

  gen_vector_summation : if (ENABLE_ACCELERATOR_VECTOR_SUMMATION_TEST) generate

    -- Connect the vector summation path to its stimulus and response signals.
    u_vector_summation : accelerator_vector_summation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_summation,
        ready => ready_vector_summation,

        data_in_length_enable => data_in_length_enable_vector_summation,
        data_in_enable        => data_in_enable_vector_summation,

        data_length_enable => data_length_enable_vector_summation,
        data_enable        => data_enable_vector_summation,

        data_out_enable => data_out_enable_vector_summation,

        -- DATA
        SIZE_IN   => size_in_vector_summation,
        length_in => length_in_vector_summation,
        data_in   => data_in_vector_summation,
        data_out  => data_out_vector_summation
      );

  end generate gen_vector_summation;

  -- VECTOR MODULE

  gen_vector_module : if (ENABLE_ACCELERATOR_VECTOR_MODULE_TEST) generate

    -- Connect the vector module path to its stimulus and response signals.
    u_vector_module : accelerator_vector_module
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_module,
        ready => ready_vector_module,

        data_in_enable => data_in_enable_vector_module,

        data_enable => data_enable_vector_module,

        data_out_enable => data_out_enable_vector_module,

        -- DATA
        length_in => length_in_vector_module,
        data_in   => data_in_vector_module,
        data_out  => data_out_vector_module
      );

  end generate gen_vector_module;

  -- MATRIX CONVOLUTION

  gen_matrix_convolution : if (ENABLE_ACCELERATOR_MATRIX_CONVOLUTION_TEST) generate

    -- Connect the matrix convolution path to its stimulus and response signals.
    u_matrix_convolution : accelerator_matrix_convolution
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_convolution,
        ready => ready_matrix_convolution,

        data_a_in_i_enable => data_a_in_i_enable_matrix_convolution,
        data_a_in_j_enable => data_a_in_j_enable_matrix_convolution,
        data_b_in_i_enable => data_b_in_i_enable_matrix_convolution,
        data_b_in_j_enable => data_b_in_j_enable_matrix_convolution,

        data_i_enable => data_i_enable_matrix_convolution,
        data_j_enable => data_j_enable_matrix_convolution,

        data_out_i_enable => data_out_i_enable_matrix_convolution,
        data_out_j_enable => data_out_j_enable_matrix_convolution,

        -- DATA
        SIZE_A_I_IN => size_a_i_in_matrix_convolution,
        SIZE_A_J_IN => size_a_j_in_matrix_convolution,
        SIZE_B_I_IN => size_b_i_in_matrix_convolution,
        SIZE_B_J_IN => size_b_j_in_matrix_convolution,
        data_a_in   => data_a_in_matrix_convolution,
        data_b_in   => data_b_in_matrix_convolution,
        data_out    => data_out_matrix_convolution
      );

  end generate gen_matrix_convolution;

  -- MATRIX VECTOR CONVOLUTION

  gen_matrix_vector_convolution : if (ENABLE_ACCELERATOR_MATRIX_VECTOR_CONVOLUTION_TEST) generate

    -- Connect the matrix vector convolution path to its stimulus and response signals.
    u_matrix_vector_convolution : accelerator_matrix_vector_convolution
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_vector_convolution,
        ready => ready_matrix_vector_convolution,

        data_a_in_i_enable => data_a_in_i_enable_matrix_vector_convolution,
        data_a_in_j_enable => data_a_in_j_enable_matrix_vector_convolution,
        data_b_in_enable   => data_b_in_enable_matrix_vector_convolution,

        data_i_enable => data_i_enable_matrix_vector_convolution,
        data_j_enable => data_j_enable_matrix_vector_convolution,

        data_out_enable => data_out_enable_matrix_vector_convolution,

        -- DATA
        SIZE_A_I_IN => size_a_i_in_matrix_vector_convolution,
        SIZE_A_J_IN => size_a_j_in_matrix_vector_convolution,
        SIZE_B_IN   => size_b_in_matrix_vector_convolution,
        data_a_in   => data_a_in_matrix_vector_convolution,
        data_b_in   => data_b_in_matrix_vector_convolution,
        data_out    => data_out_matrix_vector_convolution
      );

  end generate gen_matrix_vector_convolution;

  -- MATRIX INVERSE

  gen_matrix_inverse : if (ENABLE_ACCELERATOR_MATRIX_INVERSE_TEST) generate

    -- Connect the matrix inverse path to its stimulus and response signals.
    u_matrix_inverse : accelerator_matrix_inverse
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_inverse,
        ready => ready_matrix_inverse,

        data_in_i_enable => data_in_i_enable_matrix_inverse,
        data_in_j_enable => data_in_j_enable_matrix_inverse,

        data_i_enable => data_i_enable_matrix_inverse,
        data_j_enable => data_j_enable_matrix_inverse,

        data_out_i_enable => data_out_i_enable_matrix_inverse,
        data_out_j_enable => data_out_j_enable_matrix_inverse,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_inverse,
        SIZE_J_IN => size_j_in_matrix_inverse,
        data_in   => data_in_matrix_inverse,
        data_out  => data_out_matrix_inverse
      );

  end generate gen_matrix_inverse;

  -- MATRIX MULTIPLICATION

  gen_matrix_multiplication : if (ENABLE_ACCELERATOR_MATRIX_MULTIPLICATION_TEST) generate

    -- Connect the matrix multiplication path to its stimulus and response signals.
    u_matrix_multiplication : accelerator_matrix_multiplication
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_multiplication,
        ready => ready_matrix_multiplication,

        data_in_length_enable => data_in_length_enable_matrix_multiplication,
        data_in_i_enable      => data_in_i_enable_matrix_multiplication,
        data_in_j_enable      => data_in_j_enable_matrix_multiplication,

        data_length_enable => data_length_enable_matrix_multiplication,
        data_i_enable      => data_i_enable_matrix_multiplication,
        data_j_enable      => data_j_enable_matrix_multiplication,

        data_out_i_enable => data_out_i_enable_matrix_multiplication,
        data_out_j_enable => data_out_j_enable_matrix_multiplication,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_multiplication,
        SIZE_J_IN => size_j_in_matrix_multiplication,
        length_in => length_in_matrix_multiplication,
        data_in   => data_in_matrix_multiplication,
        data_out  => data_out_matrix_multiplication
      );

  end generate gen_matrix_multiplication;

  -- MATRIX PRODUCT

  gen_matrix_product : if (ENABLE_ACCELERATOR_MATRIX_PRODUCT_TEST) generate

    -- Connect the matrix product path to its stimulus and response signals.
    u_matrix_product : accelerator_matrix_product
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_product,
        ready => ready_matrix_product,

        data_a_in_i_enable => data_a_in_i_enable_matrix_product,
        data_a_in_j_enable => data_a_in_j_enable_matrix_product,
        data_b_in_i_enable => data_b_in_i_enable_matrix_product,
        data_b_in_j_enable => data_b_in_j_enable_matrix_product,

        data_i_enable => data_i_enable_matrix_product,
        data_j_enable => data_j_enable_matrix_product,

        data_out_i_enable => data_out_i_enable_matrix_product,
        data_out_j_enable => data_out_j_enable_matrix_product,

        -- DATA
        SIZE_A_I_IN => size_a_i_in_matrix_product,
        SIZE_A_J_IN => size_a_j_in_matrix_product,
        SIZE_B_I_IN => size_b_i_in_matrix_product,
        SIZE_B_J_IN => size_b_j_in_matrix_product,
        data_a_in   => data_a_in_matrix_product,
        data_b_in   => data_b_in_matrix_product,
        data_out    => data_out_matrix_product
      );

  end generate gen_matrix_product;

  -- MATRIX VECTOR PRODUCT

  gen_matrix_vector_product : if (ENABLE_ACCELERATOR_MATRIX_VECTOR_PRODUCT_TEST) generate

    -- Connect the matrix vector product path to its stimulus and response signals.
    u_matrix_vector_product : accelerator_matrix_vector_product
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_vector_product,
        ready => ready_matrix_vector_product,

        data_a_in_i_enable => data_a_in_i_enable_matrix_vector_product,
        data_a_in_j_enable => data_a_in_j_enable_matrix_vector_product,
        data_b_in_enable   => data_b_in_enable_matrix_vector_product,

        data_i_enable => data_i_enable_matrix_vector_product,
        data_j_enable => data_j_enable_matrix_vector_product,

        data_out_enable => data_out_enable_matrix_vector_product,

        -- DATA
        SIZE_A_I_IN => size_a_i_in_matrix_vector_product,
        SIZE_A_J_IN => size_a_j_in_matrix_vector_product,
        SIZE_B_IN   => size_b_in_matrix_vector_product,
        data_a_in   => data_a_in_matrix_vector_product,
        data_b_in   => data_b_in_matrix_vector_product,
        data_out    => data_out_matrix_vector_product
      );

  end generate gen_matrix_vector_product;

  -- MATRIX SUMMATION

  gen_matrix_summation : if (ENABLE_ACCELERATOR_MATRIX_SUMMATION_TEST) generate

    -- Connect the matrix summation path to its stimulus and response signals.
    u_matrix_summation : accelerator_matrix_summation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_summation,
        ready => ready_matrix_summation,

        data_in_length_enable => data_in_length_enable_matrix_summation,
        data_in_i_enable      => data_in_i_enable_matrix_summation,
        data_in_j_enable      => data_in_j_enable_matrix_summation,

        data_length_enable => data_length_enable_matrix_summation,
        data_i_enable      => data_i_enable_matrix_summation,
        data_j_enable      => data_j_enable_matrix_summation,

        data_out_i_enable => data_out_i_enable_matrix_summation,
        data_out_j_enable => data_out_j_enable_matrix_summation,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_summation,
        SIZE_J_IN => size_j_in_matrix_summation,
        length_in => length_in_matrix_summation,
        data_in   => data_in_matrix_summation,
        data_out  => data_out_matrix_summation
      );

  end generate gen_matrix_summation;

  -- MATRIX TRANSPOSE

  gen_matrix_transpose : if (ENABLE_ACCELERATOR_MATRIX_TRANSPOSE_TEST) generate

    -- Connect the matrix transpose path to its stimulus and response signals.
    u_matrix_transpose : accelerator_matrix_transpose
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_transpose,
        ready => ready_matrix_transpose,

        data_in_i_enable => data_in_i_enable_matrix_transpose,
        data_in_j_enable => data_in_j_enable_matrix_transpose,

        data_i_enable => data_i_enable_matrix_transpose,
        data_j_enable => data_j_enable_matrix_transpose,

        data_out_i_enable => data_out_i_enable_matrix_transpose,
        data_out_j_enable => data_out_j_enable_matrix_transpose,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_transpose,
        SIZE_J_IN => size_j_in_matrix_transpose,
        data_in   => data_in_matrix_transpose,
        data_out  => data_out_matrix_transpose
      );

  end generate gen_matrix_transpose;

  -- TENSOR CONVOLUTION

  gen_tensor_convolution : if (ENABLE_ACCELERATOR_TENSOR_CONVOLUTION_TEST) generate

    -- Connect the tensor convolution path to its stimulus and response signals.
    u_tensor_convolution : accelerator_tensor_convolution
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_convolution,
        ready => ready_tensor_convolution,

        data_a_in_i_enable => data_a_in_i_enable_tensor_convolution,
        data_a_in_j_enable => data_a_in_j_enable_tensor_convolution,
        data_a_in_k_enable => data_a_in_k_enable_tensor_convolution,
        data_b_in_i_enable => data_b_in_i_enable_tensor_convolution,
        data_b_in_j_enable => data_b_in_j_enable_tensor_convolution,
        data_b_in_k_enable => data_b_in_k_enable_tensor_convolution,

        data_i_enable => data_i_enable_tensor_convolution,
        data_j_enable => data_j_enable_tensor_convolution,
        data_k_enable => data_k_enable_tensor_convolution,

        data_out_i_enable => data_out_i_enable_tensor_convolution,
        data_out_j_enable => data_out_j_enable_tensor_convolution,
        data_out_k_enable => data_out_k_enable_tensor_convolution,

        -- DATA
        SIZE_A_I_IN => size_a_i_in_tensor_convolution,
        SIZE_A_J_IN => size_a_j_in_tensor_convolution,
        SIZE_A_K_IN => size_a_k_in_tensor_convolution,
        SIZE_B_I_IN => size_b_i_in_tensor_convolution,
        SIZE_B_J_IN => size_b_j_in_tensor_convolution,
        SIZE_B_K_IN => size_b_k_in_tensor_convolution,
        data_a_in   => data_a_in_tensor_convolution,
        data_b_in   => data_b_in_tensor_convolution,
        data_out    => data_out_tensor_convolution
      );

  end generate gen_tensor_convolution;

  -- TENSOR MATRIX CONVOLUTION

  gen_tensor_matrix_convolution : if (ENABLE_ACCELERATOR_TENSOR_MATRIX_CONVOLUTION_TEST) generate

    -- Connect the tensor matrix convolution path to its stimulus and response signals.
    u_tensor_matrix_convolution : accelerator_tensor_matrix_convolution
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_matrix_convolution,
        ready => ready_tensor_matrix_convolution,

        data_a_in_i_enable => data_a_in_i_enable_tensor_matrix_convolution,
        data_a_in_j_enable => data_a_in_j_enable_tensor_matrix_convolution,
        data_a_in_k_enable => data_a_in_k_enable_tensor_matrix_convolution,
        data_b_in_i_enable => data_b_in_i_enable_tensor_matrix_convolution,
        data_b_in_j_enable => data_b_in_j_enable_tensor_matrix_convolution,

        data_i_enable => data_i_enable_tensor_matrix_convolution,
        data_j_enable => data_j_enable_tensor_matrix_convolution,
        data_k_enable => data_k_enable_tensor_matrix_convolution,

        data_out_i_enable => data_out_i_enable_tensor_matrix_convolution,
        data_out_j_enable => data_out_j_enable_tensor_matrix_convolution,

        -- DATA
        SIZE_A_I_IN => size_a_i_in_tensor_matrix_convolution,
        SIZE_A_J_IN => size_a_j_in_tensor_matrix_convolution,
        SIZE_A_K_IN => size_a_k_in_tensor_matrix_convolution,
        SIZE_B_I_IN => size_b_i_in_tensor_matrix_convolution,
        SIZE_B_J_IN => size_b_j_in_tensor_matrix_convolution,
        data_a_in   => data_a_in_tensor_matrix_convolution,
        data_b_in   => data_b_in_tensor_matrix_convolution,
        data_out    => data_out_tensor_matrix_convolution
      );

  end generate gen_tensor_matrix_convolution;

  -- TENSOR INVERSE

  gen_tensor_inverse : if (ENABLE_ACCELERATOR_TENSOR_INVERSE_TEST) generate

    -- Connect the tensor inverse path to its stimulus and response signals.
    u_tensor_inverse : accelerator_tensor_inverse
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_inverse,
        ready => ready_tensor_inverse,

        data_in_i_enable => data_in_i_enable_tensor_inverse,
        data_in_j_enable => data_in_j_enable_tensor_inverse,
        data_in_k_enable => data_in_k_enable_tensor_inverse,

        data_i_enable => data_i_enable_tensor_inverse,
        data_j_enable => data_j_enable_tensor_inverse,
        data_k_enable => data_k_enable_tensor_inverse,

        data_out_i_enable => data_out_i_enable_tensor_inverse,
        data_out_j_enable => data_out_j_enable_tensor_inverse,
        data_out_k_enable => data_out_k_enable_tensor_inverse,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_inverse,
        SIZE_J_IN => size_j_in_tensor_inverse,
        SIZE_K_IN => size_k_in_tensor_inverse,
        data_in   => data_in_tensor_inverse,
        data_out  => data_out_tensor_inverse
      );

  end generate gen_tensor_inverse;

  -- TENSOR PRODUCT

  gen_tensor_product : if (ENABLE_ACCELERATOR_TENSOR_PRODUCT_TEST) generate

    -- Connect the tensor product path to its stimulus and response signals.
    u_tensor_product : accelerator_tensor_product
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_product,
        ready => ready_tensor_product,

        data_a_in_i_enable => data_a_in_i_enable_tensor_product,
        data_a_in_j_enable => data_a_in_j_enable_tensor_product,
        data_a_in_k_enable => data_a_in_k_enable_tensor_product,
        data_b_in_i_enable => data_b_in_i_enable_tensor_product,
        data_b_in_j_enable => data_b_in_j_enable_tensor_product,
        data_b_in_k_enable => data_b_in_k_enable_tensor_product,

        data_i_enable => data_i_enable_tensor_product,
        data_j_enable => data_j_enable_tensor_product,
        data_k_enable => data_k_enable_tensor_product,

        data_out_i_enable => data_out_i_enable_tensor_product,
        data_out_j_enable => data_out_j_enable_tensor_product,
        data_out_k_enable => data_out_k_enable_tensor_product,

        -- DATA
        SIZE_A_I_IN => size_a_i_in_tensor_product,
        SIZE_A_J_IN => size_a_j_in_tensor_product,
        SIZE_A_K_IN => size_a_k_in_tensor_product,
        SIZE_B_I_IN => size_b_i_in_tensor_product,
        SIZE_B_J_IN => size_b_j_in_tensor_product,
        SIZE_B_K_IN => size_b_k_in_tensor_product,
        data_a_in   => data_a_in_tensor_product,
        data_b_in   => data_b_in_tensor_product,
        data_out    => data_out_tensor_product
      );

  end generate gen_tensor_product;

  -- TENSOR MATRIX PRODUCT

  gen_tensor_matrix_product : if (ENABLE_ACCELERATOR_TENSOR_MATRIX_PRODUCT_TEST) generate

    -- Connect the tensor matrix product path to its stimulus and response signals.
    u_tensor_matrix_product : accelerator_tensor_matrix_product
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_matrix_product,
        ready => ready_tensor_matrix_product,

        data_a_in_i_enable => data_a_in_i_enable_tensor_matrix_product,
        data_a_in_j_enable => data_a_in_j_enable_tensor_matrix_product,
        data_a_in_k_enable => data_a_in_k_enable_tensor_matrix_product,
        data_b_in_i_enable => data_b_in_i_enable_tensor_matrix_product,
        data_b_in_j_enable => data_b_in_j_enable_tensor_matrix_product,

        data_i_enable => data_i_enable_tensor_matrix_product,
        data_j_enable => data_j_enable_tensor_matrix_product,
        data_k_enable => data_k_enable_tensor_matrix_product,

        data_out_i_enable => data_out_i_enable_tensor_matrix_product,
        data_out_j_enable => data_out_j_enable_tensor_matrix_product,

        -- DATA
        SIZE_A_I_IN => size_a_i_in_tensor_matrix_product,
        SIZE_A_J_IN => size_a_j_in_tensor_matrix_product,
        SIZE_A_K_IN => size_a_k_in_tensor_matrix_product,
        SIZE_B_I_IN => size_b_i_in_tensor_matrix_product,
        SIZE_B_J_IN => size_b_j_in_tensor_matrix_product,
        data_a_in   => data_a_in_tensor_matrix_product,
        data_b_in   => data_b_in_tensor_matrix_product,
        data_out    => data_out_tensor_matrix_product
      );

  end generate gen_tensor_matrix_product;

  -- TENSOR TRANSPOSE

  gen_tensor_transpose : if (ENABLE_ACCELERATOR_TENSOR_TRANSPOSE_TEST) generate

    -- Connect the tensor transpose path to its stimulus and response signals.
    u_tensor_transpose : accelerator_tensor_transpose
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_transpose,
        ready => ready_tensor_transpose,

        data_in_i_enable => data_in_i_enable_tensor_transpose,
        data_in_j_enable => data_in_j_enable_tensor_transpose,
        data_in_k_enable => data_in_k_enable_tensor_transpose,

        data_i_enable => data_i_enable_tensor_transpose,
        data_j_enable => data_j_enable_tensor_transpose,
        data_k_enable => data_k_enable_tensor_transpose,

        data_out_i_enable => data_out_i_enable_tensor_transpose,
        data_out_j_enable => data_out_j_enable_tensor_transpose,
        data_out_k_enable => data_out_k_enable_tensor_transpose,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_transpose,
        SIZE_J_IN => size_j_in_tensor_transpose,
        SIZE_K_IN => size_k_in_tensor_transpose,
        data_in   => data_in_tensor_transpose,
        data_out  => data_out_tensor_transpose
      );

  end generate gen_tensor_transpose;

end accelerator_algebra_testbench_architecture;
