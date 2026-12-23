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
  use work.accelerator_series_pkg.all;

-- Connect the series stimulus to the selected test instances.

entity accelerator_series_testbench is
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
    ENABLE_ACCELERATOR_SCALAR_COSH_TEST          : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_LOGARITHM_TEST     : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_SINH_TEST          : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_TANH_TEST          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_COSH_CASE_0          : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_LOGARITHM_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_SINH_CASE_0          : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_TANH_CASE_0          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_COSH_CASE_1          : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_LOGARITHM_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_SINH_CASE_1          : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_TANH_CASE_1          : boolean := false;

    -- VECTOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_VECTOR_COSH_TEST          : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_LOGARITHM_TEST     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SINH_TEST          : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_TANH_TEST          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_COSH_CASE_0          : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_LOGARITHM_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SINH_CASE_0          : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_TANH_CASE_0          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_COSH_CASE_1          : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_LOGARITHM_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_SINH_CASE_1          : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_TANH_CASE_1          : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_MATRIX_COSH_TEST          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_LOGARITHM_TEST     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SINH_TEST          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_TANH_TEST          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_COSH_CASE_0          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_LOGARITHM_CASE_0     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SINH_CASE_0          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_TANH_CASE_0          : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_COSH_CASE_1          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_LOGARITHM_CASE_1     : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_SINH_CASE_1          : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_TANH_CASE_1          : boolean := false
  );
