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
  use work.accelerator_lstm_controller_vhdl_pkg.all;
  use work.accelerator_trainer_lstm_pkg.all;

-- Connect the trainer LSTM stimulus to the selected test instances.

entity accelerator_trainer_lstm_testbench is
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
end accelerator_trainer_lstm_testbench;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_trainer_lstm_testbench_architecture of accelerator_trainer_lstm_testbench is

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- GLOBAL
  -- Time the stimulus and reset sequence with the test clock.
  signal clk : std_logic;
  signal rst : std_logic;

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
  signal k_in_i_enable_controller : std_logic;
  signal k_in_l_enable_controller : std_logic;
  signal k_in_k_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal k_out_i_enable_controller : std_logic;
  signal k_out_l_enable_controller : std_logic;
  signal k_out_k_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal d_in_i_enable_controller : std_logic;
  signal d_in_l_enable_controller : std_logic;
  signal d_in_m_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal d_out_i_enable_controller : std_logic;
  signal d_out_l_enable_controller : std_logic;
  signal d_out_m_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal u_in_l_enable_controller : std_logic;
  signal u_in_p_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal u_out_l_enable_controller : std_logic;
  signal u_out_p_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal v_in_l_enable_controller : std_logic;
  signal v_in_s_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal v_out_l_enable_controller : std_logic;
  signal v_out_s_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal b_in_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal b_out_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal r_in_i_enable_controller : std_logic;
  signal r_in_k_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal r_out_i_enable_controller : std_logic;
  signal r_out_k_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal rho_in_i_enable_controller : std_logic;
  signal rho_in_m_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal rho_out_i_enable_controller : std_logic;
  signal rho_out_m_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal xi_in_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal xi_out_enable_controller : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal h_in_enable_controller : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal h_out_enable_controller : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_x_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_controller : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Carry W samples between the controller and stimulus.
  signal w_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal d_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal k_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal u_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal v_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal b_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_controller   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_controller   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_controller : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_controller  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_controller   : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry H samples between the controller and stimulus.
  signal h_out_controller : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- ACTIVATION TRAINER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_activation_trainer : std_logic;
  signal ready_activation_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_t_enable_activation_trainer : std_logic;
  signal x_in_x_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_t_enable_activation_trainer : std_logic;
  signal x_out_x_enable_activation_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal r_in_t_enable_activation_trainer : std_logic;
  signal r_in_i_enable_activation_trainer : std_logic;
  signal r_in_k_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal r_out_t_enable_activation_trainer : std_logic;
  signal r_out_i_enable_activation_trainer : std_logic;
  signal r_out_k_enable_activation_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal rho_in_t_enable_activation_trainer : std_logic;
  signal rho_in_i_enable_activation_trainer : std_logic;
  signal rho_in_m_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal rho_out_t_enable_activation_trainer : std_logic;
  signal rho_out_i_enable_activation_trainer : std_logic;
  signal rho_out_m_enable_activation_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal xi_in_t_enable_activation_trainer : std_logic;
  signal xi_in_s_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal xi_out_t_enable_activation_trainer : std_logic;
  signal xi_out_s_enable_activation_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal h_in_t_enable_activation_trainer : std_logic;
  signal h_in_l_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal h_out_t_enable_activation_trainer : std_logic;
  signal h_out_l_enable_activation_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal a_in_t_enable_activation_trainer : std_logic;
  signal a_in_l_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal a_out_t_enable_activation_trainer : std_logic;
  signal a_out_l_enable_activation_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal i_in_t_enable_activation_trainer : std_logic;
  signal i_in_l_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal i_out_t_enable_activation_trainer : std_logic;
  signal i_out_l_enable_activation_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal s_in_t_enable_activation_trainer : std_logic;
  signal s_in_l_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal s_out_t_enable_activation_trainer : std_logic;
  signal s_out_l_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal w_out_l_enable_activation_trainer : std_logic;
  signal w_out_x_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal k_out_i_enable_activation_trainer : std_logic;
  signal k_out_l_enable_activation_trainer : std_logic;
  signal k_out_k_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal d_out_i_enable_activation_trainer : std_logic;
  signal d_out_l_enable_activation_trainer : std_logic;
  signal d_out_m_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal u_out_l_enable_activation_trainer : std_logic;
  signal u_out_p_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal v_out_l_enable_activation_trainer : std_logic;
  signal v_out_s_enable_activation_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal b_out_l_enable_activation_trainer : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_activation_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_x_in_activation_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_activation_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_activation_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_activation_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_activation_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_activation_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_activation_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_activation_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_activation_trainer  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_activation_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Supply input samples for the selected processing step.
  signal a_in_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal i_in_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal s_in_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry W samples between the controller and stimulus.
  signal w_out_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal d_out_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal k_out_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal u_out_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal v_out_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal b_out_activation_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- INPUT TRAINER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_input_trainer : std_logic;
  signal ready_input_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_t_enable_input_trainer : std_logic;
  signal x_in_x_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_t_enable_input_trainer : std_logic;
  signal x_out_x_enable_input_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal r_in_t_enable_input_trainer : std_logic;
  signal r_in_i_enable_input_trainer : std_logic;
  signal r_in_k_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal r_out_t_enable_input_trainer : std_logic;
  signal r_out_i_enable_input_trainer : std_logic;
  signal r_out_k_enable_input_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal rho_in_t_enable_input_trainer : std_logic;
  signal rho_in_i_enable_input_trainer : std_logic;
  signal rho_in_m_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal rho_out_t_enable_input_trainer : std_logic;
  signal rho_out_i_enable_input_trainer : std_logic;
  signal rho_out_m_enable_input_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal xi_in_t_enable_input_trainer : std_logic;
  signal xi_in_s_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal xi_out_t_enable_input_trainer : std_logic;
  signal xi_out_s_enable_input_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal h_in_t_enable_input_trainer : std_logic;
  signal h_in_l_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal h_out_t_enable_input_trainer : std_logic;
  signal h_out_l_enable_input_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal a_in_t_enable_input_trainer : std_logic;
  signal a_in_l_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal a_out_t_enable_input_trainer : std_logic;
  signal a_out_l_enable_input_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal i_in_t_enable_input_trainer : std_logic;
  signal i_in_l_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal i_out_t_enable_input_trainer : std_logic;
  signal i_out_l_enable_input_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal s_in_t_enable_input_trainer : std_logic;
  signal s_in_l_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal s_out_t_enable_input_trainer : std_logic;
  signal s_out_l_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal w_out_l_enable_input_trainer : std_logic;
  signal w_out_x_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal k_out_i_enable_input_trainer : std_logic;
  signal k_out_l_enable_input_trainer : std_logic;
  signal k_out_k_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal d_out_i_enable_input_trainer : std_logic;
  signal d_out_l_enable_input_trainer : std_logic;
  signal d_out_m_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal u_out_l_enable_input_trainer : std_logic;
  signal u_out_p_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal v_out_l_enable_input_trainer : std_logic;
  signal v_out_s_enable_input_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal b_out_l_enable_input_trainer : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_input_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_x_in_input_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_input_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_input_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_input_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_input_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_input_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_input_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_input_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_input_trainer  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_input_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Supply input samples for the selected processing step.
  signal a_in_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal i_in_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal s_in_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry W samples between the controller and stimulus.
  signal w_out_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal d_out_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal k_out_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal u_out_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal v_out_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal b_out_input_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- OUTPUT TRAINER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_output_trainer : std_logic;
  signal ready_output_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_t_enable_output_trainer : std_logic;
  signal x_in_x_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_t_enable_output_trainer : std_logic;
  signal x_out_x_enable_output_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal r_in_t_enable_output_trainer : std_logic;
  signal r_in_i_enable_output_trainer : std_logic;
  signal r_in_k_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal r_out_t_enable_output_trainer : std_logic;
  signal r_out_i_enable_output_trainer : std_logic;
  signal r_out_k_enable_output_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal rho_in_t_enable_output_trainer : std_logic;
  signal rho_in_i_enable_output_trainer : std_logic;
  signal rho_in_m_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal rho_out_t_enable_output_trainer : std_logic;
  signal rho_out_i_enable_output_trainer : std_logic;
  signal rho_out_m_enable_output_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal xi_in_t_enable_output_trainer : std_logic;
  signal xi_in_s_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal xi_out_t_enable_output_trainer : std_logic;
  signal xi_out_s_enable_output_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal h_in_t_enable_output_trainer : std_logic;
  signal h_in_l_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal h_out_t_enable_output_trainer : std_logic;
  signal h_out_l_enable_output_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal a_in_t_enable_output_trainer : std_logic;
  signal a_in_l_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal a_out_t_enable_output_trainer : std_logic;
  signal a_out_l_enable_output_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal o_in_t_enable_output_trainer : std_logic;
  signal o_in_l_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal o_out_t_enable_output_trainer : std_logic;
  signal o_out_l_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal w_out_l_enable_output_trainer : std_logic;
  signal w_out_x_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal k_out_i_enable_output_trainer : std_logic;
  signal k_out_l_enable_output_trainer : std_logic;
  signal k_out_k_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal d_out_i_enable_output_trainer : std_logic;
  signal d_out_l_enable_output_trainer : std_logic;
  signal d_out_m_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal u_out_l_enable_output_trainer : std_logic;
  signal u_out_p_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal v_out_l_enable_output_trainer : std_logic;
  signal v_out_s_enable_output_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal b_out_l_enable_output_trainer : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_output_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_x_in_output_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_output_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_output_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_output_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_output_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_output_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_output_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_output_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_output_trainer  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_output_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Observe the output samples returned by the selected path.
  signal a_in_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal o_in_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry W samples between the controller and stimulus.
  signal w_out_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal d_out_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal k_out_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal u_out_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal v_out_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal b_out_output_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- FORGET TRAINER
  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_forget_trainer : std_logic;
  signal ready_forget_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal x_in_t_enable_forget_trainer : std_logic;
  signal x_in_x_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal x_out_t_enable_forget_trainer : std_logic;
  signal x_out_x_enable_forget_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal r_in_t_enable_forget_trainer : std_logic;
  signal r_in_i_enable_forget_trainer : std_logic;
  signal r_in_k_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal r_out_t_enable_forget_trainer : std_logic;
  signal r_out_i_enable_forget_trainer : std_logic;
  signal r_out_k_enable_forget_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal rho_in_t_enable_forget_trainer : std_logic;
  signal rho_in_i_enable_forget_trainer : std_logic;
  signal rho_in_m_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal rho_out_t_enable_forget_trainer : std_logic;
  signal rho_out_i_enable_forget_trainer : std_logic;
  signal rho_out_m_enable_forget_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal xi_in_t_enable_forget_trainer : std_logic;
  signal xi_in_s_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal xi_out_t_enable_forget_trainer : std_logic;
  signal xi_out_s_enable_forget_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal h_in_t_enable_forget_trainer : std_logic;
  signal h_in_l_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal h_out_t_enable_forget_trainer : std_logic;
  signal h_out_l_enable_forget_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal f_in_t_enable_forget_trainer : std_logic;
  signal f_in_l_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal f_out_t_enable_forget_trainer : std_logic;
  signal f_out_l_enable_forget_trainer : std_logic;

  -- Qualify input elements at the corresponding dimension boundaries.
  signal s_in_t_enable_forget_trainer : std_logic;
  signal s_in_l_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal s_out_t_enable_forget_trainer : std_logic;
  signal s_out_l_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal w_out_l_enable_forget_trainer : std_logic;
  signal w_out_x_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal k_out_i_enable_forget_trainer : std_logic;
  signal k_out_l_enable_forget_trainer : std_logic;
  signal k_out_k_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal d_out_i_enable_forget_trainer : std_logic;
  signal d_out_l_enable_forget_trainer : std_logic;
  signal d_out_m_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal u_out_l_enable_forget_trainer : std_logic;
  signal u_out_p_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal v_out_l_enable_forget_trainer : std_logic;
  signal v_out_s_enable_forget_trainer : std_logic;

  -- Qualify output elements at the corresponding dimension boundaries.
  signal b_out_l_enable_forget_trainer : std_logic;

  -- DATA
  -- Specify the bounds of the current sample sequence.
  signal size_t_in_forget_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_x_in_forget_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_w_in_forget_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_l_in_forget_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_r_in_forget_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_s_in_forget_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal size_m_in_forget_trainer : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Carry X samples between the controller and stimulus.
  signal x_in_forget_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal r_in_forget_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal rho_in_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal xi_in_forget_trainer  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal h_in_forget_trainer   : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Supply input samples for the selected processing step.
  signal f_in_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal s_in_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- Carry W samples between the controller and stimulus.
  signal w_out_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal d_out_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal k_out_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal u_out_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal v_out_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal b_out_forget_trainer : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- STIMULUS
  -- Drive the trainer LSTM cases through the shared test signals.
  u_accelerator_trainer_lstm_stimulus : accelerator_trainer_lstm_stimulus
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

      -- CONTROL
      accelerator_trainer_lstm_start => start_controller,
      accelerator_trainer_lstm_ready => ready_controller,

      accelerator_trainer_lstm_w_in_l_enable => w_in_l_enable_controller,
      accelerator_trainer_lstm_w_in_x_enable => w_in_x_enable_controller,

      accelerator_trainer_lstm_w_out_l_enable => w_out_l_enable_controller,
      accelerator_trainer_lstm_w_out_x_enable => w_out_x_enable_controller,

      accelerator_trainer_lstm_k_in_i_enable => k_in_i_enable_controller,
      accelerator_trainer_lstm_k_in_l_enable => k_in_l_enable_controller,
      accelerator_trainer_lstm_k_in_k_enable => k_in_k_enable_controller,

      accelerator_trainer_lstm_k_out_i_enable => k_out_i_enable_controller,
      accelerator_trainer_lstm_k_out_l_enable => k_out_l_enable_controller,
      accelerator_trainer_lstm_k_out_k_enable => k_out_k_enable_controller,

      accelerator_trainer_lstm_d_in_i_enable => d_in_i_enable_controller,
      accelerator_trainer_lstm_d_in_l_enable => d_in_l_enable_controller,
      accelerator_trainer_lstm_d_in_m_enable => d_in_m_enable_controller,

      accelerator_trainer_lstm_d_out_i_enable => d_out_i_enable_controller,
      accelerator_trainer_lstm_d_out_l_enable => d_out_l_enable_controller,
      accelerator_trainer_lstm_d_out_m_enable => d_out_m_enable_controller,

      accelerator_trainer_lstm_u_in_l_enable => u_in_l_enable_controller,
      accelerator_trainer_lstm_u_in_p_enable => u_in_p_enable_controller,

      accelerator_trainer_lstm_u_out_l_enable => u_out_l_enable_controller,
      accelerator_trainer_lstm_u_out_p_enable => u_out_p_enable_controller,

      accelerator_trainer_lstm_v_in_l_enable => v_in_l_enable_controller,
      accelerator_trainer_lstm_v_in_s_enable => v_in_s_enable_controller,

      accelerator_trainer_lstm_v_out_l_enable => v_out_l_enable_controller,
      accelerator_trainer_lstm_v_out_s_enable => v_out_s_enable_controller,

      accelerator_trainer_lstm_b_in_enable => b_in_enable_controller,

      accelerator_trainer_lstm_b_out_enable => b_out_enable_controller,

      accelerator_trainer_lstm_x_in_enable => x_in_enable_controller,

      accelerator_trainer_lstm_x_out_enable => x_out_enable_controller,

      accelerator_trainer_lstm_r_in_i_enable => r_in_i_enable_controller,
      accelerator_trainer_lstm_r_in_k_enable => r_in_k_enable_controller,

      accelerator_trainer_lstm_r_out_i_enable => r_out_i_enable_controller,
      accelerator_trainer_lstm_r_out_k_enable => r_out_k_enable_controller,

      accelerator_trainer_lstm_rho_in_i_enable => rho_in_i_enable_controller,
      accelerator_trainer_lstm_rho_in_m_enable => rho_in_m_enable_controller,

      accelerator_trainer_lstm_rho_out_i_enable => rho_out_i_enable_controller,
      accelerator_trainer_lstm_rho_out_m_enable => rho_out_m_enable_controller,

      accelerator_trainer_lstm_xi_in_enable => xi_in_enable_controller,

      accelerator_trainer_lstm_xi_out_enable => xi_out_enable_controller,

      accelerator_trainer_lstm_h_in_enable => h_in_enable_controller,

      accelerator_trainer_lstm_h_out_enable => h_out_enable_controller,

      -- DATA
      accelerator_trainer_lstm_size_x_in => size_x_in_controller,
      accelerator_trainer_lstm_size_w_in => size_w_in_controller,
      accelerator_trainer_lstm_size_l_in => size_l_in_controller,
      accelerator_trainer_lstm_size_r_in => size_r_in_controller,
      accelerator_trainer_lstm_size_s_in => size_s_in_controller,
      accelerator_trainer_lstm_size_m_in => size_m_in_controller,

      accelerator_trainer_lstm_w_in => w_in_controller,
      accelerator_trainer_lstm_d_in => d_in_controller,
      accelerator_trainer_lstm_k_in => k_in_controller,
      accelerator_trainer_lstm_u_in => u_in_controller,
      accelerator_trainer_lstm_v_in => v_in_controller,
      accelerator_trainer_lstm_b_in => b_in_controller,

      accelerator_trainer_lstm_x_in   => x_in_controller,
      accelerator_trainer_lstm_r_in   => r_in_controller,
      accelerator_trainer_lstm_rho_in => rho_in_controller,
      accelerator_trainer_lstm_xi_in  => xi_in_controller,
      accelerator_trainer_lstm_h_in   => h_in_controller,

      accelerator_trainer_lstm_h_out => h_out_controller
    );

  -- CONTROLLER
  -- Connect the controller path to its stimulus and response signals.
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

      k_in_i_enable => k_in_i_enable_controller,
      k_in_l_enable => k_in_l_enable_controller,
      k_in_k_enable => k_in_k_enable_controller,

      k_out_i_enable => k_out_i_enable_controller,
      k_out_l_enable => k_out_l_enable_controller,
      k_out_k_enable => k_out_k_enable_controller,

      d_in_i_enable => d_in_i_enable_controller,
      d_in_l_enable => d_in_l_enable_controller,
      d_in_m_enable => d_in_m_enable_controller,

      d_out_i_enable => d_out_i_enable_controller,
      d_out_l_enable => d_out_l_enable_controller,
      d_out_m_enable => d_out_m_enable_controller,

      u_in_l_enable => u_in_l_enable_controller,
      u_in_p_enable => u_in_p_enable_controller,

      u_out_l_enable => u_out_l_enable_controller,
      u_out_p_enable => u_out_p_enable_controller,

      v_in_l_enable => v_in_l_enable_controller,
      v_in_s_enable => v_in_s_enable_controller,

      v_out_l_enable => v_out_l_enable_controller,
      v_out_s_enable => v_out_s_enable_controller,

      b_in_enable => b_in_enable_controller,

      b_out_enable => b_out_enable_controller,

      x_in_enable => x_in_enable_controller,

      x_out_enable => x_out_enable_controller,

      r_in_i_enable => r_in_i_enable_controller,
      r_in_k_enable => r_in_k_enable_controller,

      r_out_i_enable => r_out_i_enable_controller,
      r_out_k_enable => r_out_k_enable_controller,

      rho_in_i_enable => rho_in_i_enable_controller,
      rho_in_m_enable => rho_in_m_enable_controller,

      rho_out_i_enable => rho_out_i_enable_controller,
      rho_out_m_enable => rho_out_m_enable_controller,

      xi_in_enable => xi_in_enable_controller,

      xi_out_enable => xi_out_enable_controller,

      h_in_enable => h_in_enable_controller,

      h_out_enable => h_out_enable_controller,

      -- DATA
      SIZE_X_IN => size_x_in_controller,
      SIZE_W_IN => size_w_in_controller,
      SIZE_L_IN => size_l_in_controller,
      SIZE_R_IN => size_r_in_controller,
      SIZE_S_IN => size_s_in_controller,
      SIZE_M_IN => size_m_in_controller,

      w_in => w_in_controller,
      d_in => d_in_controller,
      k_in => k_in_controller,
      u_in => u_in_controller,
      v_in => v_in_controller,
      b_in => b_in_controller,

      x_in   => x_in_controller,
      r_in   => r_in_controller,
      rho_in => rho_in_controller,
      xi_in  => xi_in_controller,
      h_in   => h_in_controller,

      h_out => h_out_controller
    );

  -- ACTIVATION TRAINER
  u_activation_trainer : accelerator_activation_trainer
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_activation_trainer,
      ready => ready_activation_trainer,

      x_in_t_enable => x_in_t_enable_activation_trainer,
      x_in_x_enable => x_in_x_enable_activation_trainer,

      x_out_t_enable => x_out_t_enable_activation_trainer,
      x_out_x_enable => x_out_x_enable_activation_trainer,

      r_in_t_enable => r_in_t_enable_activation_trainer,
      r_in_i_enable => r_in_i_enable_activation_trainer,
      r_in_k_enable => r_in_k_enable_activation_trainer,

      r_out_t_enable => r_out_t_enable_activation_trainer,
      r_out_i_enable => r_out_i_enable_activation_trainer,
      r_out_k_enable => r_out_k_enable_activation_trainer,

      rho_in_t_enable => rho_in_t_enable_activation_trainer,
      rho_in_i_enable => rho_in_i_enable_activation_trainer,
      rho_in_m_enable => rho_in_m_enable_activation_trainer,

      rho_out_t_enable => rho_out_t_enable_activation_trainer,
      rho_out_i_enable => rho_out_i_enable_activation_trainer,
      rho_out_m_enable => rho_out_m_enable_activation_trainer,

      xi_in_t_enable => xi_in_t_enable_activation_trainer,
      xi_in_s_enable => xi_in_s_enable_activation_trainer,

      xi_out_t_enable => xi_out_t_enable_activation_trainer,
      xi_out_s_enable => xi_out_s_enable_activation_trainer,

      h_in_t_enable => h_in_t_enable_activation_trainer,
      h_in_l_enable => h_in_l_enable_activation_trainer,

      h_out_t_enable => h_out_t_enable_activation_trainer,
      h_out_l_enable => h_out_l_enable_activation_trainer,

      a_in_t_enable => a_in_t_enable_activation_trainer,
      a_in_l_enable => a_in_l_enable_activation_trainer,

      a_out_t_enable => a_out_t_enable_activation_trainer,
      a_out_l_enable => a_out_l_enable_activation_trainer,

      i_in_t_enable => i_in_t_enable_activation_trainer,
      i_in_l_enable => i_in_l_enable_activation_trainer,

      i_out_t_enable => i_out_t_enable_activation_trainer,
      i_out_l_enable => i_out_l_enable_activation_trainer,

      s_in_t_enable => s_in_t_enable_activation_trainer,
      s_in_l_enable => s_in_l_enable_activation_trainer,

      s_out_t_enable => s_out_t_enable_activation_trainer,
      s_out_l_enable => s_out_l_enable_activation_trainer,

      w_out_l_enable => w_out_l_enable_activation_trainer,
      w_out_x_enable => w_out_x_enable_activation_trainer,

      k_out_i_enable => k_out_i_enable_activation_trainer,
      k_out_l_enable => k_out_l_enable_activation_trainer,
      k_out_k_enable => k_out_k_enable_activation_trainer,

      d_out_i_enable => d_out_i_enable_activation_trainer,
      d_out_l_enable => d_out_l_enable_activation_trainer,
      d_out_m_enable => d_out_m_enable_activation_trainer,

      u_out_l_enable => u_out_l_enable_activation_trainer,
      u_out_p_enable => u_out_p_enable_activation_trainer,

      v_out_l_enable => v_out_l_enable_activation_trainer,
      v_out_s_enable => v_out_s_enable_activation_trainer,

      b_out_l_enable => b_out_l_enable_activation_trainer,

      -- DATA
      SIZE_T_IN => size_t_in_activation_trainer,
      SIZE_X_IN => size_x_in_activation_trainer,
      SIZE_W_IN => size_w_in_activation_trainer,
      SIZE_L_IN => size_l_in_activation_trainer,
      SIZE_R_IN => size_r_in_activation_trainer,
      SIZE_S_IN => size_s_in_activation_trainer,
      SIZE_M_IN => size_m_in_activation_trainer,

      x_in   => x_in_activation_trainer,
      r_in   => r_in_activation_trainer,
      rho_in => rho_in_activation_trainer,
      xi_in  => xi_in_activation_trainer,
      h_in   => h_in_activation_trainer,

      a_in => a_in_activation_trainer,
      i_in => i_in_activation_trainer,
      s_in => s_in_activation_trainer,

      w_out => w_out_activation_trainer,
      d_out => d_out_activation_trainer,
      k_out => k_out_activation_trainer,
      u_out => u_out_activation_trainer,
      v_out => v_out_activation_trainer,
      b_out => b_out_activation_trainer
    );

  -- INPUT TRAINER
  u_input_trainer : accelerator_input_trainer
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_input_trainer,
      ready => ready_input_trainer,

      x_in_t_enable => x_in_t_enable_input_trainer,
      x_in_x_enable => x_in_x_enable_input_trainer,

      x_out_t_enable => x_out_t_enable_input_trainer,
      x_out_x_enable => x_out_x_enable_input_trainer,

      r_in_t_enable => r_in_t_enable_input_trainer,
      r_in_i_enable => r_in_i_enable_input_trainer,
      r_in_k_enable => r_in_k_enable_input_trainer,

      r_out_t_enable => r_out_t_enable_input_trainer,
      r_out_i_enable => r_out_i_enable_input_trainer,
      r_out_k_enable => r_out_k_enable_input_trainer,

      rho_in_t_enable => rho_in_t_enable_input_trainer,
      rho_in_i_enable => rho_in_i_enable_input_trainer,
      rho_in_m_enable => rho_in_m_enable_input_trainer,

      rho_out_t_enable => rho_out_t_enable_input_trainer,
      rho_out_i_enable => rho_out_i_enable_input_trainer,
      rho_out_m_enable => rho_out_m_enable_input_trainer,

      xi_in_t_enable => xi_in_t_enable_input_trainer,
      xi_in_s_enable => xi_in_s_enable_input_trainer,

      xi_out_t_enable => xi_out_t_enable_input_trainer,
      xi_out_s_enable => xi_out_s_enable_input_trainer,

      h_in_t_enable => h_in_t_enable_input_trainer,
      h_in_l_enable => h_in_l_enable_input_trainer,

      h_out_t_enable => h_out_t_enable_input_trainer,
      h_out_l_enable => h_out_l_enable_input_trainer,

      a_in_t_enable => a_in_t_enable_input_trainer,
      a_in_l_enable => a_in_l_enable_input_trainer,

      a_out_t_enable => a_out_t_enable_input_trainer,
      a_out_l_enable => a_out_l_enable_input_trainer,

      i_in_t_enable => i_in_t_enable_input_trainer,
      i_in_l_enable => i_in_l_enable_input_trainer,

      i_out_t_enable => i_out_t_enable_input_trainer,
      i_out_l_enable => i_out_l_enable_input_trainer,

      s_in_t_enable => s_in_t_enable_input_trainer,
      s_in_l_enable => s_in_l_enable_input_trainer,

      s_out_t_enable => s_out_t_enable_input_trainer,
      s_out_l_enable => s_out_l_enable_input_trainer,

      w_out_l_enable => w_out_l_enable_input_trainer,
      w_out_x_enable => w_out_x_enable_input_trainer,

      k_out_i_enable => k_out_i_enable_input_trainer,
      k_out_l_enable => k_out_l_enable_input_trainer,
      k_out_k_enable => k_out_k_enable_input_trainer,

      d_out_i_enable => d_out_i_enable_input_trainer,
      d_out_l_enable => d_out_l_enable_input_trainer,
      d_out_m_enable => d_out_m_enable_input_trainer,

      u_out_l_enable => u_out_l_enable_input_trainer,
      u_out_p_enable => u_out_p_enable_input_trainer,

      v_out_l_enable => v_out_l_enable_input_trainer,
      v_out_s_enable => v_out_s_enable_input_trainer,

      b_out_l_enable => b_out_l_enable_input_trainer,

      -- DATA
      SIZE_T_IN => size_t_in_input_trainer,
      SIZE_X_IN => size_x_in_input_trainer,
      SIZE_W_IN => size_w_in_input_trainer,
      SIZE_L_IN => size_l_in_input_trainer,
      SIZE_R_IN => size_r_in_input_trainer,
      SIZE_S_IN => size_s_in_input_trainer,
      SIZE_M_IN => size_m_in_input_trainer,

      x_in   => x_in_input_trainer,
      r_in   => r_in_input_trainer,
      rho_in => rho_in_input_trainer,
      xi_in  => xi_in_input_trainer,
      h_in   => h_in_input_trainer,

      a_in => a_in_input_trainer,
      i_in => i_in_input_trainer,
      s_in => s_in_input_trainer,

      w_out => w_out_input_trainer,
      d_out => d_out_input_trainer,
      k_out => k_out_input_trainer,
      u_out => u_out_input_trainer,
      v_out => v_out_input_trainer,
      b_out => b_out_input_trainer
    );

  -- OUTPUT TRAINER
  u_output_trainer : accelerator_output_trainer
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_output_trainer,
      ready => ready_output_trainer,

      x_in_t_enable => x_in_t_enable_output_trainer,
      x_in_x_enable => x_in_x_enable_output_trainer,

      x_out_t_enable => x_out_t_enable_output_trainer,
      x_out_x_enable => x_out_x_enable_output_trainer,

      r_in_t_enable => r_in_t_enable_output_trainer,
      r_in_i_enable => r_in_i_enable_output_trainer,
      r_in_k_enable => r_in_k_enable_output_trainer,

      r_out_t_enable => r_out_t_enable_output_trainer,
      r_out_i_enable => r_out_i_enable_output_trainer,
      r_out_k_enable => r_out_k_enable_output_trainer,

      rho_in_t_enable => rho_in_t_enable_output_trainer,
      rho_in_i_enable => rho_in_i_enable_output_trainer,
      rho_in_m_enable => rho_in_m_enable_output_trainer,

      rho_out_t_enable => rho_out_t_enable_output_trainer,
      rho_out_i_enable => rho_out_i_enable_output_trainer,
      rho_out_m_enable => rho_out_m_enable_output_trainer,

      xi_in_t_enable => xi_in_t_enable_output_trainer,
      xi_in_s_enable => xi_in_s_enable_output_trainer,

      xi_out_t_enable => xi_out_t_enable_output_trainer,
      xi_out_s_enable => xi_out_s_enable_output_trainer,

      h_in_t_enable => h_in_t_enable_output_trainer,
      h_in_l_enable => h_in_l_enable_output_trainer,

      h_out_t_enable => h_out_t_enable_output_trainer,
      h_out_l_enable => h_out_l_enable_output_trainer,

      a_in_t_enable => a_in_t_enable_output_trainer,
      a_in_l_enable => a_in_l_enable_output_trainer,

      a_out_t_enable => a_out_t_enable_output_trainer,
      a_out_l_enable => a_out_l_enable_output_trainer,

      o_in_t_enable => o_in_t_enable_output_trainer,
      o_in_l_enable => o_in_l_enable_output_trainer,

      o_out_t_enable => o_out_t_enable_output_trainer,
      o_out_l_enable => o_out_l_enable_output_trainer,

      w_out_l_enable => w_out_l_enable_output_trainer,
      w_out_x_enable => w_out_x_enable_output_trainer,

      k_out_i_enable => k_out_i_enable_output_trainer,
      k_out_l_enable => k_out_l_enable_output_trainer,
      k_out_k_enable => k_out_k_enable_output_trainer,

      d_out_i_enable => d_out_i_enable_output_trainer,
      d_out_l_enable => d_out_l_enable_output_trainer,
      d_out_m_enable => d_out_m_enable_output_trainer,

      u_out_l_enable => u_out_l_enable_output_trainer,
      u_out_p_enable => u_out_p_enable_output_trainer,

      v_out_l_enable => v_out_l_enable_output_trainer,
      v_out_s_enable => v_out_s_enable_output_trainer,

      b_out_l_enable => b_out_l_enable_output_trainer,

      -- DATA
      SIZE_T_IN => size_t_in_output_trainer,
      SIZE_X_IN => size_x_in_output_trainer,
      SIZE_W_IN => size_w_in_output_trainer,
      SIZE_L_IN => size_l_in_output_trainer,
      SIZE_R_IN => size_r_in_output_trainer,
      SIZE_S_IN => size_s_in_output_trainer,
      SIZE_M_IN => size_m_in_output_trainer,

      x_in   => x_in_output_trainer,
      r_in   => r_in_output_trainer,
      rho_in => rho_in_output_trainer,
      xi_in  => xi_in_output_trainer,
      h_in   => h_in_output_trainer,

      a_in => a_in_output_trainer,
      o_in => o_in_output_trainer,

      w_out => w_out_output_trainer,
      d_out => d_out_output_trainer,
      k_out => k_out_output_trainer,
      u_out => u_out_output_trainer,
      v_out => v_out_output_trainer,
      b_out => b_out_output_trainer
    );

  -- -- FORGET TRAINER
  u_forget_trainer : accelerator_forget_trainer
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_forget_trainer,
      ready => ready_forget_trainer,

      x_in_t_enable => x_in_t_enable_forget_trainer,
      x_in_x_enable => x_in_x_enable_forget_trainer,

      x_out_t_enable => x_out_t_enable_forget_trainer,
      x_out_x_enable => x_out_x_enable_forget_trainer,

      r_in_t_enable => r_in_t_enable_forget_trainer,
      r_in_i_enable => r_in_i_enable_forget_trainer,
      r_in_k_enable => r_in_k_enable_forget_trainer,

      r_out_t_enable => r_out_t_enable_forget_trainer,
      r_out_i_enable => r_out_i_enable_forget_trainer,
      r_out_k_enable => r_out_k_enable_forget_trainer,

      rho_in_t_enable => rho_in_t_enable_forget_trainer,
      rho_in_i_enable => rho_in_i_enable_forget_trainer,
      rho_in_m_enable => rho_in_m_enable_forget_trainer,

      rho_out_t_enable => rho_out_t_enable_forget_trainer,
      rho_out_i_enable => rho_out_i_enable_forget_trainer,
      rho_out_m_enable => rho_out_m_enable_forget_trainer,

      xi_in_t_enable => xi_in_t_enable_forget_trainer,
      xi_in_s_enable => xi_in_s_enable_forget_trainer,

      xi_out_t_enable => xi_out_t_enable_forget_trainer,
      xi_out_s_enable => xi_out_s_enable_forget_trainer,

      h_in_t_enable => h_in_t_enable_forget_trainer,
      h_in_l_enable => h_in_l_enable_forget_trainer,

      h_out_t_enable => h_out_t_enable_forget_trainer,
      h_out_l_enable => h_out_l_enable_forget_trainer,

      f_in_t_enable => f_in_t_enable_forget_trainer,
      f_in_l_enable => f_in_l_enable_forget_trainer,

      f_out_t_enable => f_out_t_enable_forget_trainer,
      f_out_l_enable => f_out_l_enable_forget_trainer,

      s_in_t_enable => s_in_t_enable_forget_trainer,
      s_in_l_enable => s_in_l_enable_forget_trainer,

      s_out_t_enable => s_out_t_enable_forget_trainer,
      s_out_l_enable => s_out_l_enable_forget_trainer,

      w_out_l_enable => w_out_l_enable_forget_trainer,
      w_out_x_enable => w_out_x_enable_forget_trainer,

      k_out_i_enable => k_out_i_enable_forget_trainer,
      k_out_l_enable => k_out_l_enable_forget_trainer,
      k_out_k_enable => k_out_k_enable_forget_trainer,

      d_out_i_enable => d_out_i_enable_forget_trainer,
      d_out_l_enable => d_out_l_enable_forget_trainer,
      d_out_m_enable => d_out_m_enable_forget_trainer,

      u_out_l_enable => u_out_l_enable_forget_trainer,
      u_out_p_enable => u_out_p_enable_forget_trainer,

      v_out_l_enable => v_out_l_enable_forget_trainer,
      v_out_s_enable => v_out_s_enable_forget_trainer,

      b_out_l_enable => b_out_l_enable_forget_trainer,

      -- DATA
      SIZE_T_IN => size_t_in_forget_trainer,
      SIZE_X_IN => size_x_in_forget_trainer,
      SIZE_W_IN => size_w_in_forget_trainer,
      SIZE_L_IN => size_l_in_forget_trainer,
      SIZE_R_IN => size_r_in_forget_trainer,
      SIZE_S_IN => size_s_in_forget_trainer,
      SIZE_M_IN => size_m_in_forget_trainer,

      x_in   => x_in_forget_trainer,
      r_in   => r_in_forget_trainer,
      rho_in => rho_in_forget_trainer,
      xi_in  => xi_in_forget_trainer,
      h_in   => h_in_forget_trainer,

      f_in => f_in_forget_trainer,
      s_in => s_in_forget_trainer,

      w_out => w_out_forget_trainer,
      d_out => d_out_forget_trainer,
      k_out => k_out_forget_trainer,
      u_out => u_out_forget_trainer,
      v_out => v_out_forget_trainer,
      b_out => b_out_forget_trainer
    );

end accelerator_trainer_lstm_testbench_architecture;
