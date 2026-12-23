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
  use work.accelerator_calculus_pkg.all;

-- Connect the calculus stimulus to the selected test instances.

entity accelerator_calculus_testbench is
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
    ENABLE_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGRATION_TEST     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SOFTMAX_TEST         : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGRATION_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SOFTMAX_CASE_0         : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_INTEGRATION_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SOFTMAX_CASE_1         : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGRATION_TEST     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SOFTMAX_TEST         : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGRATION_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SOFTMAX_CASE_0         : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_INTEGRATION_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SOFTMAX_CASE_1         : boolean := false;

    -- TENSOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGRATION_TEST     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_SOFTMAX_TEST         : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGRATION_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_SOFTMAX_CASE_0         : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_INTEGRATION_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_TENSOR_SOFTMAX_CASE_1         : boolean := false
  );
end accelerator_calculus_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_calculus_testbench_architecture of accelerator_calculus_testbench is

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- GLOBAL
  -- Time the stimulus and reset sequence with the test clock.
  signal clk : std_logic;
  signal rst : std_logic;

  -- VECTOR DIFFERENTIATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_differentiation : std_logic;
  signal ready_vector_differentiation : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_differentiation : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_enable_vector_differentiation : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_differentiation : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_vector_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_vector_differentiation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_differentiation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR INTEGRATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_integration : std_logic;
  signal ready_vector_integration : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_integration : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_enable_vector_integration : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_integration : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_integration   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_vector_integration : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_vector_integration   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_integration  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR SOFTMAX
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_softmax : std_logic;
  signal ready_vector_softmax : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_softmax : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_enable_vector_softmax : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_softmax : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_softmax  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_softmax  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_softmax : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX DIFFERENTIATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_differentiation : std_logic;
  signal ready_matrix_differentiation : std_logic;

  -- Select the dimension used for differentiation.
  signal control_matrix_differentiation : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_differentiation : std_logic;
  signal data_in_j_enable_matrix_differentiation : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_differentiation : std_logic;
  signal data_j_enable_matrix_differentiation : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_differentiation : std_logic;
  signal data_out_j_enable_matrix_differentiation : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_i_in_matrix_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal length_j_in_matrix_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_matrix_differentiation     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_differentiation    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX INTEGRATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_integration : std_logic;
  signal ready_matrix_integration : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_integration : std_logic;
  signal data_in_j_enable_matrix_integration : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_integration : std_logic;
  signal data_j_enable_matrix_integration : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_integration : std_logic;
  signal data_out_j_enable_matrix_integration : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_matrix_integration : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_matrix_integration   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_integration  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX SOFTMAX
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_softmax : std_logic;
  signal ready_matrix_softmax : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_softmax : std_logic;
  signal data_in_j_enable_matrix_softmax : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_matrix_softmax : std_logic;
  signal data_j_enable_matrix_softmax : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_softmax : std_logic;
  signal data_out_j_enable_matrix_softmax : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_softmax   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_softmax  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR DIFFERENTIATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_differentiation : std_logic;
  signal ready_tensor_differentiation : std_logic;

  -- Select the dimension used for differentiation.
  signal control_tensor_differentiation : std_logic_vector(1 downto 0);

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_tensor_differentiation : std_logic;
  signal data_in_j_enable_tensor_differentiation : std_logic;
  signal data_in_k_enable_tensor_differentiation : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_differentiation : std_logic;
  signal data_j_enable_tensor_differentiation : std_logic;
  signal data_k_enable_tensor_differentiation : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_differentiation : std_logic;
  signal data_out_j_enable_tensor_differentiation : std_logic;
  signal data_out_k_enable_tensor_differentiation : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_differentiation   : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_i_in_tensor_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal length_j_in_tensor_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal length_k_in_tensor_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_tensor_differentiation     : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_differentiation    : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR INTEGRATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_integration : std_logic;
  signal ready_tensor_integration : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_tensor_integration : std_logic;
  signal data_in_j_enable_tensor_integration : std_logic;
  signal data_in_k_enable_tensor_integration : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_integration : std_logic;
  signal data_j_enable_tensor_integration : std_logic;
  signal data_k_enable_tensor_integration : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_integration : std_logic;
  signal data_out_j_enable_tensor_integration : std_logic;
  signal data_out_k_enable_tensor_integration : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_integration : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal length_in_tensor_integration : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_in_tensor_integration   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_integration  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TENSOR SOFTMAX
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_tensor_softmax : std_logic;
  signal ready_tensor_softmax : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_tensor_softmax : std_logic;
  signal data_in_j_enable_tensor_softmax : std_logic;
  signal data_in_k_enable_tensor_softmax : std_logic;

  -- Qualify sample elements at the corresponding dimension boundaries.
  signal data_i_enable_tensor_softmax : std_logic;
  signal data_j_enable_tensor_softmax : std_logic;
  signal data_k_enable_tensor_softmax : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_tensor_softmax : std_logic;
  signal data_out_j_enable_tensor_softmax : std_logic;
  signal data_out_k_enable_tensor_softmax : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_tensor_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_tensor_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_k_in_tensor_softmax : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_tensor_softmax   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_tensor_softmax  : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Drive the calculus cases through the shared test signals.
  u_calculus_stimulus : accelerator_calculus_stimulus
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

      -- VECTOR DIFFERENTIATION
      -- CONTROL
      vector_differentiation_start => start_vector_differentiation,
      vector_differentiation_ready => ready_vector_differentiation,

      vector_differentiation_data_in_enable => data_in_enable_vector_differentiation,

      vector_differentiation_data_enable => data_enable_vector_differentiation,

      vector_differentiation_data_out_enable => data_out_enable_vector_differentiation,

      -- DATA
      vector_differentiation_size_in   => size_in_vector_differentiation,
      vector_differentiation_length_in => length_in_vector_differentiation,
      vector_differentiation_data_in   => data_in_vector_differentiation,
      vector_differentiation_data_out  => data_out_vector_differentiation,

      -- VECTOR INTEGRATION
      -- CONTROL
      vector_integration_start => start_vector_integration,
      vector_integration_ready => ready_vector_integration,

      vector_integration_data_in_enable => data_in_enable_vector_integration,

      vector_integration_data_enable => data_enable_vector_integration,

      vector_integration_data_out_enable => data_out_enable_vector_integration,

      -- DATA
      vector_integration_size_in   => size_in_vector_integration,
      vector_integration_length_in => length_in_vector_integration,
      vector_integration_data_in   => data_in_vector_integration,
      vector_integration_data_out  => data_out_vector_integration,

      -- VECTOR SOFTMAX
      -- CONTROL
      vector_softmax_start => start_vector_softmax,
      vector_softmax_ready => ready_vector_softmax,

      vector_softmax_data_in_enable => data_in_enable_vector_softmax,

      vector_softmax_data_enable => data_enable_vector_softmax,

      vector_softmax_data_out_enable => data_out_enable_vector_softmax,

      -- DATA
      vector_softmax_size_in  => size_in_vector_softmax,
      vector_softmax_data_in  => data_in_vector_softmax,
      vector_softmax_data_out => data_out_vector_softmax,

      -- MATRIX DIFFERENTIATION
      -- CONTROL
      matrix_differentiation_start => start_matrix_differentiation,
      matrix_differentiation_ready => ready_matrix_differentiation,

      matrix_differentiation_control => control_matrix_differentiation,

      matrix_differentiation_data_in_i_enable => data_in_i_enable_matrix_differentiation,
      matrix_differentiation_data_in_j_enable => data_in_j_enable_matrix_differentiation,

      matrix_differentiation_data_i_enable => data_i_enable_matrix_differentiation,
      matrix_differentiation_data_j_enable => data_j_enable_matrix_differentiation,

      matrix_differentiation_data_out_i_enable => data_out_i_enable_matrix_differentiation,
      matrix_differentiation_data_out_j_enable => data_out_j_enable_matrix_differentiation,

      -- DATA
      matrix_differentiation_size_i_in   => size_i_in_matrix_differentiation,
      matrix_differentiation_size_j_in   => size_j_in_matrix_differentiation,
      matrix_differentiation_length_i_in => length_i_in_matrix_differentiation,
      matrix_differentiation_length_j_in => length_j_in_matrix_differentiation,
      matrix_differentiation_data_in     => data_in_matrix_differentiation,
      matrix_differentiation_data_out    => data_out_matrix_differentiation,

      -- MATRIX INTEGRATION
      -- CONTROL
      matrix_integration_start => start_matrix_integration,
      matrix_integration_ready => ready_matrix_integration,

      matrix_integration_data_in_i_enable => data_in_i_enable_matrix_integration,
      matrix_integration_data_in_j_enable => data_in_j_enable_matrix_integration,

      matrix_integration_data_i_enable => data_i_enable_matrix_integration,
      matrix_integration_data_j_enable => data_j_enable_matrix_integration,

      matrix_integration_data_out_i_enable => data_out_i_enable_matrix_integration,
      matrix_integration_data_out_j_enable => data_out_j_enable_matrix_integration,

      -- DATA
      matrix_integration_size_i_in => size_i_in_matrix_integration,
      matrix_integration_size_j_in => size_j_in_matrix_integration,
      matrix_integration_length_in => length_in_matrix_integration,
      matrix_integration_data_in   => data_in_matrix_integration,
      matrix_integration_data_out  => data_out_matrix_integration,

      -- MATRIX SOFTMAX
      -- CONTROL
      matrix_softmax_start => start_matrix_softmax,
      matrix_softmax_ready => ready_matrix_softmax,

      matrix_softmax_data_in_i_enable => data_in_i_enable_matrix_softmax,
      matrix_softmax_data_in_j_enable => data_in_j_enable_matrix_softmax,

      matrix_softmax_data_i_enable => data_i_enable_matrix_softmax,
      matrix_softmax_data_j_enable => data_j_enable_matrix_softmax,

      matrix_softmax_data_out_i_enable => data_out_i_enable_matrix_softmax,
      matrix_softmax_data_out_j_enable => data_out_j_enable_matrix_softmax,

      -- DATA
      matrix_softmax_size_i_in => size_i_in_matrix_softmax,
      matrix_softmax_size_j_in => size_j_in_matrix_softmax,
      matrix_softmax_data_in   => data_in_matrix_softmax,
      matrix_softmax_data_out  => data_out_matrix_softmax,

      -- TENSOR DIFFERENTIATION
      -- CONTROL
      tensor_differentiation_start => start_tensor_differentiation,
      tensor_differentiation_ready => ready_tensor_differentiation,

      tensor_differentiation_control => control_tensor_differentiation,

      tensor_differentiation_data_in_i_enable => data_in_i_enable_tensor_differentiation,
      tensor_differentiation_data_in_j_enable => data_in_j_enable_tensor_differentiation,
      tensor_differentiation_data_in_k_enable => data_in_k_enable_tensor_differentiation,

      tensor_differentiation_data_i_enable => data_i_enable_tensor_differentiation,
      tensor_differentiation_data_j_enable => data_j_enable_tensor_differentiation,
      tensor_differentiation_data_k_enable => data_k_enable_tensor_differentiation,

      tensor_differentiation_data_out_i_enable => data_out_i_enable_tensor_differentiation,
      tensor_differentiation_data_out_j_enable => data_out_j_enable_tensor_differentiation,
      tensor_differentiation_data_out_k_enable => data_out_k_enable_tensor_differentiation,

      -- DATA
      tensor_differentiation_size_i_in   => size_i_in_tensor_differentiation,
      tensor_differentiation_size_j_in   => size_j_in_tensor_differentiation,
      tensor_differentiation_size_k_in   => size_k_in_tensor_differentiation,
      tensor_differentiation_length_i_in => length_i_in_tensor_differentiation,
      tensor_differentiation_length_j_in => length_j_in_tensor_differentiation,
      tensor_differentiation_length_k_in => length_k_in_tensor_differentiation,
      tensor_differentiation_data_in     => data_in_tensor_differentiation,
      tensor_differentiation_data_out    => data_out_tensor_differentiation,

      -- TENSOR INTEGRATION
      -- CONTROL
      tensor_integration_start => start_tensor_integration,
      tensor_integration_ready => ready_tensor_integration,

      tensor_integration_data_in_i_enable => data_in_i_enable_tensor_integration,
      tensor_integration_data_in_j_enable => data_in_j_enable_tensor_integration,
      tensor_integration_data_in_k_enable => data_in_k_enable_tensor_integration,

      tensor_integration_data_i_enable => data_i_enable_tensor_integration,
      tensor_integration_data_j_enable => data_j_enable_tensor_integration,
      tensor_integration_data_k_enable => data_k_enable_tensor_integration,

      tensor_integration_data_out_i_enable => data_out_i_enable_tensor_integration,
      tensor_integration_data_out_j_enable => data_out_j_enable_tensor_integration,
      tensor_integration_data_out_k_enable => data_out_k_enable_tensor_integration,

      -- DATA
      tensor_integration_size_i_in => size_i_in_tensor_integration,
      tensor_integration_size_j_in => size_j_in_tensor_integration,
      tensor_integration_size_k_in => size_k_in_tensor_integration,
      tensor_integration_length_in => length_in_tensor_integration,
      tensor_integration_data_in   => data_in_tensor_integration,
      tensor_integration_data_out  => data_out_tensor_integration,

      -- TENSOR SOFTMAX
      -- CONTROL
      tensor_softmax_start => start_tensor_softmax,
      tensor_softmax_ready => ready_tensor_softmax,

      tensor_softmax_data_in_i_enable => data_in_i_enable_tensor_softmax,
      tensor_softmax_data_in_j_enable => data_in_j_enable_tensor_softmax,
      tensor_softmax_data_in_k_enable => data_in_k_enable_tensor_softmax,

      tensor_softmax_data_i_enable => data_i_enable_tensor_softmax,
      tensor_softmax_data_j_enable => data_j_enable_tensor_softmax,
      tensor_softmax_data_k_enable => data_k_enable_tensor_softmax,

      tensor_softmax_data_out_i_enable => data_out_i_enable_tensor_softmax,
      tensor_softmax_data_out_j_enable => data_out_j_enable_tensor_softmax,
      tensor_softmax_data_out_k_enable => data_out_k_enable_tensor_softmax,

      -- DATA
      tensor_softmax_size_i_in => size_i_in_tensor_softmax,
      tensor_softmax_size_j_in => size_j_in_tensor_softmax,
      tensor_softmax_size_k_in => size_k_in_tensor_softmax,
      tensor_softmax_data_in   => data_in_tensor_softmax,
      tensor_softmax_data_out  => data_out_tensor_softmax
    );

  -- VECTOR DIFFERENTIATION

  gen_vector_differentiation : if (ENABLE_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST) generate

    -- Connect the vector differentiation path to its stimulus and response signals.
    u_vector_differentiation : accelerator_vector_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_differentiation,
        ready => ready_vector_differentiation,

        data_in_enable => data_in_enable_vector_differentiation,

        data_enable => data_enable_vector_differentiation,

        data_out_enable => data_out_enable_vector_differentiation,

        -- DATA
        SIZE_IN   => size_in_vector_differentiation,
        length_in => length_in_vector_differentiation,
        data_in   => data_in_vector_differentiation,
        data_out  => data_out_vector_differentiation
      );

  end generate gen_vector_differentiation;

  -- VECTOR INTEGRATION

  gen_vector_integration : if (ENABLE_ACCELERATOR_VECTOR_INTEGRATION_TEST) generate

    -- Connect the vector integration path to its stimulus and response signals.
    u_vector_integration : accelerator_vector_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_integration,
        ready => ready_vector_integration,

        data_in_enable => data_in_enable_vector_integration,

        data_enable => data_enable_vector_integration,

        data_out_enable => data_out_enable_vector_integration,

        -- DATA
        SIZE_IN   => size_in_vector_integration,
        length_in => length_in_vector_integration,
        data_in   => data_in_vector_integration,
        data_out  => data_out_vector_integration
      );

  end generate gen_vector_integration;

  -- VECTOR SOFTMAX

  gen_vector_softmax : if (ENABLE_ACCELERATOR_VECTOR_SOFTMAX_TEST) generate

    -- Connect the vector softmax path to its stimulus and response signals.
    u_vector_softmax : accelerator_vector_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_softmax,
        ready => ready_vector_softmax,

        data_in_enable => data_in_enable_vector_softmax,

        data_enable => data_enable_vector_softmax,

        data_out_enable => data_out_enable_vector_softmax,

        -- DATA
        SIZE_IN  => size_in_vector_softmax,
        data_in  => data_in_vector_softmax,
        data_out => data_out_vector_softmax
      );

  end generate gen_vector_softmax;

  -- MATRIX DIFFERENTIATION

  gen_matrix_differentiation : if (ENABLE_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST) generate

    -- Connect the matrix differentiation path to its stimulus and response signals.
    u_matrix_differentiation : accelerator_matrix_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_differentiation,
        ready => ready_matrix_differentiation,

        control => control_matrix_differentiation,

        data_in_i_enable => data_in_i_enable_matrix_differentiation,
        data_in_j_enable => data_in_j_enable_matrix_differentiation,

        data_i_enable => data_i_enable_matrix_differentiation,
        data_j_enable => data_j_enable_matrix_differentiation,

        data_out_i_enable => data_out_i_enable_matrix_differentiation,
        data_out_j_enable => data_out_j_enable_matrix_differentiation,

        -- DATA
        SIZE_I_IN   => size_i_in_matrix_differentiation,
        SIZE_J_IN   => size_j_in_matrix_differentiation,
        length_i_in => length_i_in_matrix_differentiation,
        length_j_in => length_j_in_matrix_differentiation,
        data_in     => data_in_matrix_differentiation,
        data_out    => data_out_matrix_differentiation
      );

  end generate gen_matrix_differentiation;

  -- MATRIX INTEGRATION

  gen_matrix_integration : if (ENABLE_ACCELERATOR_MATRIX_INTEGRATION_TEST) generate

    -- Connect the matrix integration path to its stimulus and response signals.
    u_matrix_integration : accelerator_matrix_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_integration,
        ready => ready_matrix_integration,

        data_in_i_enable => data_in_i_enable_matrix_integration,
        data_in_j_enable => data_in_j_enable_matrix_integration,

        data_i_enable => data_i_enable_matrix_integration,
        data_j_enable => data_j_enable_matrix_integration,

        data_out_i_enable => data_out_i_enable_matrix_integration,
        data_out_j_enable => data_out_j_enable_matrix_integration,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_integration,
        SIZE_J_IN => size_j_in_matrix_integration,
        length_in => length_in_matrix_integration,
        data_in   => data_in_matrix_integration,
        data_out  => data_out_matrix_integration
      );

  end generate gen_matrix_integration;

  -- MATRIX SOFTMAX

  gen_matrix_softmax : if (ENABLE_ACCELERATOR_MATRIX_SOFTMAX_TEST) generate

    -- Connect the matrix softmax path to its stimulus and response signals.
    u_matrix_softmax : accelerator_matrix_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_softmax,
        ready => ready_matrix_softmax,

        data_in_i_enable => data_in_i_enable_matrix_softmax,
        data_in_j_enable => data_in_j_enable_matrix_softmax,

        data_i_enable => data_i_enable_matrix_softmax,
        data_j_enable => data_j_enable_matrix_softmax,

        data_out_i_enable => data_out_i_enable_matrix_softmax,
        data_out_j_enable => data_out_j_enable_matrix_softmax,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_softmax,
        SIZE_J_IN => size_j_in_matrix_softmax,
        data_in   => data_in_matrix_softmax,
        data_out  => data_out_matrix_softmax
      );

  end generate gen_matrix_softmax;

  -- TENSOR DIFFERENTIATION

  gen_tensor_differentiation : if (ENABLE_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST) generate

    -- Connect the tensor differentiation path to its stimulus and response signals.
    u_tensor_differentiation : accelerator_tensor_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_differentiation,
        ready => ready_tensor_differentiation,

        control => control_tensor_differentiation,

        data_in_i_enable => data_in_i_enable_tensor_differentiation,
        data_in_j_enable => data_in_j_enable_tensor_differentiation,
        data_in_k_enable => data_in_k_enable_tensor_differentiation,

        data_i_enable => data_i_enable_tensor_differentiation,
        data_j_enable => data_j_enable_tensor_differentiation,
        data_k_enable => data_k_enable_tensor_differentiation,

        data_out_i_enable => data_out_i_enable_tensor_differentiation,
        data_out_j_enable => data_out_j_enable_tensor_differentiation,
        data_out_k_enable => data_out_k_enable_tensor_differentiation,

        -- DATA
        SIZE_I_IN   => size_i_in_tensor_differentiation,
        SIZE_J_IN   => size_j_in_tensor_differentiation,
        SIZE_K_IN   => size_k_in_tensor_differentiation,
        length_i_in => length_i_in_tensor_differentiation,
        length_j_in => length_j_in_tensor_differentiation,
        length_k_in => length_k_in_tensor_differentiation,
        data_in     => data_in_tensor_differentiation,
        data_out    => data_out_tensor_differentiation
      );

  end generate gen_tensor_differentiation;

  -- TENSOR INTEGRATION

  gen_tensor_integration : if (ENABLE_ACCELERATOR_TENSOR_INTEGRATION_TEST) generate

    -- Connect the tensor integration path to its stimulus and response signals.
    u_tensor_integration : accelerator_tensor_integration
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_integration,
        ready => ready_tensor_integration,

        data_in_i_enable => data_in_i_enable_tensor_integration,
        data_in_j_enable => data_in_j_enable_tensor_integration,
        data_in_k_enable => data_in_k_enable_tensor_integration,

        data_i_enable => data_i_enable_tensor_integration,
        data_j_enable => data_j_enable_tensor_integration,
        data_k_enable => data_k_enable_tensor_integration,

        data_out_i_enable => data_out_i_enable_tensor_integration,
        data_out_j_enable => data_out_j_enable_tensor_integration,
        data_out_k_enable => data_out_k_enable_tensor_integration,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_integration,
        SIZE_J_IN => size_j_in_tensor_integration,
        SIZE_K_IN => size_k_in_tensor_integration,
        length_in => length_in_tensor_integration,
        data_in   => data_in_tensor_integration,
        data_out  => data_out_tensor_integration
      );

  end generate gen_tensor_integration;

  -- TENSOR SOFTMAX

  gen_tensor_softmax : if (ENABLE_ACCELERATOR_TENSOR_SOFTMAX_TEST) generate

    -- Connect the tensor softmax path to its stimulus and response signals.
    u_tensor_softmax : accelerator_tensor_softmax
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_tensor_softmax,
        ready => ready_tensor_softmax,

        data_in_i_enable => data_in_i_enable_tensor_softmax,
        data_in_j_enable => data_in_j_enable_tensor_softmax,
        data_in_k_enable => data_in_k_enable_tensor_softmax,

        data_i_enable => data_i_enable_tensor_softmax,
        data_j_enable => data_j_enable_tensor_softmax,
        data_k_enable => data_k_enable_tensor_softmax,

        data_out_i_enable => data_out_i_enable_tensor_softmax,
        data_out_j_enable => data_out_j_enable_tensor_softmax,
        data_out_k_enable => data_out_k_enable_tensor_softmax,

        -- DATA
        SIZE_I_IN => size_i_in_tensor_softmax,
        SIZE_J_IN => size_j_in_tensor_softmax,
        SIZE_K_IN => size_k_in_tensor_softmax,
        data_in   => data_in_tensor_softmax,
        data_out  => data_out_tensor_softmax
      );

  end generate gen_tensor_softmax;

end accelerator_calculus_testbench_architecture;
