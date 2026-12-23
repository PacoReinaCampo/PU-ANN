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

-- Evaluate the oneplus function on scalar inputs.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.

entity accelerator_scalar_oneplus_function is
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

    -- Operand and result words.
    data_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_scalar_oneplus_function;

-- Sequence scalar operations and advance the datapath on completion.

architecture accelerator_scalar_oneplus_function_architecture of accelerator_scalar_oneplus_function is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Control phases for accepting requests and producing results.

  type controller_ctrl_fsm_t is (
    STATE_STARTER,              -- STEP 0
    STATE_SCALAR_EXPONENTIATOR, -- STEP 1
    STATE_SCALAR_LOGARITHM,     -- STEP 2
    STATE_SCALAR_ADDER          -- STEP 3
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal controller_ctrl_fsm_int : controller_ctrl_fsm_t;

  -- SCALAR ADDER
  -- Request and completion for the scalar floating-point adder.
  signal start_scalar_float_adder : std_logic;
  signal ready_scalar_float_adder : std_logic;

  -- Addition or subtraction selector for the scalar unit.
  signal operation_scalar_float_adder : std_logic;

  -- Operand and result connections to the scalar unit.
  signal data_a_in_scalar_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_b_in_scalar_float_adder : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_float_adder  : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR EXPONENTIATOR
  -- Request and completion for the scalar exponentiator function.
  signal start_scalar_exponentiator_function : std_logic;
  signal ready_scalar_exponentiator_function : std_logic;

  -- Operand and result connections to the scalar unit.
  signal data_in_scalar_exponentiator_function  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_exponentiator_function : std_logic_vector(DATA_SIZE - 1 downto 0);

  -- SCALAR LOGARITHM
  -- Request and completion for the scalar logarithm function.
  signal start_scalar_logarithm_function : std_logic;
  signal ready_scalar_logarithm_function : std_logic;

  -- Operand and result connections to the scalar unit.
  signal data_in_scalar_logarithm_function  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal data_out_scalar_logarithm_function : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = 1 + logarithm(1 + (exponentiation(DATA_IN)))

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      controller_ctrl_fsm_int <= STATE_STARTER;

      -- Data Outputs
      data_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      -- Control Internal
      start_scalar_float_adder <= '0';

      operation_scalar_float_adder <= '0';

      start_scalar_exponentiator_function <= '0';
      start_scalar_logarithm_function     <= '0';

      -- Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_in_scalar_exponentiator_function <= ZERO_DATA;
      data_in_scalar_logarithm_function     <= ZERO_DATA;
    elsif (rising_edge(clk)) then

      case controller_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          ready <= '0';

          if (start = '1') then
            -- Control Internal
            start_scalar_exponentiator_function <= '1';

            -- Data Input
            data_in_scalar_exponentiator_function <= data_in;

            -- FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_EXPONENTIATOR;
          end if;

        when STATE_SCALAR_EXPONENTIATOR => -- STEP 1

          if (ready_scalar_exponentiator_function = '1') then
            -- Control Internal
            start_scalar_logarithm_function <= '1';

            -- Data Internal
            data_in_scalar_logarithm_function <= data_out_scalar_exponentiator_function;

            -- FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_LOGARITHM;
          else
            -- Control Internal
            start_scalar_exponentiator_function <= '0';
          end if;

        when STATE_SCALAR_LOGARITHM => -- STEP 3

          if (ready_scalar_logarithm_function = '1') then
            -- Control Internal
            start_scalar_float_adder <= '1';

            operation_scalar_float_adder <= '0';

            -- Data Internal
            data_a_in_scalar_float_adder <= ONE_DATA;
            data_b_in_scalar_float_adder <= data_out_scalar_logarithm_function;

            -- FSM Control
            controller_ctrl_fsm_int <= STATE_SCALAR_ADDER;
          else
            -- Control Internal
            start_scalar_logarithm_function <= '0';
          end if;

        when STATE_SCALAR_ADDER => -- STEP 4

          if (ready_scalar_float_adder = '1') then
            -- Data Outputs
            data_out <= data_out_scalar_float_adder;

            -- Control Outputs
            ready <= '1';

            -- FSM Control
            controller_ctrl_fsm_int <= STATE_STARTER;
          else
            -- Control Internal
            start_scalar_float_adder <= '0';
          end if;

        when others =>

          -- FSM Control
          controller_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

  -- SCALAR ADDER
  u_scalar_float_adder : accelerator_scalar_float_adder
    generic map (
      DATA_SIZE    => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
    )
    port map (
      -- GLOBAL
      clk => clk,
      rst => rst,

      -- CONTROL
      start => start_scalar_float_adder,
      ready => ready_scalar_float_adder,

      operation => operation_scalar_float_adder,

      -- DATA
      data_a_in => data_a_in_scalar_float_adder,
      data_b_in => data_b_in_scalar_float_adder,
      data_out  => data_out_scalar_float_adder
    );

  -- SCALAR EXPONENTIATOR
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
      start => start_scalar_exponentiator_function,
      ready => ready_scalar_exponentiator_function,

      -- DATA
      data_in  => data_in_scalar_exponentiator_function,
      data_out => data_out_scalar_exponentiator_function
    );

  -- SCALAR LOGARITHM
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
      start => start_scalar_logarithm_function,
      ready => ready_scalar_logarithm_function,

      -- DATA
      data_in  => data_in_scalar_logarithm_function,
      data_out => data_out_scalar_logarithm_function
    );

end architecture accelerator_scalar_oneplus_function_architecture;
