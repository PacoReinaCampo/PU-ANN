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
  use work.accelerator_function_pkg.all;

-- Connect the function stimulus to the selected test instances.

entity accelerator_function_testbench is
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
    ENABLE_ACCELERATOR_SCALAR_LOGISTIC_TEST : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_ONEPLUS_TEST  : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_LOGISTIC_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_ONEPLUS_CASE_0  : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_SCALAR_LOGISTIC_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_SCALAR_ONEPLUS_CASE_1  : boolean := false;

    -- VECTOR-FUNCTIONALITY
    ENABLE_ACCELERATOR_VECTOR_LOGISTIC_TEST : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_ONEPLUS_TEST  : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_LOGISTIC_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_ONEPLUS_CASE_0  : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_VECTOR_LOGISTIC_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_VECTOR_ONEPLUS_CASE_1  : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_MATRIX_LOGISTIC_TEST : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_ONEPLUS_TEST  : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_LOGISTIC_CASE_0 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_ONEPLUS_CASE_0  : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_MATRIX_LOGISTIC_CASE_1 : boolean := false;
    ENABLE_ACCELERATOR_MATRIX_ONEPLUS_CASE_1  : boolean := false
  );
end accelerator_function_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_function_testbench_architecture of accelerator_function_testbench is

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

  -- SCALAR LOGISTIC
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_logistic : std_logic;
  signal ready_scalar_logistic : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_in_scalar_logistic  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_logistic : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR ONEPLUS
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_oneplus : std_logic;
  signal ready_scalar_oneplus : std_logic;

  -- DATA
  -- Carry the operand bits between the stimulus and the data path.
  signal data_in_scalar_oneplus  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_oneplus : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_scalar_summation : std_logic;
  signal ready_scalar_summation : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_scalar_summation : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_scalar_summation : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal length_in_scalar_summation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_scalar_summation   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_summation  : std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR LOGISTIC
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_logistic : std_logic;
  signal ready_vector_logistic : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_logistic : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_logistic : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_logistic  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_logistic  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_logistic : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- VECTOR ONEPLUS
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_vector_oneplus : std_logic;
  signal ready_vector_oneplus : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_enable_vector_oneplus : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_enable_vector_oneplus : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_in_vector_oneplus  : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_vector_oneplus  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_vector_oneplus : std_logic_vector(DATA_SIZE - 1 downto 0);

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX LOGISTIC
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_logistic : std_logic;
  signal ready_matrix_logistic : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_logistic : std_logic;
  signal data_in_j_enable_matrix_logistic : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_logistic : std_logic;
  signal data_out_j_enable_matrix_logistic : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_logistic : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_logistic : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_logistic   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_logistic  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX ONEPLUS
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_matrix_oneplus : std_logic;
  signal ready_matrix_oneplus : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal data_in_i_enable_matrix_oneplus : std_logic;
  signal data_in_j_enable_matrix_oneplus : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal data_out_i_enable_matrix_oneplus : std_logic;
  signal data_out_j_enable_matrix_oneplus : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_i_in_matrix_oneplus : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_j_in_matrix_oneplus : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal data_in_matrix_oneplus   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_matrix_oneplus  : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Drive the function cases through the shared test signals.
  u_function_stimulus : accelerator_function_stimulus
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

      -- SCALAR LOGISTIC
      -- CONTROL
      scalar_logistic_start => start_scalar_logistic,
      scalar_logistic_ready => ready_scalar_logistic,

      -- DATA
      scalar_logistic_data_in  => data_in_scalar_logistic,
      scalar_logistic_data_out => data_out_scalar_logistic,

      -- SCALAR ONEPLUS
      -- CONTROL
      scalar_oneplus_start => start_scalar_oneplus,
      scalar_oneplus_ready => ready_scalar_oneplus,

      -- DATA
      scalar_oneplus_data_in  => data_in_scalar_oneplus,
      scalar_oneplus_data_out => data_out_scalar_oneplus,

      ------------------------------------------------------------------------------
      -- STIMULUS VECTOR
      ------------------------------------------------------------------------------

      -- VECTOR LOGISTIC
      -- CONTROL
      vector_logistic_start => start_vector_logistic,
      vector_logistic_ready => ready_vector_logistic,

      vector_logistic_data_in_enable => data_in_enable_vector_logistic,

      vector_logistic_data_out_enable => data_out_enable_vector_logistic,

      -- DATA
      vector_logistic_size_in  => size_in_vector_logistic,
      vector_logistic_data_in  => data_in_vector_logistic,
      vector_logistic_data_out => data_out_vector_logistic,

      -- VECTOR ONEPLUS
      -- CONTROL
      vector_oneplus_start => start_vector_oneplus,
      vector_oneplus_ready => ready_vector_oneplus,

      vector_oneplus_data_in_enable => data_in_enable_vector_oneplus,

      vector_oneplus_data_out_enable => data_out_enable_vector_oneplus,

      -- DATA
      vector_oneplus_size_in  => size_in_vector_oneplus,
      vector_oneplus_data_in  => data_in_vector_oneplus,
      vector_oneplus_data_out => data_out_vector_oneplus,

      ------------------------------------------------------------------------------
      -- STIMULUS MATRIX
      ------------------------------------------------------------------------------

      -- MATRIX LOGISTIC
      -- CONTROL
      matrix_logistic_start => start_matrix_logistic,
      matrix_logistic_ready => ready_matrix_logistic,

      matrix_logistic_data_in_i_enable => data_in_i_enable_matrix_logistic,
      matrix_logistic_data_in_j_enable => data_in_j_enable_matrix_logistic,

      matrix_logistic_data_out_i_enable => data_out_i_enable_matrix_logistic,
      matrix_logistic_data_out_j_enable => data_out_j_enable_matrix_logistic,

      -- DATA
      matrix_logistic_size_i_in => size_i_in_matrix_logistic,
      matrix_logistic_size_j_in => size_j_in_matrix_logistic,
      matrix_logistic_data_in   => data_in_matrix_logistic,
      matrix_logistic_data_out  => data_out_matrix_logistic,

      -- MATRIX ONEPLUS
      -- CONTROL
      matrix_oneplus_start => start_matrix_oneplus,
      matrix_oneplus_ready => ready_matrix_oneplus,

      matrix_oneplus_data_in_i_enable => data_in_i_enable_matrix_oneplus,
      matrix_oneplus_data_in_j_enable => data_in_j_enable_matrix_oneplus,

      matrix_oneplus_data_out_i_enable => data_out_i_enable_matrix_oneplus,
      matrix_oneplus_data_out_j_enable => data_out_j_enable_matrix_oneplus,

      -- DATA
      matrix_oneplus_size_i_in => size_i_in_matrix_oneplus,
      matrix_oneplus_size_j_in => size_j_in_matrix_oneplus,
      matrix_oneplus_data_in   => data_in_matrix_oneplus,
      matrix_oneplus_data_out  => data_out_matrix_oneplus
    );

  ------------------------------------------------------------------------------
  -- SCALAR
  ------------------------------------------------------------------------------

  -- SCALAR LOGISTIC

  gen_scalar_logistic_function : if (ENABLE_ACCELERATOR_SCALAR_LOGISTIC_TEST) generate

    -- Connect the scalar logistic function path to its stimulus and response signals.
    u_scalar_logistic_function : accelerator_scalar_logistic_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_logistic,
        ready => ready_scalar_logistic,

        -- DATA
        data_in  => data_in_scalar_logistic,
        data_out => data_out_scalar_logistic
      );

  end generate gen_scalar_logistic_function;

  -- SCALAR ONEPLUS

  gen_scalar_oneplus_function : if (ENABLE_ACCELERATOR_SCALAR_ONEPLUS_TEST) generate

    -- Connect the scalar oneplus function path to its stimulus and response signals.
    u_scalar_oneplus_function : accelerator_scalar_oneplus_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_scalar_oneplus,
        ready => ready_scalar_oneplus,

        -- DATA
        data_in  => data_in_scalar_oneplus,
        data_out => data_out_scalar_oneplus
      );

  end generate gen_scalar_oneplus_function;

  ------------------------------------------------------------------------------
  -- VECTOR
  ------------------------------------------------------------------------------

  -- VECTOR LOGISTIC

  gen_vector_logistic_function : if (ENABLE_ACCELERATOR_VECTOR_LOGISTIC_TEST) generate

    -- Connect the vector logistic function path to its stimulus and response signals.
    u_vector_logistic_function : accelerator_vector_logistic_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_logistic,
        ready => ready_vector_logistic,

        data_in_enable => data_in_enable_vector_logistic,

        data_out_enable => data_out_enable_vector_logistic,

        -- DATA
        SIZE_IN  => size_in_vector_logistic,
        data_in  => data_in_vector_logistic,
        data_out => data_out_vector_logistic
      );

  end generate gen_vector_logistic_function;

  -- VECTOR ONEPLUS

  gen_vector_oneplus_function : if (ENABLE_ACCELERATOR_VECTOR_ONEPLUS_TEST) generate

    -- Connect the vector oneplus function path to its stimulus and response signals.
    u_vector_oneplus_function : accelerator_vector_oneplus_function
      generic map (

        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_vector_oneplus,
        ready => ready_vector_oneplus,

        data_in_enable => data_in_enable_vector_oneplus,

        data_out_enable => data_out_enable_vector_oneplus,

        -- DATA
        SIZE_IN  => size_in_vector_oneplus,
        data_in  => data_in_vector_oneplus,
        data_out => data_out_vector_oneplus
      );

  end generate gen_vector_oneplus_function;

  ------------------------------------------------------------------------------
  -- MATRIX
  ------------------------------------------------------------------------------

  -- MATRIX LOGISTIC

  gen_matrix_logistic_function : if (ENABLE_ACCELERATOR_MATRIX_LOGISTIC_TEST) generate

    -- Connect the matrix logistic function path to its stimulus and response signals.
    u_matrix_logistic_function : accelerator_matrix_logistic_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_logistic,
        ready => ready_matrix_logistic,

        data_in_i_enable => data_in_i_enable_matrix_logistic,
        data_in_j_enable => data_in_j_enable_matrix_logistic,

        data_out_i_enable => data_out_i_enable_matrix_logistic,
        data_out_j_enable => data_out_j_enable_matrix_logistic,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_logistic,
        SIZE_J_IN => size_j_in_matrix_logistic,
        data_in   => data_in_matrix_logistic,
        data_out  => data_out_matrix_logistic
      );

  end generate gen_matrix_logistic_function;

  -- MATRIX ONEPLUS

  gen_matrix_oneplus_function : if (ENABLE_ACCELERATOR_MATRIX_ONEPLUS_TEST) generate

    -- Connect the matrix oneplus function path to its stimulus and response signals.
    u_matrix_oneplus_function : accelerator_matrix_oneplus_function
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_matrix_oneplus,
        ready => ready_matrix_oneplus,

        data_in_i_enable => data_in_i_enable_matrix_oneplus,
        data_in_j_enable => data_in_j_enable_matrix_oneplus,

        data_out_i_enable => data_out_i_enable_matrix_oneplus,
        data_out_j_enable => data_out_j_enable_matrix_oneplus,

        -- DATA
        SIZE_I_IN => size_i_in_matrix_oneplus,
        SIZE_J_IN => size_j_in_matrix_oneplus,
        data_in   => data_in_matrix_oneplus,
        data_out  => data_out_matrix_oneplus
      );

  end generate gen_matrix_oneplus_function;

end accelerator_function_testbench_architecture;
