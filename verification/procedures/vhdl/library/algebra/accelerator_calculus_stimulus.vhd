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
  use work.accelerator_math_vhdl_pkg.all;
  use work.accelerator_calculus_pkg.all;

-- Drive clock, reset and start for the calculus test instances.

entity accelerator_calculus_stimulus is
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

    -- VECTOR DIFFERENTIATION
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    vector_differentiation_start : out   std_logic;
    vector_differentiation_ready : in    std_logic;

    -- Qualify input elements at the corresponding dimension boundaries.
    vector_differentiation_data_in_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    vector_differentiation_data_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    vector_differentiation_data_out_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    vector_differentiation_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_differentiation_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_differentiation_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_differentiation_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- VECTOR INTEGRATION
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    vector_integration_start : out   std_logic;
    vector_integration_ready : in    std_logic;

    -- Qualify input elements at the corresponding dimension boundaries.
    vector_integration_data_in_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    vector_integration_data_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    vector_integration_data_out_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    vector_integration_size_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_integration_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_integration_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_integration_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- VECTOR SOFTMAX
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    vector_softmax_start : out   std_logic;
    vector_softmax_ready : in    std_logic;

    -- Qualify input elements at the corresponding dimension boundaries.
    vector_softmax_data_in_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    vector_softmax_data_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    vector_softmax_data_out_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    vector_softmax_size_in  : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    vector_softmax_data_in  : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    vector_softmax_data_out : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX DIFFERENTIATION
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    matrix_differentiation_start : out   std_logic;
    matrix_differentiation_ready : in    std_logic;

    -- Select the dimension used for differentiation.
    matrix_differentiation_control : out   std_logic;

    -- Qualify input elements at the corresponding dimension boundaries.
    matrix_differentiation_data_in_i_enable : out   std_logic;
    matrix_differentiation_data_in_j_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    matrix_differentiation_data_i_enable : in    std_logic;
    matrix_differentiation_data_j_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    matrix_differentiation_data_out_i_enable : in    std_logic;
    matrix_differentiation_data_out_j_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    matrix_differentiation_size_i_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_differentiation_size_j_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_differentiation_length_i_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_differentiation_length_j_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_differentiation_data_in     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_differentiation_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX INTEGRATION
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    matrix_integration_start : out   std_logic;
    matrix_integration_ready : in    std_logic;

    -- Qualify input elements at the corresponding dimension boundaries.
    matrix_integration_data_in_i_enable : out   std_logic;
    matrix_integration_data_in_j_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    matrix_integration_data_i_enable : in    std_logic;
    matrix_integration_data_j_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    matrix_integration_data_out_i_enable : in    std_logic;
    matrix_integration_data_out_j_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    matrix_integration_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_integration_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_integration_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_integration_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_integration_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- MATRIX SOFTMAX
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    matrix_softmax_start : out   std_logic;
    matrix_softmax_ready : in    std_logic;

    -- Qualify input elements at the corresponding dimension boundaries.
    matrix_softmax_data_in_i_enable : out   std_logic;
    matrix_softmax_data_in_j_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    matrix_softmax_data_i_enable : in    std_logic;
    matrix_softmax_data_j_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    matrix_softmax_data_out_i_enable : in    std_logic;
    matrix_softmax_data_out_j_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    matrix_softmax_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_softmax_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    matrix_softmax_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    matrix_softmax_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- TENSOR DIFFERENTIATION
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    tensor_differentiation_start : out   std_logic;
    tensor_differentiation_ready : in    std_logic;

    -- Select the dimension used for differentiation.
    tensor_differentiation_control : out   std_logic_vector(1 downto 0);

    -- Qualify input elements at the corresponding dimension boundaries.
    tensor_differentiation_data_in_i_enable : out   std_logic;
    tensor_differentiation_data_in_j_enable : out   std_logic;
    tensor_differentiation_data_in_k_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    tensor_differentiation_data_i_enable : in    std_logic;
    tensor_differentiation_data_j_enable : in    std_logic;
    tensor_differentiation_data_k_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    tensor_differentiation_data_out_i_enable : in    std_logic;
    tensor_differentiation_data_out_j_enable : in    std_logic;
    tensor_differentiation_data_out_k_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    tensor_differentiation_size_i_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_differentiation_size_j_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_differentiation_size_k_in   : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_differentiation_length_i_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_differentiation_length_j_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_differentiation_length_k_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_differentiation_data_in     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_differentiation_data_out    : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- TENSOR INTEGRATION
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    tensor_integration_start : out   std_logic;
    tensor_integration_ready : in    std_logic;

    -- Qualify input elements at the corresponding dimension boundaries.
    tensor_integration_data_in_i_enable : out   std_logic;
    tensor_integration_data_in_j_enable : out   std_logic;
    tensor_integration_data_in_k_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    tensor_integration_data_i_enable : in    std_logic;
    tensor_integration_data_j_enable : in    std_logic;
    tensor_integration_data_k_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    tensor_integration_data_out_i_enable : in    std_logic;
    tensor_integration_data_out_j_enable : in    std_logic;
    tensor_integration_data_out_k_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    tensor_integration_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integration_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integration_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_integration_length_in : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_integration_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_integration_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- TENSOR SOFTMAX
    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    tensor_softmax_start : out   std_logic;
    tensor_softmax_ready : in    std_logic;

    -- Qualify input elements at the corresponding dimension boundaries.
    tensor_softmax_data_in_i_enable : out   std_logic;
    tensor_softmax_data_in_j_enable : out   std_logic;
    tensor_softmax_data_in_k_enable : out   std_logic;

    -- Qualify sample elements at the corresponding dimension boundaries.
    tensor_softmax_data_i_enable : in    std_logic;
    tensor_softmax_data_j_enable : in    std_logic;
    tensor_softmax_data_k_enable : in    std_logic;

    -- Qualify output elements at the corresponding dimension boundaries.
    tensor_softmax_data_out_i_enable : in    std_logic;
    tensor_softmax_data_out_j_enable : in    std_logic;
    tensor_softmax_data_out_k_enable : in    std_logic;

    -- DATA
    -- Specify the bounds of the current sample sequence.
    tensor_softmax_size_i_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_softmax_size_j_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_softmax_size_k_in : out   std_logic_vector(CONTROL_SIZE - 1 downto 0);
    tensor_softmax_data_in   : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    tensor_softmax_data_out  : in    std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_calculus_stimulus;

