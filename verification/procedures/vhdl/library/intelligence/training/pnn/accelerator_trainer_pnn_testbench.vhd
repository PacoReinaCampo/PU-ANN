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
  use work.accelerator_math_vhdl_pkg.all;
  use work.accelerator_pnn_controller_vhdl_pkg.all;
  use work.accelerator_trainer_pnn_pkg.all;

-- Connect the trainer PNN stimulus to the selected test instances.

entity accelerator_trainer_pnn_testbench is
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
    ENABLE_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_TEST : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_CASE_0 : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_CASE_1 : boolean := false;

    -- Select which tests to run at elaboration.
    ENABLE_ACCELERATOR_TRAINER_LINEAR_TEST : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TRAINER_LINEAR_CASE_0 : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TRAINER_LINEAR_CASE_1 : boolean := false;

    -- MATRIX-FUNCTIONALITY
    ENABLE_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_TEST : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_CASE_0 : boolean := false;

    -- Select which numbered cases to run at elaboration.
    ENABLE_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_CASE_1 : boolean := false
  );
end accelerator_trainer_pnn_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_trainer_pnn_testbench_architecture of accelerator_trainer_pnn_testbench is

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- GLOBAL
  -- Time the stimulus and reset sequence with the test clock.
  signal clk : std_logic;
  signal rst : std_logic;

  -- VECTOR TRAINER DIFFERENTIATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_trainer_vector_differentiation : std_logic;
  signal ready_trainer_vector_differentiation : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_t_enable_trainer_vector_differentiation : std_logic;
  signal x_in_l_enable_trainer_vector_differentiation : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_t_enable_trainer_vector_differentiation : std_logic;
  signal x_out_l_enable_trainer_vector_differentiation : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal y_out_t_enable_trainer_vector_differentiation : std_logic;
  signal y_out_l_enable_trainer_vector_differentiation : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_trainer_vector_differentiation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_trainer_vector_differentiation : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Specify the bounds of the current sample sequence.
  signal length_in_trainer_vector_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_trainer_vector_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry Y samples between the controller and stimulus.
  signal y_out_trainer_vector_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- MATRIX TRAINER DIFFERENTIATION
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_trainer_matrix_differentiation : std_logic;
  signal ready_trainer_matrix_differentiation : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_t_enable_trainer_matrix_differentiation : std_logic;
  signal x_in_i_enable_trainer_matrix_differentiation : std_logic;
  signal x_in_l_enable_trainer_matrix_differentiation : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_t_enable_trainer_matrix_differentiation : std_logic;
  signal x_out_i_enable_trainer_matrix_differentiation : std_logic;
  signal x_out_l_enable_trainer_matrix_differentiation : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal y_out_t_enable_trainer_matrix_differentiation : std_logic;
  signal y_out_i_enable_trainer_matrix_differentiation : std_logic;
  signal y_out_l_enable_trainer_matrix_differentiation : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_trainer_matrix_differentiation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_trainer_matrix_differentiation : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_trainer_matrix_differentiation : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Specify the bounds of the current sample sequence.
  signal length_in_trainer_matrix_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_trainer_matrix_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry Y samples between the controller and stimulus.
  signal y_out_trainer_matrix_differentiation : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- CONTROLLER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_controller : std_logic;
  signal ready_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal w_in_l_enable_controller : std_logic;
  signal w_in_x_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal w_out_l_enable_controller : std_logic;
  signal w_out_x_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal b_in_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal b_out_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal h_out_enable_controller : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_x_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Carry W samples between the controller and stimulus.
  signal w_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal b_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry H samples between the controller and stimulus.
  signal h_out_controller : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- TRAINER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_trainer : std_logic;
  signal ready_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_t_enable_trainer : std_logic;
  signal x_in_x_enable_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_t_enable_trainer : std_logic;
  signal x_out_x_enable_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal h_in_t_enable_trainer : std_logic;
  signal h_in_l_enable_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal h_out_t_enable_trainer : std_logic;
  signal h_out_l_enable_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal w_out_l_enable_trainer : std_logic;
  signal w_out_x_enable_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal b_out_enable_trainer : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_x_in_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry W samples between the controller and stimulus.
  signal w_out_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal b_out_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- STIMULUS
  -- Drive the trainer PNN cases through the shared test signals.
  u_accelerator_trainer_pnn_stimulus : accelerator_trainer_pnn_stimulus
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

      -- VECTOR TRAINER DIFFERENTIATION
      -- CONTROL
      trainer_vector_differentiation_start => start_trainer_vector_differentiation,
      trainer_vector_differentiation_ready => ready_trainer_vector_differentiation,

      trainer_vector_differentiation_x_in_t_enable => x_in_t_enable_trainer_vector_differentiation,
      trainer_vector_differentiation_x_in_l_enable => x_in_l_enable_trainer_vector_differentiation,

      trainer_vector_differentiation_x_out_t_enable => x_out_t_enable_trainer_vector_differentiation,
      trainer_vector_differentiation_x_out_l_enable => x_out_l_enable_trainer_vector_differentiation,

      trainer_vector_differentiation_y_out_t_enable => y_out_t_enable_trainer_vector_differentiation,
      trainer_vector_differentiation_y_out_l_enable => y_out_l_enable_trainer_vector_differentiation,

      -- DATA
      trainer_vector_differentiation_size_t_in => size_t_in_trainer_vector_differentiation,
      trainer_vector_differentiation_size_l_in => size_l_in_trainer_vector_differentiation,

      trainer_vector_differentiation_length_in => length_in_trainer_vector_differentiation,

      trainer_vector_differentiation_x_in => x_in_trainer_vector_differentiation,

      trainer_vector_differentiation_y_out => y_out_trainer_vector_differentiation,

      -- MATRIX TRAINER DIFFERENTIATION
      -- CONTROL
      trainer_matrix_differentiation_start => start_trainer_matrix_differentiation,
      trainer_matrix_differentiation_ready => ready_trainer_matrix_differentiation,

      trainer_matrix_differentiation_x_in_t_enable => x_in_t_enable_trainer_matrix_differentiation,
      trainer_matrix_differentiation_x_in_i_enable => x_in_i_enable_trainer_matrix_differentiation,
      trainer_matrix_differentiation_x_in_l_enable => x_in_l_enable_trainer_matrix_differentiation,

      trainer_matrix_differentiation_x_out_t_enable => x_out_t_enable_trainer_matrix_differentiation,
      trainer_matrix_differentiation_x_out_i_enable => x_out_i_enable_trainer_matrix_differentiation,
      trainer_matrix_differentiation_x_out_l_enable => x_out_l_enable_trainer_matrix_differentiation,

      trainer_matrix_differentiation_y_out_t_enable => y_out_t_enable_trainer_matrix_differentiation,
      trainer_matrix_differentiation_y_out_i_enable => y_out_i_enable_trainer_matrix_differentiation,
      trainer_matrix_differentiation_y_out_l_enable => y_out_l_enable_trainer_matrix_differentiation,

      -- DATA
      trainer_matrix_differentiation_size_t_in => size_t_in_trainer_matrix_differentiation,
      trainer_matrix_differentiation_size_r_in => size_r_in_trainer_matrix_differentiation,
      trainer_matrix_differentiation_size_l_in => size_l_in_trainer_matrix_differentiation,

      trainer_matrix_differentiation_length_in => length_in_trainer_matrix_differentiation,

      trainer_matrix_differentiation_x_in => x_in_trainer_matrix_differentiation,

      trainer_matrix_differentiation_y_out => y_out_trainer_matrix_differentiation,

      -- TRAINER LINEAR
      -- CONTROL
      trainer_linear_start => start_trainer,
      trainer_linear_ready => ready_trainer,

      trainer_linear_x_in_t_enable => x_in_t_enable_trainer,
      trainer_linear_x_in_x_enable => x_in_x_enable_trainer,

      trainer_linear_x_out_t_enable => x_out_t_enable_trainer,
      trainer_linear_x_out_x_enable => x_out_x_enable_trainer,

      trainer_linear_h_in_t_enable => h_in_t_enable_trainer,
      trainer_linear_h_in_l_enable => h_in_l_enable_trainer,

      trainer_linear_h_out_t_enable => h_out_t_enable_trainer,
      trainer_linear_h_out_l_enable => h_out_l_enable_trainer,

      trainer_linear_w_out_l_enable => w_out_l_enable_trainer,
      trainer_linear_w_out_x_enable => w_out_x_enable_trainer,

      trainer_linear_b_out_enable => b_out_enable_trainer,

      -- DATA
      trainer_linear_size_t_in => size_t_in_trainer,
      trainer_linear_size_x_in => size_x_in_trainer,
      trainer_linear_size_l_in => size_l_in_trainer,

      trainer_linear_x_in => x_in_trainer,
      trainer_linear_h_in => h_in_trainer,

      trainer_linear_w_out => w_out_trainer,
      trainer_linear_b_out => b_out_trainer
    );

  -- VECTOR TRAINER DIFFERENTIATION

  gen_trainer_vector_differentiation : if (ENABLE_ACCELERATOR_TRAINER_VECTOR_DIFFERENTIATION_TEST) generate

    -- Connect the trainer vector differentiation path to its stimulus and response signals.
    u_trainer_vector_differentiation : accelerator_trainer_vector_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_trainer_vector_differentiation,
        ready => ready_trainer_vector_differentiation,

        x_in_t_enable => x_in_t_enable_trainer_vector_differentiation,
        x_in_l_enable => x_in_l_enable_trainer_vector_differentiation,

        x_out_t_enable => x_out_t_enable_trainer_vector_differentiation,
        x_out_l_enable => x_out_l_enable_trainer_vector_differentiation,

        y_out_t_enable => y_out_t_enable_trainer_vector_differentiation,
        y_out_l_enable => y_out_l_enable_trainer_vector_differentiation,

        -- DATA
        SIZE_T_IN => size_t_in_trainer_vector_differentiation,
        SIZE_L_IN => size_l_in_trainer_vector_differentiation,

        length_in => length_in_trainer_vector_differentiation,

        x_in => x_in_trainer_vector_differentiation,

        y_out => y_out_trainer_vector_differentiation
      );

  end generate gen_trainer_vector_differentiation;

  -- MATRIX TRAINER DIFFERENTIATION

  gen_trainer_matrix_differentiation : if (ENABLE_ACCELERATOR_TRAINER_MATRIX_DIFFERENTIATION_TEST) generate

    -- Connect the trainer matrix differentiation path to its stimulus and response signals.
    u_trainer_matrix_differentiation : accelerator_trainer_matrix_differentiation
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_trainer_matrix_differentiation,
        ready => ready_trainer_matrix_differentiation,

        x_in_t_enable => x_in_t_enable_trainer_matrix_differentiation,
        x_in_i_enable => x_in_i_enable_trainer_matrix_differentiation,
        x_in_l_enable => x_in_l_enable_trainer_matrix_differentiation,

        x_out_t_enable => x_out_t_enable_trainer_matrix_differentiation,
        x_out_i_enable => x_out_i_enable_trainer_matrix_differentiation,
        x_out_l_enable => x_out_l_enable_trainer_matrix_differentiation,

        y_out_t_enable => y_out_t_enable_trainer_matrix_differentiation,
        y_out_i_enable => y_out_i_enable_trainer_matrix_differentiation,
        y_out_l_enable => y_out_l_enable_trainer_matrix_differentiation,

        -- DATA
        SIZE_T_IN => size_t_in_trainer_matrix_differentiation,
        SIZE_R_IN => size_r_in_trainer_matrix_differentiation,
        SIZE_L_IN => size_l_in_trainer_matrix_differentiation,

        length_in => length_in_trainer_matrix_differentiation,

        x_in => x_in_trainer_matrix_differentiation,

        y_out => y_out_trainer_matrix_differentiation
      );

  end generate gen_trainer_matrix_differentiation;

  -- Elaborate the trainer PNN test path when selected.

  gen_trainer_pnn : if (ENABLE_ACCELERATOR_TRAINER_LINEAR_TEST) generate
    -- CONTROLLER LINEAR
    u_controller : accelerator_controller
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_controller,
        ready => ready_controller,

        w_in_l_enable => w_in_l_enable_controller,
        w_in_x_enable => w_in_x_enable_controller,

        w_out_l_enable => w_out_l_enable_controller,
        w_out_x_enable => w_out_x_enable_controller,

        b_in_enable => b_in_enable_controller,

        b_out_enable => b_out_enable_controller,

        x_in_enable => x_in_enable_controller,

        x_out_enable => x_out_enable_controller,

        h_out_enable => h_out_enable_controller,

        -- DATA
        SIZE_X_IN => size_x_in_controller,
        SIZE_L_IN => size_l_in_controller,

        w_in => w_in_controller,
        b_in => b_in_controller,

        x_in => x_in_controller,

        h_out => h_out_controller
      );

    -- TRAINER LINEAR
    u_trainer : accelerator_trainer
      generic map (
        DATA_SIZE    => DATA_SIZE,
        CONTROL_SIZE => CONTROL_SIZE
      )
      port map (
        -- GLOBAL
        clk => clk,
        rst => rst,

        -- CONTROL
        start => start_trainer,
        ready => ready_trainer,

        x_in_t_enable => x_in_t_enable_trainer,
        x_in_x_enable => x_in_x_enable_trainer,

        x_out_t_enable => x_out_t_enable_trainer,
        x_out_x_enable => x_out_x_enable_trainer,

        h_in_t_enable => h_in_t_enable_trainer,
        h_in_l_enable => h_in_l_enable_trainer,

        h_out_t_enable => h_out_t_enable_trainer,
        h_out_l_enable => h_out_l_enable_trainer,

        w_out_l_enable => w_out_l_enable_trainer,
        w_out_x_enable => w_out_x_enable_trainer,

        b_out_l_enable => b_out_enable_trainer,

        -- DATA
        SIZE_T_IN => size_t_in_trainer,
        SIZE_X_IN => size_x_in_trainer,
        SIZE_L_IN => size_l_in_trainer,

        x_in => x_in_trainer,
        h_in => h_in_trainer,

        w_out => w_out_trainer,
        b_out => b_out_trainer
      );

  end generate gen_trainer_pnn;

end accelerator_trainer_pnn_testbench_architecture;
