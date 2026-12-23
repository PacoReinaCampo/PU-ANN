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
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;
  use work.model_lstm_controller_vhdl_pkg.all;

-- Update the state gate vector for the convolutional LSTM controller.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity model_state_gate_vector is
  generic (
    -- Word and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- Processing clock and reset.
    clk : in    std_logic;
    rst : in    std_logic;

    -- Request an operation and indicate completion.
    start : in    std_logic;
    ready : out   std_logic;

    i_in_enable : in    std_logic; -- for l in 0 to L-1
    f_in_enable : in    std_logic; -- for l in 0 to L-1
    a_in_enable : in    std_logic; -- for l in 0 to L-1

    i_out_enable : out   std_logic; -- for l in 0 to L-1
    f_out_enable : out   std_logic; -- for l in 0 to L-1
    a_out_enable : out   std_logic; -- for l in 0 to L-1

    s_in_enable : in    std_logic; -- for l in 0 to L-1

    s_out_enable : out   std_logic; -- for l in 0 to L-1

    -- Number of elements along the L axis.
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Cell state and associated gate operands.
    s_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    i_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    f_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Updated cell state word.
    s_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_state_gate_vector;

-- Coordinate cell input collection and output transfers with separate state machines.

architecture model_state_gate_vector_urchitecture of model_state_gate_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Inputs:
  -- A_IN [L]
  -- I_IN [L]
  -- F_IN [L]
  -- S_IN [L]

  -- Outputs:
  -- S_OUT [L]

  -- States:
  -- INPUT_L_STATE, CLEAN_IN_L_STATE

  -- OUTPUT_L_STATE, CLEAN_OUT_L_STATE

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type controller_in_fsm_t is (
    STATE_STARTER, -- STEP 0
    STATE_INPUT,   -- STEP 1
    STATE_CLEAN    -- STEP 2
  );

  -- Transfer phases for the S output stream.

  type controller_s_out_fsm_t is (
    STATE_STARTER_S_OUT, -- STEP 0
    STATE_CLEAN_S_OUT_L, -- STEP 1
    STATE_OUTPUT_S_OUT_L -- STEP 2
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_in_fsm_int : controller_in_fsm_t;

  -- Output stream control state.
  signal controller_s_out_fsm_int : controller_s_out_fsm_t;

  -- Cell state and associated gate inputs.
  signal vector_s_in_int : vector_buffer;
  signal vector_i_in_int : vector_buffer;
  signal vector_f_in_int : vector_buffer;
  signal vector_a_in_int : vector_buffer;

  -- Buffered result words for the output stream.
  signal vector_s_out_int : vector_buffer;

  -- Control Internal
  signal index_l_in_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Current S stream position.
  signal index_l_s_out_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Input transfer flags retained by the controller.
  signal data_s_in_enable_int : std_logic;
  signal data_i_in_enable_int : std_logic;
  signal data_f_in_enable_int : std_logic;
  signal data_a_in_enable_int : std_logic;

  -- Input transfer flags retained by the controller.
  signal data_in_enable_int : std_logic;

  -- Separate handshake drivers for cell state transfers.
  signal s_out_enable_in_driver    : std_logic;
  signal s_out_enable_s_out_driver : std_logic;

begin

  s_out_enable <= s_out_enable_in_driver or s_out_enable_s_out_driver;

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- s(t;l) = f(t;l) o s(t-1;l) + i(t;l) o a(t;l)

  -- s(t=0;l) = 0

  -- Collect the enabled inputs before evaluating the next output.
  p_in_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_in_fsm_int <= STATE_STARTER;

      -- Control Outputs
      s_out_enable_in_driver <= '0';
      i_out_enable           <= '0';
      f_out_enable           <= '0';
      a_out_enable           <= '0';

      -- Control Internal
      index_l_in_loop <= ZERO_CONTROL;

      data_s_in_enable_int <= '0';
      data_i_in_enable_int <= '0';
      data_f_in_enable_int <= '0';
      data_a_in_enable_int <= '0';

      data_in_enable_int <= '0';
    elsif (rising_edge(clk)) then

      case controller_in_fsm_int is

        when STATE_STARTER => -- STEP 0

          if (start = '1') then
            -- Control Outputs
            s_out_enable_in_driver <= '1';
            i_out_enable           <= '1';
            f_out_enable           <= '1';
            a_out_enable           <= '1';

            -- Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_s_in_enable_int <= '0';
            data_i_in_enable_int <= '0';
            data_f_in_enable_int <= '0';
            data_a_in_enable_int <= '0';

            data_in_enable_int <= '0';

            -- FSM Control
            controller_in_fsm_int <= STATE_INPUT;
          else
            -- Control Outputs
            s_out_enable_in_driver <= '0';
            i_out_enable           <= '0';
            f_out_enable           <= '0';
            a_out_enable           <= '0';
          end if;

        when STATE_INPUT => -- STEP 1 i,f,a

          if (s_in_enable = '1') then
            -- Data Inputs
            vector_s_in_int(to_integer(unsigned(index_l_in_loop))) <= s_in;

            -- Control Internal
            data_s_in_enable_int <= '1';
          end if;

          if (i_in_enable = '1') then
            -- Data Inputs
            vector_i_in_int(to_integer(unsigned(index_l_in_loop))) <= i_in;

            -- Control Internal
            data_i_in_enable_int <= '1';
          end if;

          if (f_in_enable = '1') then
            -- Data Inputs
            vector_f_in_int(to_integer(unsigned(index_l_in_loop))) <= f_in;

            -- Control Internal
            data_f_in_enable_int <= '1';
          end if;

          if (a_in_enable = '1') then
            -- Data Inputs
            vector_a_in_int(to_integer(unsigned(index_l_in_loop))) <= a_in;

            -- Control Internal
            data_a_in_enable_int <= '1';
          end if;

          -- Control Outputs
          s_out_enable_in_driver <= '0';
          i_out_enable           <= '0';
          f_out_enable           <= '0';
          a_out_enable           <= '0';

          if (data_s_in_enable_int = '1' and data_i_in_enable_int = '1' and data_f_in_enable_int = '1' and data_a_in_enable_int = '1') then
            -- Control Internal
            data_s_in_enable_int <= '0';
            data_i_in_enable_int <= '0';
            data_f_in_enable_int <= '0';
            data_a_in_enable_int <= '0';

            -- FSM Control
            controller_in_fsm_int <= STATE_CLEAN;
          end if;

        when STATE_CLEAN => -- STEP 2

          if (unsigned(index_l_in_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            s_out_enable_in_driver <= '1';
            i_out_enable           <= '1';
            f_out_enable           <= '1';
            a_out_enable           <= '1';

            -- Control Internal
            index_l_in_loop <= ZERO_CONTROL;

            data_in_enable_int <= '1';

            -- FSM Control
            controller_in_fsm_int <= STATE_STARTER;
          elsif (unsigned(index_l_in_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            i_out_enable           <= '1';
            s_out_enable_in_driver <= '1';
            f_out_enable           <= '1';
            a_out_enable           <= '1';

            -- Control Internal
            index_l_in_loop <= std_logic_vector(unsigned(index_l_in_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_in_fsm_int <= STATE_INPUT;
          end if;

        when others =>

          -- FSM Control
          controller_in_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_in_fsm;

  -- Stream buffered S results and indicate completion.
  p_s_out_fsm : process (clk, rst)
  begin

    if (rst = '0') then
      controller_s_out_fsm_int <= STATE_STARTER_S_OUT;

      -- Data Outputs
      s_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      s_out_enable_s_out_driver <= '0';

      -- Control Internal
      index_l_s_out_loop <= ZERO_CONTROL;
    elsif (rising_edge(clk)) then

      case controller_s_out_fsm_int is

        when STATE_STARTER_S_OUT => -- STEP 0

          if (data_in_enable_int = '1') then
            -- Data Internal
            vector_s_out_int <= function_model_state_convolutional_gate_vector (
                                                                                size_x_in      => size_l_in,
                                                                                size_w_in      => size_l_in,
                                                                                size_l_in      => size_l_in,
                                                                                size_r_in      => size_l_in,
                                                                                size_s_in      => size_l_in,
                                                                                size_m_in      => size_l_in,

                                                                                vector_s_input => vector_s_in_int,
                                                                                vector_i_input => vector_i_in_int,
                                                                                vector_f_input => vector_f_in_int,
                                                                                vector_a_input => vector_a_in_int
                                                                              );

            -- Control Internal
            index_l_s_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_s_out_fsm_int <= STATE_CLEAN_S_OUT_L;
          end if;

        when STATE_CLEAN_S_OUT_L => -- STEP 1

          -- Control Outputs
          s_out_enable_s_out_driver <= '0';

          -- FSM Control
          controller_s_out_fsm_int <= STATE_OUTPUT_S_OUT_L;

        when STATE_OUTPUT_S_OUT_L => -- STEP 2

          if (unsigned(index_l_s_out_loop) = unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            s_out <= vector_s_out_int(to_integer(unsigned(index_l_s_out_loop)));

            -- Control Outputs
            ready <= '1';

            s_out_enable_s_out_driver <= '1';

            -- Control Internal
            index_l_s_out_loop <= ZERO_CONTROL;

            -- FSM Control
            controller_s_out_fsm_int <= STATE_STARTER_S_OUT;
          elsif (unsigned(index_l_s_out_loop) < unsigned(size_l_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            s_out <= vector_s_out_int(to_integer(unsigned(index_l_s_out_loop)));

            -- Control Outputs
            s_out_enable_s_out_driver <= '1';

            -- Control Internal
            index_l_s_out_loop <= std_logic_vector(unsigned(index_l_s_out_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            controller_s_out_fsm_int <= STATE_CLEAN_S_OUT_L;
          end if;

        when others =>

          -- FSM Control
          controller_s_out_fsm_int <= STATE_STARTER_S_OUT;

      end case;

    end if;

  end process p_s_out_fsm;

end architecture model_state_gate_vector_urchitecture;