-- Sequence input samples and observe the completion controls.

architecture accelerator_calculus_stimulus_architecture of accelerator_calculus_stimulus is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Define the interval between consecutive clock cycles.
  constant PERIOD : time := 10 ns;

  -- Allow time for the test sequence to settle.
  constant WAITING : time := 50 ns;
  constant WORKING : time := 1 ms;

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- LOOP
  -- Track the current position in the input sequence.
  signal index_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_k_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- GLOBAL
  -- Use the local clock to time stimulus transitions.
  signal clk_int : std_logic;
  signal rst_int : std_logic;

  -- CONTROL
  -- Coordinate operation launch and completion with the test driver.
  signal start_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- clk generation
  p_clock : process
  begin

    clk_int <= '1';
    wait for PERIOD / 2;

    clk_int <= '0';
    wait for PERIOD / 2;

  end process p_clock;

  clk <= clk_int;

  -- rst generation
  p_reset : process
  begin

    rst_int <= '0';
    wait for WAITING;

    rst_int <= '1';
    wait for WORKING;

  end process p_reset;

  rst <= rst_int;

  -- start generation
  p_start : process
  begin

    start_int <= '0';
    wait for WAITING;

    start_int <= '1';
    wait for PERIOD;

    start_int <= '0';
    wait for WORKING;

  end process p_start;

  -- VECTOR-FUNCTIONALITY
  vector_differentiation_start <= start_int;
  vector_integration_start     <= start_int;
  vector_softmax_start         <= start_int;

  -- MATRIX-FUNCTIONALITY
  matrix_differentiation_start <= start_int;
  matrix_integration_start     <= start_int;
  matrix_softmax_start         <= start_int;

  -- TENSOR-FUNCTIONALITY
  tensor_differentiation_start <= start_int;
  tensor_integration_start     <= start_int;
  tensor_softmax_start         <= start_int;

  ------------------------------------------------------------------------------
  -- STIMULUS
  ------------------------------------------------------------------------------

  -- Sequence the test inputs and collect results.
  p_main_test : process
  begin

    if (STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_TEST                      ";
      -------------------------------------------------------------------

      -- DATA
      vector_differentiation_size_in   <= THREE_CONTROL;
      vector_differentiation_length_in <= TWO_DATA;

      if (STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE 0                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_differentiation_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_DIFFERENTIATION_FIRST_RUN : loop

          if (vector_differentiation_data_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_differentiation_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_differentiation_data_in_enable <= '1';

            -- DATA
            vector_differentiation_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_differentiation_data_enable = '1' or vector_differentiation_start = '1') and (unsigned(index_i_loop) < unsigned(vector_differentiation_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_differentiation_data_in_enable <= '1';

            -- DATA
            vector_differentiation_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_differentiation_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_DIFFERENTIATION_FIRST_RUN when vector_differentiation_ready = '1';

        end loop VECTOR_DIFFERENTIATION_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_DIFFERENTIATION_CASE 1                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_differentiation_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_DIFFERENTIATION_SECOND_RUN : loop

          if ((vector_differentiation_data_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_differentiation_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_differentiation_data_in_enable <= '1';

            -- DATA
            vector_differentiation_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_differentiation_data_enable = '1') or (vector_differentiation_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_differentiation_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_differentiation_data_in_enable <= '1';

            -- DATA
            vector_differentiation_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_differentiation_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_DIFFERENTIATION_SECOND_RUN when vector_differentiation_ready = '1';

        end loop VECTOR_DIFFERENTIATION_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_TEST                          ";
      -------------------------------------------------------------------

      -- DATA
      vector_integration_size_in   <= THREE_CONTROL;
      vector_integration_length_in <= TWO_DATA;

      if (STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE 0                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_integration_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_INTEGRATION_FIRST_RUN : loop

          if (vector_integration_data_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_integration_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integration_data_in_enable <= '1';

            -- DATA
            vector_integration_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_integration_data_enable = '1' or vector_integration_start = '1') and (unsigned(index_i_loop) < unsigned(vector_integration_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integration_data_in_enable <= '1';

            -- DATA
            vector_integration_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_integration_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_INTEGRATION_FIRST_RUN when vector_integration_ready = '1';

        end loop VECTOR_INTEGRATION_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_INTEGRATION_CASE 1                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_integration_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_INTEGRATION_SECOND_RUN : loop

          if ((vector_integration_data_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_integration_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integration_data_in_enable <= '1';

            -- DATA
            vector_integration_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_integration_data_enable = '1') or (vector_integration_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_integration_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_integration_data_in_enable <= '1';

            -- DATA
            vector_integration_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_integration_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_INTEGRATION_SECOND_RUN when vector_integration_ready = '1';

        end loop VECTOR_INTEGRATION_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_VECTOR_SOFTMAX_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_VECTOR_SOFTMAX_TEST                              ";
      -------------------------------------------------------------------

      -- DATA
      vector_softmax_size_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_VECTOR_SOFTMAX_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_SOFTMAX_CASE 0                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_softmax_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_SOFTMAX_FIRST_RUN : loop

          if (vector_softmax_data_enable = '1' and (unsigned(index_i_loop) = unsigned(vector_softmax_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_softmax_data_in_enable <= '1';

            -- DATA
            vector_softmax_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif ((vector_softmax_data_enable = '1' or vector_softmax_start = '1') and (unsigned(index_i_loop) < unsigned(vector_softmax_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_softmax_data_in_enable <= '1';

            -- DATA
            vector_softmax_data_in <= VECTOR_SAMPLE_A(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_softmax_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_SOFTMAX_FIRST_RUN when vector_softmax_ready = '1';

        end loop VECTOR_SOFTMAX_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_VECTOR_SOFTMAX_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_VECTOR_SOFTMAX_CASE 1                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        vector_softmax_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;

        VECTOR_SOFTMAX_SECOND_RUN : loop

          if ((vector_softmax_data_enable = '1') and (unsigned(index_i_loop) = unsigned(vector_softmax_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_softmax_data_in_enable <= '1';

            -- DATA
            vector_softmax_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= ZERO_CONTROL;
          elsif (((vector_softmax_data_enable = '1') or (vector_softmax_start = '1')) and (unsigned(index_i_loop) < unsigned(vector_softmax_size_in) - unsigned(ONE_CONTROL))) then
            -- CONTROL
            vector_softmax_data_in_enable <= '1';

            -- DATA
            vector_softmax_data_in <= VECTOR_SAMPLE_B(to_integer(unsigned(index_i_loop)));

            -- LOOP
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
          else
            -- CONTROL
            vector_softmax_data_in_enable <= '0';
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit VECTOR_SOFTMAX_SECOND_RUN when vector_softmax_ready = '1';

        end loop VECTOR_SOFTMAX_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_TEST                      ";
      -------------------------------------------------------------------

      -- DATA
      matrix_differentiation_size_i_in <= FOUR_CONTROL;
      matrix_differentiation_size_j_in <= FOUR_CONTROL;

      matrix_differentiation_length_i_in <= TWO_DATA;
      matrix_differentiation_length_j_in <= TWO_DATA;

      if (STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE 0                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- CONTROL
        matrix_differentiation_control <= '0';

        -- DATA
        matrix_differentiation_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_DIFFERENTIATION_FIRST_RUN : loop

          if (matrix_differentiation_data_i_enable = '1' and matrix_differentiation_data_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_differentiation_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_differentiation_data_in_i_enable <= '1';
            matrix_differentiation_data_in_j_enable <= '1';
          elsif (matrix_differentiation_data_i_enable = '1' and matrix_differentiation_data_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_differentiation_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_differentiation_data_in_i_enable <= '1';
            matrix_differentiation_data_in_j_enable <= '1';
          elsif (matrix_differentiation_data_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_differentiation_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_differentiation_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_differentiation_data_in_i_enable <= '0';
            matrix_differentiation_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_differentiation_data_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_differentiation_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_differentiation_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_differentiation_data_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_differentiation_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_differentiation_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_differentiation_data_j_enable = '1' or matrix_differentiation_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_differentiation_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_DIFFERENTIATION_FIRST_RUN when matrix_differentiation_ready = '1';

        end loop MATRIX_DIFFERENTIATION_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_DIFFERENTIATION_CASE 1                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_differentiation_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_DIFFERENTIATION_SECOND_RUN : loop

          if (matrix_differentiation_data_i_enable = '1' and matrix_differentiation_data_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_differentiation_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_differentiation_data_in_i_enable <= '1';
            matrix_differentiation_data_in_j_enable <= '1';
          elsif (matrix_differentiation_data_i_enable = '1' and matrix_differentiation_data_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_differentiation_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_differentiation_data_in_i_enable <= '1';
            matrix_differentiation_data_in_j_enable <= '1';
          elsif (matrix_differentiation_data_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_differentiation_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_differentiation_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_differentiation_data_in_i_enable <= '0';
            matrix_differentiation_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_differentiation_data_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_differentiation_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_differentiation_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_differentiation_data_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_differentiation_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_differentiation_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_differentiation_data_j_enable = '1' or matrix_differentiation_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_differentiation_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_DIFFERENTIATION_SECOND_RUN when matrix_differentiation_ready = '1';

        end loop MATRIX_DIFFERENTIATION_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_TEST                          ";
      -------------------------------------------------------------------

      -- DATA
      matrix_integration_size_i_in <= FOUR_CONTROL;
      matrix_integration_size_j_in <= FOUR_CONTROL;

      matrix_integration_length_in <= TWO_DATA;

      if (STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE 0                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_integration_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_INTEGRATION_FIRST_RUN : loop

          if (matrix_integration_data_i_enable = '1' and matrix_integration_data_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integration_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integration_data_in_i_enable <= '1';
            matrix_integration_data_in_j_enable <= '1';
          elsif (matrix_integration_data_i_enable = '1' and matrix_integration_data_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integration_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integration_data_in_i_enable <= '1';
            matrix_integration_data_in_j_enable <= '1';
          elsif (matrix_integration_data_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integration_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integration_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_integration_data_in_i_enable <= '0';
            matrix_integration_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_integration_data_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_integration_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integration_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_integration_data_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_integration_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integration_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_integration_data_j_enable = '1' or matrix_integration_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_integration_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_INTEGRATION_FIRST_RUN when matrix_integration_ready = '1';

        end loop MATRIX_INTEGRATION_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_INTEGRATION_CASE 1                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_integration_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_INTEGRATION_SECOND_RUN : loop

          if (matrix_integration_data_i_enable = '1' and matrix_integration_data_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integration_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integration_data_in_i_enable <= '1';
            matrix_integration_data_in_j_enable <= '1';
          elsif (matrix_integration_data_i_enable = '1' and matrix_integration_data_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integration_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integration_data_in_i_enable <= '1';
            matrix_integration_data_in_j_enable <= '1';
          elsif (matrix_integration_data_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_integration_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_integration_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_integration_data_in_i_enable <= '0';
            matrix_integration_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_integration_data_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_integration_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integration_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_integration_data_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_integration_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_integration_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_integration_data_j_enable = '1' or matrix_integration_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_integration_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_INTEGRATION_SECOND_RUN when matrix_integration_ready = '1';

        end loop MATRIX_INTEGRATION_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_MATRIX_SOFTMAX_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_MATRIX_SOFTMAX_TEST                              ";
      -------------------------------------------------------------------

      -- DATA
      matrix_softmax_size_i_in <= FOUR_CONTROL;
      matrix_softmax_size_j_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_MATRIX_SOFTMAX_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_SOFTMAX_CASE 0                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_softmax_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_SOFTMAX_FIRST_RUN : loop

          if (matrix_softmax_data_i_enable = '1' and matrix_softmax_data_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_softmax_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_softmax_data_in_i_enable <= '1';
            matrix_softmax_data_in_j_enable <= '1';
          elsif (matrix_softmax_data_i_enable = '1' and matrix_softmax_data_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_softmax_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_softmax_data_in_i_enable <= '1';
            matrix_softmax_data_in_j_enable <= '1';
          elsif (matrix_softmax_data_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_softmax_data_in <= MATRIX_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_softmax_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_softmax_data_in_i_enable <= '0';
            matrix_softmax_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_softmax_data_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_softmax_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_softmax_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_softmax_data_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_softmax_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_softmax_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_softmax_data_j_enable = '1' or matrix_softmax_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_softmax_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_SOFTMAX_FIRST_RUN when matrix_softmax_ready = '1';

        end loop MATRIX_SOFTMAX_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_MATRIX_SOFTMAX_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_MATRIX_SOFTMAX_CASE 1                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        matrix_softmax_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;

        MATRIX_SOFTMAX_SECOND_RUN : loop

          if (matrix_softmax_data_i_enable = '1' and matrix_softmax_data_j_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_softmax_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_softmax_data_in_i_enable <= '1';
            matrix_softmax_data_in_j_enable <= '1';
          elsif (matrix_softmax_data_i_enable = '1' and matrix_softmax_data_j_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_softmax_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_softmax_data_in_i_enable <= '1';
            matrix_softmax_data_in_j_enable <= '1';
          elsif (matrix_softmax_data_j_enable = '1' and unsigned(index_j_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            matrix_softmax_data_in <= MATRIX_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- CONTROL
            matrix_softmax_data_in_j_enable <= '1';
          else
            -- CONTROL
            matrix_softmax_data_in_i_enable <= '0';
            matrix_softmax_data_in_j_enable <= '0';
          end if;

          -- LOOP
          if (matrix_softmax_data_j_enable = '1' and (unsigned(index_i_loop) = unsigned(matrix_softmax_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_softmax_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
          elsif (matrix_softmax_data_j_enable = '1' and (unsigned(index_i_loop) < unsigned(matrix_softmax_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(matrix_softmax_size_j_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
          elsif ((matrix_softmax_data_j_enable = '1' or matrix_softmax_start = '1') and (unsigned(index_j_loop) < unsigned(matrix_softmax_size_j_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit MATRIX_SOFTMAX_SECOND_RUN when matrix_softmax_ready = '1';

        end loop MATRIX_SOFTMAX_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_TEST                      ";
      -------------------------------------------------------------------

      -- DATA
      tensor_differentiation_size_i_in <= FOUR_CONTROL;
      tensor_differentiation_size_j_in <= FOUR_CONTROL;
      tensor_differentiation_size_k_in <= FOUR_CONTROL;

      tensor_differentiation_length_i_in <= TWO_DATA;
      tensor_differentiation_length_j_in <= TWO_DATA;
      tensor_differentiation_length_k_in <= TWO_DATA;

      if (STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE 0                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- CONTROL
        tensor_differentiation_control <= "01";

        -- DATA
        tensor_differentiation_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_DIFFERENTIATION_FIRST_RUN : loop

          if (tensor_differentiation_data_i_enable = '1' and tensor_differentiation_data_j_enable = '1' and tensor_differentiation_data_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_differentiation_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_differentiation_data_in_i_enable <= '1';
            tensor_differentiation_data_in_j_enable <= '1';
            tensor_differentiation_data_in_k_enable <= '1';
          elsif (tensor_differentiation_data_i_enable = '1' and tensor_differentiation_data_j_enable = '1' and tensor_differentiation_data_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_differentiation_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_differentiation_data_in_i_enable <= '1';
            tensor_differentiation_data_in_j_enable <= '1';
            tensor_differentiation_data_in_k_enable <= '1';
          elsif (tensor_differentiation_data_j_enable = '1' and tensor_differentiation_data_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_differentiation_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_differentiation_data_in_j_enable <= '1';
            tensor_differentiation_data_in_k_enable <= '1';
          elsif (tensor_differentiation_data_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_differentiation_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_differentiation_data_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_differentiation_data_in_i_enable <= '0';
            tensor_differentiation_data_in_j_enable <= '0';
            tensor_differentiation_data_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_differentiation_data_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_differentiation_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_differentiation_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_differentiation_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_differentiation_data_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_differentiation_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_differentiation_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_differentiation_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_differentiation_data_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_differentiation_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_differentiation_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_differentiation_data_k_enable = '1' or tensor_differentiation_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_differentiation_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_DIFFERENTIATION_FIRST_RUN when tensor_differentiation_ready = '1';

        end loop TENSOR_DIFFERENTIATION_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_DIFFERENTIATION_CASE 1                    ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_differentiation_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_DIFFERENTIATION_SECOND_RUN : loop

          if (tensor_differentiation_data_i_enable = '1' and tensor_differentiation_data_j_enable = '1' and tensor_differentiation_data_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_differentiation_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_differentiation_data_in_i_enable <= '1';
            tensor_differentiation_data_in_j_enable <= '1';
            tensor_differentiation_data_in_k_enable <= '1';
          elsif (tensor_differentiation_data_i_enable = '1' and tensor_differentiation_data_j_enable = '1' and tensor_differentiation_data_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_differentiation_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_differentiation_data_in_i_enable <= '1';
            tensor_differentiation_data_in_j_enable <= '1';
            tensor_differentiation_data_in_k_enable <= '1';
          elsif (tensor_differentiation_data_j_enable = '1' and tensor_differentiation_data_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_differentiation_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_differentiation_data_in_j_enable <= '1';
            tensor_differentiation_data_in_k_enable <= '1';
          elsif (tensor_differentiation_data_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_differentiation_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_differentiation_data_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_differentiation_data_in_i_enable <= '0';
            tensor_differentiation_data_in_j_enable <= '0';
            tensor_differentiation_data_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_differentiation_data_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_differentiation_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_differentiation_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_differentiation_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_differentiation_data_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_differentiation_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_differentiation_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_differentiation_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_differentiation_data_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_differentiation_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_differentiation_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_differentiation_data_k_enable = '1' or tensor_differentiation_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_differentiation_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_DIFFERENTIATION_SECOND_RUN when tensor_differentiation_ready = '1';

        end loop TENSOR_DIFFERENTIATION_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_TEST                          ";
      -------------------------------------------------------------------

      -- DATA
      tensor_integration_size_i_in <= FOUR_CONTROL;
      tensor_integration_size_j_in <= FOUR_CONTROL;
      tensor_integration_size_k_in <= FOUR_CONTROL;

      tensor_integration_length_in <= TWO_DATA;

      if (STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE 0                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_integration_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_INTEGRATION_FIRST_RUN : loop

          if (tensor_integration_data_i_enable = '1' and tensor_integration_data_j_enable = '1' and tensor_integration_data_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integration_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integration_data_in_i_enable <= '1';
            tensor_integration_data_in_j_enable <= '1';
            tensor_integration_data_in_k_enable <= '1';
          elsif (tensor_integration_data_i_enable = '1' and tensor_integration_data_j_enable = '1' and tensor_integration_data_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integration_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integration_data_in_i_enable <= '1';
            tensor_integration_data_in_j_enable <= '1';
            tensor_integration_data_in_k_enable <= '1';
          elsif (tensor_integration_data_j_enable = '1' and tensor_integration_data_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integration_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integration_data_in_j_enable <= '1';
            tensor_integration_data_in_k_enable <= '1';
          elsif (tensor_integration_data_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integration_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integration_data_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_integration_data_in_i_enable <= '0';
            tensor_integration_data_in_j_enable <= '0';
            tensor_integration_data_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_integration_data_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_integration_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integration_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integration_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integration_data_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_integration_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integration_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integration_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integration_data_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_integration_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integration_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_integration_data_k_enable = '1' or tensor_integration_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_integration_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_INTEGRATION_FIRST_RUN when tensor_integration_ready = '1';

        end loop TENSOR_INTEGRATION_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_INTEGRATION_CASE 1                        ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_integration_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_INTEGRATION_SECOND_RUN : loop

          if (tensor_integration_data_i_enable = '1' and tensor_integration_data_j_enable = '1' and tensor_integration_data_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integration_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integration_data_in_i_enable <= '1';
            tensor_integration_data_in_j_enable <= '1';
            tensor_integration_data_in_k_enable <= '1';
          elsif (tensor_integration_data_i_enable = '1' and tensor_integration_data_j_enable = '1' and tensor_integration_data_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integration_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integration_data_in_i_enable <= '1';
            tensor_integration_data_in_j_enable <= '1';
            tensor_integration_data_in_k_enable <= '1';
          elsif (tensor_integration_data_j_enable = '1' and tensor_integration_data_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integration_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integration_data_in_j_enable <= '1';
            tensor_integration_data_in_k_enable <= '1';
          elsif (tensor_integration_data_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_integration_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_integration_data_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_integration_data_in_i_enable <= '0';
            tensor_integration_data_in_j_enable <= '0';
            tensor_integration_data_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_integration_data_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_integration_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integration_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integration_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integration_data_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_integration_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_integration_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integration_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_integration_data_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_integration_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_integration_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_integration_data_k_enable = '1' or tensor_integration_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_integration_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_INTEGRATION_SECOND_RUN when tensor_integration_ready = '1';

        end loop TENSOR_INTEGRATION_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    if (STIMULUS_ACCELERATOR_TENSOR_SOFTMAX_TEST) then
      -------------------------------------------------------------------
      MONITOR_TEST <= "STIMULUS_ACCELERATOR_TENSOR_SOFTMAX_TEST                              ";
      -------------------------------------------------------------------

      -- DATA
      tensor_softmax_size_i_in <= FOUR_CONTROL;
      tensor_softmax_size_j_in <= FOUR_CONTROL;
      tensor_softmax_size_k_in <= FOUR_CONTROL;

      if (STIMULUS_ACCELERATOR_TENSOR_SOFTMAX_CASE_0) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_SOFTMAX_CASE 0                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_softmax_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_SOFTMAX_FIRST_RUN : loop

          if (tensor_softmax_data_i_enable = '1' and tensor_softmax_data_j_enable = '1' and tensor_softmax_data_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_softmax_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_softmax_data_in_i_enable <= '1';
            tensor_softmax_data_in_j_enable <= '1';
            tensor_softmax_data_in_k_enable <= '1';
          elsif (tensor_softmax_data_i_enable = '1' and tensor_softmax_data_j_enable = '1' and tensor_softmax_data_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_softmax_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_softmax_data_in_i_enable <= '1';
            tensor_softmax_data_in_j_enable <= '1';
            tensor_softmax_data_in_k_enable <= '1';
          elsif (tensor_softmax_data_j_enable = '1' and tensor_softmax_data_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_softmax_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_softmax_data_in_j_enable <= '1';
            tensor_softmax_data_in_k_enable <= '1';
          elsif (tensor_softmax_data_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_softmax_data_in <= TENSOR_SAMPLE_A(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_softmax_data_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_softmax_data_in_i_enable <= '0';
            tensor_softmax_data_in_j_enable <= '0';
            tensor_softmax_data_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_softmax_data_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_softmax_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_softmax_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_softmax_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_softmax_data_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_softmax_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_softmax_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_softmax_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_softmax_data_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_softmax_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_softmax_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_softmax_data_k_enable = '1' or tensor_softmax_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_softmax_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_SOFTMAX_FIRST_RUN when tensor_softmax_ready = '1';

        end loop TENSOR_SOFTMAX_FIRST_RUN;

      end if;

      if (STIMULUS_ACCELERATOR_TENSOR_SOFTMAX_CASE_1) then
        -------------------------------------------------------------------
        MONITOR_CASE <= "STIMULUS_ACCELERATOR_TENSOR_SOFTMAX_CASE 1                            ";
        -------------------------------------------------------------------

        -- INITIAL CONDITIONS
        -- DATA
        tensor_softmax_data_in <= ZERO_DATA;

        -- LOOP
        index_i_loop <= ZERO_CONTROL;
        index_j_loop <= ZERO_CONTROL;
        index_k_loop <= ZERO_CONTROL;

        TENSOR_SOFTMAX_SECOND_RUN : loop

          if (tensor_softmax_data_i_enable = '1' and tensor_softmax_data_j_enable = '1' and tensor_softmax_data_k_enable = '1' and unsigned(index_i_loop) = unsigned(ZERO_CONTROL) and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_softmax_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_softmax_data_in_i_enable <= '1';
            tensor_softmax_data_in_j_enable <= '1';
            tensor_softmax_data_in_k_enable <= '1';
          elsif (tensor_softmax_data_i_enable = '1' and tensor_softmax_data_j_enable = '1' and tensor_softmax_data_k_enable = '1' and unsigned(index_j_loop) = unsigned(ZERO_CONTROL) and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_softmax_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_softmax_data_in_i_enable <= '1';
            tensor_softmax_data_in_j_enable <= '1';
            tensor_softmax_data_in_k_enable <= '1';
          elsif (tensor_softmax_data_j_enable = '1' and tensor_softmax_data_k_enable = '1' and unsigned(index_k_loop) = unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_softmax_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_softmax_data_in_j_enable <= '1';
            tensor_softmax_data_in_k_enable <= '1';
          elsif (tensor_softmax_data_k_enable = '1' and unsigned(index_k_loop) > unsigned(ZERO_CONTROL)) then
            -- DATA
            tensor_softmax_data_in <= TENSOR_SAMPLE_B(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)), to_integer(unsigned(index_k_loop)));

            -- CONTROL
            tensor_softmax_data_in_k_enable <= '1';
          else
            -- CONTROL
            tensor_softmax_data_in_i_enable <= '0';
            tensor_softmax_data_in_j_enable <= '0';
            tensor_softmax_data_in_k_enable <= '0';
          end if;

          -- LOOP
          if (tensor_softmax_data_k_enable = '1' and (unsigned(index_i_loop) = unsigned(tensor_softmax_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_softmax_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_softmax_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_softmax_data_k_enable = '1' and (unsigned(index_i_loop) < unsigned(tensor_softmax_size_i_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(tensor_softmax_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_softmax_size_k_in) - unsigned(ONE_CONTROL))) then
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
          elsif (tensor_softmax_data_k_enable = '1' and (unsigned(index_j_loop) < unsigned(tensor_softmax_size_j_in) - unsigned(ONE_CONTROL)) and (unsigned(index_k_loop) = unsigned(tensor_softmax_size_k_in) - unsigned(ONE_CONTROL))) then
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));
            index_k_loop <= ZERO_CONTROL;
          elsif ((tensor_softmax_data_k_enable = '1' or tensor_softmax_start = '1') and (unsigned(index_k_loop) < unsigned(tensor_softmax_size_k_in) - unsigned(ONE_CONTROL))) then
            index_k_loop <= std_logic_vector(unsigned(index_k_loop) + unsigned(ONE_CONTROL));
          end if;

          -- GLOBAL
          wait until rising_edge(clk_int);

          -- CONTROL
          exit TENSOR_SOFTMAX_SECOND_RUN when tensor_softmax_ready = '1';

        end loop TENSOR_SOFTMAX_SECOND_RUN;

      end if;

      wait for WORKING;
    end if;

    -- Signal the end of the simulation sequence.
    a_end_of_test : assert false
      report "END OF TEST"
      severity failure;

  end process p_main_test;

end architecture accelerator_calculus_stimulus_architecture;
