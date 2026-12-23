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
  use ieee.math_real.all;
  use ieee.float_pkg.all;
  use work.accelerator_template_pkg.all;

-- Iterate the shift-and-add datapath until the modular product is ready.

entity accelerator_template is
  generic (
    -- Set the width of each data word independently of the test values.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 64
  );
  port (
    -- GLOBAL
    -- Synchronize requests and responses with the fixture clock.
    clk : in    std_logic;
    rst : in    std_logic;

    -- CONTROL
    -- Coordinate operation launch and completion with the test driver.
    start : in    std_logic;
    ready : out   std_logic;

    -- DATA
    -- Carry the operand bits between the stimulus and the data path.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_template;

-- Connect the test inputs to the simulated data path.

architecture accelerator_template_architecture of accelerator_template is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Provide a cleared control word at the configured width.
  constant ZERO_CONTROL  : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(0, CONTROL_SIZE));
  constant ONE_CONTROL   : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(1, CONTROL_SIZE));
  constant TWO_CONTROL   : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(2, CONTROL_SIZE));
  constant THREE_CONTROL : std_logic_vector(CONTROL_SIZE - 1 downto 0) := std_logic_vector(to_unsigned(3, CONTROL_SIZE));

  -- Provide a cleared payload at the configured width.
  constant ZERO_DATA  : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_float(0.0, float64'high, -float64'low));
  constant ONE_DATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_float(1.0, float64'high, -float64'low));
  constant TWO_DATA   : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_float(2.0, float64'high, -float64'low));
  constant THREE_DATA : std_logic_vector(DATA_SIZE - 1 downto 0) := std_logic_vector(to_float(3.0, float64'high, -float64'low));

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Track the sequence of controller operations.

  type controller_state_t is (
    STATE_IDLE,          -- STEP 0
    STATE_CHECK_ADDEND,  -- STEP 1
    STATE_REDUCE_ADDEND, -- STEP 2
    STATE_ACCUMULATE,    -- STEP 3
    STATE_FINISH         -- STEP 4
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal current_state : controller_state_t;

  -- Data Internal
  signal multiplier : std_logic_vector(DATA_SIZE downto 0);
  signal addend     : std_logic_vector(DATA_SIZE downto 0);

  -- Hold the partial result between input samples.
  signal accumulator : std_logic_vector(DATA_SIZE downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = DATA_A_IN · DATA_B_IN mod DATA_X_IN

  -- CONTROL
  -- Restrict the reference product to the modular range.
  p_modular_product : process (clk, rst)
  begin

    if (rst = '0') then
      -- Data Outputs
      data_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      -- Assignation
      multiplier <= (others => '0');
      addend     <= (others => '0');

      accumulator <= (others => '0');
    elsif (rising_edge(clk)) then

      case current_state is

        when STATE_IDLE => -- STEP 0

          -- Control Outputs
          ready <= '0';

          if (start = '1') then
            -- Assignation
            multiplier <= '0' & data_a_in;
            addend     <= '0' & data_b_in;

            if (data_a_in(0) = '1') then
              accumulator <= '0' & data_b_in;
            else
              accumulator <= (others => '0');
            end if;

            -- FSM Control
            current_state <= STATE_CHECK_ADDEND;
          end if;

        when STATE_CHECK_ADDEND => -- STEP 1

          -- Assignation
          multiplier <= std_logic_vector(unsigned(multiplier) srl 1);
          addend     <= std_logic_vector(unsigned(addend) sll 1);

          -- FSM Control
          if ((unsigned(addend) sll 1) < '0' & unsigned(data_x_in)) then
            current_state <= STATE_ACCUMULATE;
          else
            current_state <= STATE_REDUCE_ADDEND;
          end if;

        when STATE_REDUCE_ADDEND => -- STEP 2

          if (unsigned(addend) < '0' & unsigned(data_x_in)) then
            -- FSM Control
            current_state <= STATE_ACCUMULATE;
          else
            -- Assignation
            addend <= std_logic_vector(unsigned(addend) - ('0' & unsigned(data_x_in)));
          end if;

        when STATE_ACCUMULATE => -- STEP 3

          -- Assignation
          if (multiplier(0) = '1') then
            if (unsigned(accumulator) + unsigned(addend) < '0' & unsigned(data_x_in)) then
              accumulator <= std_logic_vector(unsigned(accumulator) + unsigned(addend));
            else
              accumulator <= std_logic_vector(unsigned(accumulator) + unsigned(addend) - ('0' & unsigned(data_x_in)));
            end if;
          else
            if (unsigned(accumulator) >= '0' & unsigned(data_x_in)) then
              accumulator <= std_logic_vector(unsigned(accumulator) - unsigned(data_x_in));
            end if;
          end if;

          -- FSM Control
          current_state <= STATE_FINISH;

        when STATE_FINISH => -- STEP 4

          if (unsigned(multiplier) = '0' & unsigned(ONE_CONTROL)) then
            -- Data Outputs
            data_out <= accumulator(DATA_SIZE - 1 downto 0);

            -- Control Outputs
            ready <= '1';

            -- FSM Control
            current_state <= STATE_IDLE;
          else
            -- FSM Control
            current_state <= STATE_CHECK_ADDEND;
          end if;

        when others =>

          -- FSM Control
          current_state <= STATE_IDLE;

      end case;

    end if;

  end process p_modular_product;

end architecture accelerator_template_architecture;