end accelerator_series_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_series_testbench_architecture of accelerator_series_testbench is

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

  -- SCALAR COSH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_cosh : std_logic;
  signal ready_scalar_cosh : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_in_scalar_cosh  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_cosh : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR EXPONENTIATOR
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_exponentiator : std_logic;
  signal ready_scalar_exponentiator : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_in_scalar_exponentiator  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_exponentiator : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR LOGARITHM
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_logarithm : std_logic;
  signal ready_scalar_logarithm : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_in_scalar_logarithm  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_logarithm : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR SINH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_sinh : std_logic;
  signal ready_scalar_sinh : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_in_scalar_sinh  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_sinh : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR TANH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_tanh : std_logic;
  signal ready_scalar_tanh : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_in_scalar_tanh  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_tanh : std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR COSH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_cosh : std_logic;
  signal ready_vector_cosh : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_cosh : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_cosh : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_cosh  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_cosh  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_cosh : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR EXPONENTIATOR
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_exponentiator : std_logic;
  signal ready_vector_exponentiator : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_exponentiator : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_exponentiator : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_exponentiator  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_exponentiator  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_exponentiator : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR LOGARITHM
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_logarithm : std_logic;
  signal ready_vector_logarithm : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_logarithm : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_logarithm : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_logarithm  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_logarithm  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_logarithm : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR SINH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_sinh : std_logic;
  signal ready_vector_sinh : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_sinh : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_sinh : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_sinh  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_sinh  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_sinh : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR TANH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_tanh : std_logic;
  signal ready_vector_tanh : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_tanh : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_tanh : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_tanh  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_tanh  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_tanh : std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX COSH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_cosh : std_logic;
  signal ready_matrix_cosh : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_cosh : std_logic;
  signal data_in_j_enable_matrix_cosh : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_cosh : std_logic;
  signal data_out_j_enable_matrix_cosh : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_cosh : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_cosh : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_cosh   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_cosh  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX EXPONENTIATOR
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_exponentiator : std_logic;
  signal ready_matrix_exponentiator : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_exponentiator : std_logic;
  signal data_in_j_enable_matrix_exponentiator : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_exponentiator : std_logic;
  signal data_out_j_enable_matrix_exponentiator : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_exponentiator : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_exponentiator : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_exponentiator   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_exponentiator  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX LOGARITHM
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_logarithm : std_logic;
  signal ready_matrix_logarithm : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_logarithm : std_logic;
  signal data_in_j_enable_matrix_logarithm : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_logarithm : std_logic;
  signal data_out_j_enable_matrix_logarithm : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_logarithm : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_logarithm : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_logarithm   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_logarithm  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX SINH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_sinh : std_logic;
  signal ready_matrix_sinh : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_sinh : std_logic;
  signal data_in_j_enable_matrix_sinh : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_sinh : std_logic;
  signal data_out_j_enable_matrix_sinh : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_sinh : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_sinh : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_sinh   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_sinh  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX TANH
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_tanh : std_logic;
  signal ready_matrix_tanh : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_tanh : std_logic;
  signal data_in_j_enable_matrix_tanh : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_tanh : std_logic;
  signal data_out_j_enable_matrix_tanh : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_tanh : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_tanh : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_tanh   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_tanh  : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Drive the function cases through the shared test signals.
  u_function_stimulus : accelerator_series_stimulus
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

      -- SCALAR COSH
      -- CONTROL
      scalar_cosh_start => start_scalar_cosh,
      scalar_cosh_ready => ready_scalar_cosh,

      -- DATA
      scalar_cosh_data_in  => data_in_scalar_cosh,
      scalar_cosh_data_out => data_out_scalar_cosh,

      -- SCALAR EXPONENTIATOR
      -- CONTROL
      scalar_exponentiator_start => start_scalar_exponentiator,
      scalar_exponentiator_ready => ready_scalar_exponentiator,

      -- DATA
      scalar_exponentiator_data_in  => data_in_scalar_exponentiator,
      scalar_exponentiator_data_out => data_out_scalar_exponentiator,

      -- SCALAR LOGARITHM
      -- CONTROL
      scalar_logarithm_start => start_scalar_logarithm,
      scalar_logarithm_ready => ready_scalar_logarithm,

      -- DATA
      scalar_logarithm_data_in  => data_in_scalar_logarithm,
      scalar_logarithm_data_out => data_out_scalar_logarithm,

      -- SCALAR SINH
      -- CONTROL
      scalar_sinh_start => start_scalar_sinh,
      scalar_sinh_ready => ready_scalar_sinh,

      -- DATA
      scalar_sinh_data_in  => data_in_scalar_sinh,
      scalar_sinh_data_out => data_out_scalar_sinh,

      -- SCALAR TANH
      -- CONTROL
      scalar_tanh_start => start_scalar_tanh,
      scalar_tanh_ready => ready_scalar_tanh,

      -- DATA
      scalar_tanh_data_in  => data_in_scalar_tanh,
      scalar_tanh_data_out => data_out_scalar_tanh,

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR
      ------------------------------------------------------------------------------

      -- VECTOR COSH
      -- CONTROL
      vector_cosh_start => start_vector_cosh,
      vector_cosh_ready => ready_vector_cosh,

      vector_cosh_data_in_enable => data_in_enable_vector_cosh,

      vector_cosh_data_out_enable => data_out_enable_vector_cosh,

      -- DATA
      vector_cosh_size_in  => size_in_vector_cosh,
      vector_cosh_data_in  => data_in_vector_cosh,
      vector_cosh_data_out => data_out_vector_cosh,

      -- VECTOR EXPONENTIATOR
      -- CONTROL
      vector_exponentiator_start => start_vector_exponentiator,
      vector_exponentiator_ready => ready_vector_exponentiator,

      vector_exponentiator_data_in_enable => data_in_enable_vector_exponentiator,

      vector_exponentiator_data_out_enable => data_out_enable_vector_exponentiator,

      -- DATA
      vector_exponentiator_size_in  => size_in_vector_exponentiator,
      vector_exponentiator_data_in  => data_in_vector_exponentiator,
      vector_exponentiator_data_out => data_out_vector_exponentiator,

      -- VECTOR LOGARITHM
      -- CONTROL
      vector_logarithm_start => start_vector_logarithm,
      vector_logarithm_ready => ready_vector_logarithm,

      vector_logarithm_data_in_enable => data_in_enable_vector_logarithm,

      vector_logarithm_data_out_enable => data_out_enable_vector_logarithm,

      -- DATA
      vector_logarithm_size_in  => size_in_vector_logarithm,
      vector_logarithm_data_in  => data_in_vector_logarithm,
      vector_logarithm_data_out => data_out_vector_logarithm,

      -- VECTOR SINH
      -- CONTROL
      vector_sinh_start => start_vector_sinh,
      vector_sinh_ready => ready_vector_sinh,

      vector_sinh_data_in_enable => data_in_enable_vector_sinh,

      vector_sinh_data_out_enable => data_out_enable_vector_sinh,

      -- DATA
      vector_sinh_size_in  => size_in_vector_sinh,
      vector_sinh_data_in  => data_in_vector_sinh,
      vector_sinh_data_out => data_out_vector_sinh,

      -- VECTOR TANH
      -- CONTROL
      vector_tanh_start => start_vector_tanh,
      vector_tanh_ready => ready_vector_tanh,

      vector_tanh_data_in_enable => data_in_enable_vector_tanh,

      vector_tanh_data_out_enable => data_out_enable_vector_tanh,

      -- DATA
      vector_tanh_size_in  => size_in_vector_tanh,
      vector_tanh_data_in  => data_in_vector_tanh,
      vector_tanh_data_out => data_out_vector_tanh,

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX
      ------------------------------------------------------------------------------

      -- MATRIX COSH
      -- CONTROL
      matrix_cosh_start => start_matrix_cosh,
      matrix_cosh_ready => ready_matrix_cosh,

      matrix_cosh_data_in_i_enable => data_in_i_enable_matrix_cosh,
      matrix_cosh_data_in_j_enable => data_in_j_enable_matrix_cosh,

      matrix_cosh_data_out_i_enable => data_out_i_enable_matrix_cosh,
      matrix_cosh_data_out_j_enable => data_out_j_enable_matrix_cosh,

      -- DATA
      matrix_cosh_size_i_in => size_i_in_matrix_cosh,
      matrix_cosh_size_j_in => size_j_in_matrix_cosh,
      matrix_cosh_data_in   => data_in_matrix_cosh,
      matrix_cosh_data_out  => data_out_matrix_cosh,

      -- MATRIX EXPONENTIATOR
      -- CONTROL
      matrix_exponentiator_start => start_matrix_exponentiator,
      matrix_exponentiator_ready => ready_matrix_exponentiator,

      matrix_exponentiator_data_in_i_enable => data_in_i_enable_matrix_exponentiator,
      matrix_exponentiator_data_in_j_enable => data_in_j_enable_matrix_exponentiator,

      matrix_exponentiator_data_out_i_enable => data_out_i_enable_matrix_exponentiator,
      matrix_exponentiator_data_out_j_enable => data_out_j_enable_matrix_exponentiator,

      -- DATA
      matrix_exponentiator_size_i_in => size_i_in_matrix_exponentiator,
      matrix_exponentiator_size_j_in => size_j_in_matrix_exponentiator,
      matrix_exponentiator_data_in   => data_in_matrix_exponentiator,
      matrix_exponentiator_data_out  => data_out_matrix_exponentiator,

      -- MATRIX LOGARITHM
      -- CONTROL
      matrix_logarithm_start => start_matrix_logarithm,
      matrix_logarithm_ready => ready_matrix_logarithm,

      matrix_logarithm_data_in_i_enable => data_in_i_enable_matrix_logarithm,
      matrix_logarithm_data_in_j_enable => data_in_j_enable_matrix_logarithm,

      matrix_logarithm_data_out_i_enable => data_out_i_enable_matrix_logarithm,
      matrix_logarithm_data_out_j_enable => data_out_j_enable_matrix_logarithm,

      -- DATA
      matrix_logarithm_size_i_in => size_i_in_matrix_logarithm,
      matrix_logarithm_size_j_in => size_j_in_matrix_logarithm,
      matrix_logarithm_data_in   => data_in_matrix_logarithm,
      matrix_logarithm_data_out  => data_out_matrix_logarithm,

      -- MATRIX SINH
      -- CONTROL
      matrix_sinh_start => start_matrix_sinh,
      matrix_sinh_ready => ready_matrix_sinh,

      matrix_sinh_data_in_i_enable => data_in_i_enable_matrix_sinh,
      matrix_sinh_data_in_j_enable => data_in_j_enable_matrix_sinh,

      matrix_sinh_data_out_i_enable => data_out_i_enable_matrix_sinh,
      matrix_sinh_data_out_j_enable => data_out_j_enable_matrix_sinh,

      -- DATA
      matrix_sinh_size_i_in => size_i_in_matrix_sinh,
      matrix_sinh_size_j_in => size_j_in_matrix_sinh,
      matrix_sinh_data_in   => data_in_matrix_sinh,
      matrix_sinh_data_out  => data_out_matrix_sinh,

      -- MATRIX TANH
      -- CONTROL
      matrix_tanh_start => start_matrix_tanh,
      matrix_tanh_ready => ready_matrix_tanh,

      matrix_tanh_data_in_i_enable => data_in_i_enable_matrix_tanh,
      matrix_tanh_data_in_j_enable => data_in_j_enable_matrix_tanh,

      matrix_tanh_data_out_i_enable => data_out_i_enable_matrix_tanh,
      matrix_tanh_data_out_j_enable => data_out_j_enable_matrix_tanh,

      -- DATA
      matrix_tanh_size_i_in => size_i_in_matrix_tanh,
      matrix_tanh_size_j_in => size_j_in_matrix_tanh,
      matrix_tanh_data_in   => data_in_matrix_tanh,
      matrix_tanh_data_out  => data_out_matrix_tanh
    );

  ------------------------------------------------------------------------------
  -- SCALAR
  ------------------------------------------------------------------------------

  -- SCALAR COSH

  gen_scalar_cosh_function : if (ENABLE_ACCELERATOR_SCALAR_COSH_TEST) generate

    -- Connect the scalar cosh function path to its stimulus and response signals.
    u_scalar_cosh_function : accelerator_scalar_cosh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_cosh,
        ready => ready_scalar_cosh,

        -- DATA
        data_in  => data_in_scalar_cosh,
        data_out => data_out_scalar_cosh
      );

  end generate gen_scalar_cosh_function;

  -- SCALAR EXPONENTIATOR

  gen_scalar_exponentiator_function : if (ENABLE_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST) generate

    -- Connect the scalar exponentiator function path to its stimulus and response signals.
    u_scalar_exponentiator_function : accelerator_scalar_exponentiator_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_exponentiator,
        ready => ready_scalar_exponentiator,

        -- DATA
        data_in  => data_in_scalar_exponentiator,
        data_out => data_out_scalar_exponentiator
      );

  end generate gen_scalar_exponentiator_function;

  -- SCALAR LOGARITHM

  gen_scalar_logarithm_function : if (ENABLE_ACCELERATOR_SCALAR_LOGARITHM_TEST) generate

    -- Connect the scalar logarithm function path to its stimulus and response signals.
    u_scalar_logarithm_function : accelerator_scalar_logarithm_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_logarithm,
        ready => ready_scalar_logarithm,

        -- DATA
        data_in  => data_in_scalar_logarithm,
        data_out => data_out_scalar_logarithm
      );

  end generate gen_scalar_logarithm_function;

  -- SCALAR SINH

  gen_scalar_sinh_function : if (ENABLE_ACCELERATOR_SCALAR_SINH_TEST) generate

    -- Connect the scalar sinh function path to its stimulus and response signals.
    u_scalar_sinh_function : accelerator_scalar_sinh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_sinh,
        ready => ready_scalar_sinh,

        -- DATA
        data_in  => data_in_scalar_sinh,
        data_out => data_out_scalar_sinh
      );

  end generate gen_scalar_sinh_function;

  -- SCALAR TANH

  gen_scalar_tanh_function : if (ENABLE_ACCELERATOR_SCALAR_TANH_TEST) generate

    -- Connect the scalar tanh function path to its stimulus and response signals.
    u_scalar_tanh_function : accelerator_scalar_tanh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_tanh,
        ready => ready_scalar_tanh,

        -- DATA
        data_in  => data_in_scalar_tanh,
        data_out => data_out_scalar_tanh
      );

  end generate gen_scalar_tanh_function;

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR COSH

  gen_vector_cosh_function : if (ENABLE_ACCELERATOR_VECTOR_COSH_TEST) generate

    -- Connect the vector cosh function path to its stimulus and response signals.
    u_vector_cosh_function : accelerator_vector_cosh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_cosh,
        ready => ready_vector_cosh,

        data_in_enable => data_in_enable_vector_cosh,

        data_out_enable => data_out_enable_vector_cosh,

        -- DATA
        SIZE_IN  => size_in_vector_cosh,
        data_in  => data_in_vector_cosh,
        data_out => data_out_vector_cosh
      );

  end generate gen_vector_cosh_function;

  -- VECTOR EXPONENTIATOR

  gen_vector_exponentiator_function : if (ENABLE_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST) generate

    -- Connect the vector exponentiator function path to its stimulus and response signals.
    u_vector_exponentiator_function : accelerator_vector_exponentiator_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_exponentiator,
        ready => ready_vector_exponentiator,

        data_in_enable => data_in_enable_vector_exponentiator,

        data_out_enable => data_out_enable_vector_exponentiator,

        -- DATA
        SIZE_IN  => size_in_vector_exponentiator,
        data_in  => data_in_vector_exponentiator,
        data_out => data_out_vector_exponentiator
      );

  end generate gen_vector_exponentiator_function;

  -- VECTOR LOGARITHM

  gen_vector_logarithm_function : if (ENABLE_ACCELERATOR_VECTOR_LOGARITHM_TEST) generate

    -- Connect the vector logarithm function path to its stimulus and response signals.
    u_vector_logarithm_function : accelerator_vector_logarithm_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_logarithm,
        ready => ready_vector_logarithm,

        data_in_enable => data_in_enable_vector_logarithm,

        data_out_enable => data_out_enable_vector_logarithm,

        -- DATA
        SIZE_IN  => size_in_vector_logarithm,
        data_in  => data_in_vector_logarithm,
        data_out => data_out_vector_logarithm
      );

  end generate gen_vector_logarithm_function;

  -- VECTOR SINH

  gen_vector_sinh_function : if (ENABLE_ACCELERATOR_VECTOR_SINH_TEST) generate

    -- Connect the vector sinh function path to its stimulus and response signals.
    u_vector_sinh_function : accelerator_vector_sinh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_sinh,
        ready => ready_vector_sinh,

        data_in_enable => data_in_enable_vector_sinh,

        data_out_enable => data_out_enable_vector_sinh,

        -- DATA
        SIZE_IN  => size_in_vector_sinh,
        data_in  => data_in_vector_sinh,
        data_out => data_out_vector_sinh
      );

  end generate gen_vector_sinh_function;

  -- VECTOR TANH

  gen_vector_tanh_function : if (ENABLE_ACCELERATOR_VECTOR_TANH_TEST) generate

    -- Connect the vector tanh function path to its stimulus and response signals.
    u_vector_tanh_function : accelerator_vector_tanh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_tanh,
        ready => ready_vector_tanh,

        data_in_enable => data_in_enable_vector_tanh,

        data_out_enable => data_out_enable_vector_tanh,

        -- DATA
        SIZE_IN  => size_in_vector_tanh,
        data_in  => data_in_vector_tanh,
        data_out => data_out_vector_tanh
      );

  end generate gen_vector_tanh_function;

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX COSH

  gen_matrix_cosh_function : if (ENABLE_ACCELERATOR_MATRIX_COSH_TEST) generate

    -- Connect the matrix cosh function path to its stimulus and response signals.
    u_matrix_cosh_function : accelerator_matrix_cosh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_cosh,
        ready => ready_matrix_cosh,

        data_in_i_enable => data_in_i_enable_matrix_cosh,
        data_in_j_enable => data_in_j_enable_matrix_cosh,

        data_out_i_enable => data_out_i_enable_matrix_cosh,
        data_out_j_enable => data_out_j_enable_matrix_cosh,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_cosh,
        SIZE_J_IN => size_j_in_matrix_cosh,
        data_in   => data_in_matrix_cosh,
        data_out  => data_out_matrix_cosh
      );

  end generate gen_matrix_cosh_function;

  -- MATRIX EXPONENTIATOR

  gen_matrix_exponentiator_function : if (ENABLE_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST) generate

    -- Connect the matrix exponentiator function path to its stimulus and response signals.
    u_matrix_exponentiator_function : accelerator_matrix_exponentiator_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_exponentiator,
        ready => ready_matrix_exponentiator,

        data_in_i_enable => data_in_i_enable_matrix_exponentiator,
        data_in_j_enable => data_in_j_enable_matrix_exponentiator,

        data_out_i_enable => data_out_i_enable_matrix_exponentiator,
        data_out_j_enable => data_out_j_enable_matrix_exponentiator,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_exponentiator,
        SIZE_J_IN => size_j_in_matrix_exponentiator,
        data_in   => data_in_matrix_exponentiator,
        data_out  => data_out_matrix_exponentiator
      );

  end generate gen_matrix_exponentiator_function;

  -- MATRIX LOGARITHM

  gen_matrix_logarithm_function : if (ENABLE_ACCELERATOR_MATRIX_LOGARITHM_TEST) generate

    -- Connect the matrix logarithm function path to its stimulus and response signals.
    u_matrix_logarithm_function : accelerator_matrix_logarithm_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_logarithm,
        ready => ready_matrix_logarithm,

        data_in_i_enable => data_in_i_enable_matrix_logarithm,
        data_in_j_enable => data_in_j_enable_matrix_logarithm,

        data_out_i_enable => data_out_i_enable_matrix_logarithm,
        data_out_j_enable => data_out_j_enable_matrix_logarithm,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_logarithm,
        SIZE_J_IN => size_j_in_matrix_logarithm,
        data_in   => data_in_matrix_logarithm,
        data_out  => data_out_matrix_logarithm
      );

  end generate gen_matrix_logarithm_function;

  -- MATRIX SINH

  gen_matrix_sinh_function : if (ENABLE_ACCELERATOR_MATRIX_SINH_TEST) generate

    -- Connect the matrix sinh function path to its stimulus and response signals.
    u_matrix_sinh_function : accelerator_matrix_sinh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_sinh,
        ready => ready_matrix_sinh,

        data_in_i_enable => data_in_i_enable_matrix_sinh,
        data_in_j_enable => data_in_j_enable_matrix_sinh,

        data_out_i_enable => data_out_i_enable_matrix_sinh,
        data_out_j_enable => data_out_j_enable_matrix_sinh,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_sinh,
        SIZE_J_IN => size_j_in_matrix_sinh,
        data_in   => data_in_matrix_sinh,
        data_out  => data_out_matrix_sinh
      );

  end generate gen_matrix_sinh_function;

  -- MATRIX TANH

  gen_matrix_tanh_function : if (ENABLE_ACCELERATOR_MATRIX_TANH_TEST) generate

    -- Connect the matrix tanh function path to its stimulus and response signals.
    u_matrix_tanh_function : accelerator_matrix_tanh_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_tanh,
        ready => ready_matrix_tanh,

        data_in_i_enable => data_in_i_enable_matrix_tanh,
        data_in_j_enable => data_in_j_enable_matrix_tanh,

        data_out_i_enable => data_out_i_enable_matrix_tanh,
        data_out_j_enable => data_out_j_enable_matrix_tanh,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_tanh,
        SIZE_J_IN => size_j_in_matrix_tanh,
        data_in   => data_in_matrix_tanh,
        data_out  => data_out_matrix_tanh
      );

  end generate gen_matrix_tanh_function;

end accelerator_series_testbench_architecture;
