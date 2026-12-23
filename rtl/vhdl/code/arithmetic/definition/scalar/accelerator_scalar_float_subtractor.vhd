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

-- Perform floating-point subtraction on scalar operands.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.

entity accelerator_scalar_float_subtractor is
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

    -- Select the arithmetic operation on the input pair.
    operation : in    std_logic;

    -- Input operand words.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Arithmetic result and overflow information.
    data_out     : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    overflow_out : out   std_logic
  );
end entity accelerator_scalar_float_subtractor;

-- Sequence significand and exponent operations before packing the result.

architecture accelerator_scalar_float_subtractor_architecture of accelerator_scalar_float_subtractor is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- Widths of the stored fraction and exponent fields.
  constant MANTISSA_SIZE : integer := 52;
  constant EXPONENT_SIZE : integer := 11;

  -- Zero and unit values for the significand workspace.
  constant ZERO_MANTISSA : std_logic_vector(MANTISSA_SIZE + 1 downto 0) := std_logic_vector(to_unsigned(0, MANTISSA_SIZE + 2));
  constant ONE_MANTISSA  : std_logic_vector(MANTISSA_SIZE + 1 downto 0) := std_logic_vector(to_unsigned(1, MANTISSA_SIZE + 2));

  -- Zero and unit values for the exponent workspace.
  constant ZERO_EXPONENT : std_logic_vector(EXPONENT_SIZE downto 0) := std_logic_vector(to_unsigned(0, EXPONENT_SIZE + 1));
  constant ONE_EXPONENT  : std_logic_vector(EXPONENT_SIZE downto 0) := std_logic_vector(to_unsigned(1, EXPONENT_SIZE + 1));

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Control phases for the adder datapath.

  type adder_ctrl_fsm_t is (
    STATE_STARTER,
    STATE_ALIGNMENT,
    STATE_ADDITION,
    STATE_NORMALIZATION
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal adder_ctrl_fsm_int : adder_ctrl_fsm_t;

  -- Data Internal
  signal data_a_in_mantissa_int : std_logic_vector(MANTISSA_SIZE + 1 downto 0);
  signal data_b_in_mantissa_int : std_logic_vector(MANTISSA_SIZE + 1 downto 0);

  -- Exponent fields of the input operands.
  signal data_a_in_exponent_int : std_logic_vector(EXPONENT_SIZE downto 0);
  signal data_b_in_exponent_int : std_logic_vector(EXPONENT_SIZE downto 0);

  -- Sign bits of the two operands.
  signal data_a_in_sign_int : std_logic;
  signal data_b_in_sign_int : std_logic;

  -- Fraction field to pack into the result.
  signal data_out_mantissa_int : std_logic_vector(MANTISSA_SIZE + 1 downto 0);

  -- Exponent field to pack into the result.
  signal data_out_exponent_int : std_logic_vector(EXPONENT_SIZE downto 0);

  -- Sign bit to pack into the result.
  signal data_out_sign_int : std_logic;

begin

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      adder_ctrl_fsm_int <= STATE_STARTER;

      -- Data Outputs
      overflow_out <= '0';

      -- Control Outputs
      ready <= '0';

      -- Data Internal
      data_a_in_mantissa_int <= ZERO_MANTISSA;
      data_b_in_mantissa_int <= ZERO_MANTISSA;

      data_a_in_exponent_int <= ZERO_EXPONENT;
      data_b_in_exponent_int <= ZERO_EXPONENT;

      data_a_in_sign_int <= '0';
      data_b_in_sign_int <= '0';

      data_out_mantissa_int <= ZERO_MANTISSA;

      data_out_exponent_int <= ZERO_EXPONENT;

      data_out_sign_int <= '0';
    elsif rising_edge(clk) then

      case adder_ctrl_fsm_int is

        when STATE_STARTER =>

          -- Control Outputs
          ready        <= '0';
          overflow_out <= '0';

          if (start = '1') then
            -- Data Internal
            data_a_in_mantissa_int <= "01" & data_a_in(MANTISSA_SIZE - 1 downto 0);
            data_b_in_mantissa_int <= "01" & data_b_in(MANTISSA_SIZE - 1 downto 0);

            data_a_in_exponent_int <= '0' & data_a_in(DATA_SIZE - 2 downto MANTISSA_SIZE);
            data_b_in_exponent_int <= '0' & data_b_in(DATA_SIZE - 2 downto MANTISSA_SIZE);

            data_a_in_sign_int <= data_a_in(DATA_SIZE - 1);

            if (operation = '1') then
              data_b_in_sign_int <= not data_b_in(DATA_SIZE - 1);
            else
              data_b_in_sign_int <= data_b_in(DATA_SIZE - 1);
            end if;

            -- FSM Control
            adder_ctrl_fsm_int <= STATE_ALIGNMENT;
          end if;

        when STATE_ALIGNMENT =>

          if (unsigned(data_a_in_exponent_int) > unsigned(data_b_in_exponent_int)) then
            if (signed(data_a_in_exponent_int) - signed(data_b_in_exponent_int) > to_signed(MANTISSA_SIZE, EXPONENT_SIZE + 1)) then
              -- Data Internal
              data_out_mantissa_int <= data_a_in_mantissa_int;

              data_out_exponent_int <= data_a_in_exponent_int;

              data_out_sign_int <= data_a_in_sign_int;

              -- Control Outputs
              ready <= '1';

              -- FSM Control
              adder_ctrl_fsm_int <= STATE_STARTER;
            else
              -- Data Internal
              data_b_in_mantissa_int <= std_logic_vector(shift_right(unsigned(data_b_in_mantissa_int),
                                                                     to_integer(unsigned(data_a_in_exponent_int) - unsigned(data_b_in_exponent_int))));

              data_out_exponent_int <= data_a_in_exponent_int;

              -- FSM Control
              adder_ctrl_fsm_int <= STATE_ADDITION;
            end if;
          elsif (unsigned(data_a_in_exponent_int) < unsigned(data_b_in_exponent_int)) then
            if (signed(data_b_in_exponent_int) - signed(data_a_in_exponent_int) > to_signed(MANTISSA_SIZE, EXPONENT_SIZE + 1)) then
              -- Data Internal
              data_out_mantissa_int <= data_b_in_mantissa_int;

              data_out_exponent_int <= data_b_in_exponent_int;

              data_out_sign_int <= data_b_in_sign_int;

              -- Control Outputs
              ready <= '1';

              -- FSM Control
              adder_ctrl_fsm_int <= STATE_STARTER;
            else
              -- Data Internal
              data_a_in_mantissa_int <= std_logic_vector(shift_right(unsigned(data_a_in_mantissa_int),
                                                                     to_integer(unsigned(data_b_in_exponent_int) - unsigned(data_a_in_exponent_int))));

              data_out_exponent_int <= data_b_in_exponent_int;

              -- FSM Control
              adder_ctrl_fsm_int <= STATE_ADDITION;
            end if;
          else
            -- Data Internal
            data_out_exponent_int <= data_a_in_exponent_int;

            -- FSM Control
            adder_ctrl_fsm_int <= STATE_ADDITION;
          end if;

        when STATE_ADDITION =>

          if ((data_a_in_sign_int xor data_b_in_sign_int) = '0') then
            -- Data Internal
            data_out_mantissa_int <= std_logic_vector((unsigned(data_a_in_mantissa_int) + unsigned(data_b_in_mantissa_int)));

            data_out_sign_int <= data_a_in_sign_int;
          elsif (unsigned(data_a_in_mantissa_int) < unsigned(data_b_in_mantissa_int)) then
            -- Data Internal
            data_out_mantissa_int <= std_logic_vector((unsigned(data_b_in_mantissa_int) - unsigned(data_a_in_mantissa_int)));

            data_out_sign_int <= data_b_in_sign_int;
          else
            -- Data Internal
            data_out_mantissa_int <= std_logic_vector((unsigned(data_a_in_mantissa_int) - unsigned(data_b_in_mantissa_int)));

            data_out_sign_int <= data_a_in_sign_int;
          end if;

          -- FSM Control
          adder_ctrl_fsm_int <= STATE_NORMALIZATION;

        when STATE_NORMALIZATION =>

          if unsigned(data_out_mantissa_int) = to_unsigned(0, MANTISSA_SIZE + 2) then
            -- Data Internal
            data_out_mantissa_int <= ZERO_MANTISSA;
            data_out_exponent_int <= ZERO_EXPONENT;

            -- Control Outputs
            ready <= '1';

            -- FSM Control
            adder_ctrl_fsm_int <= STATE_STARTER;
          elsif (data_out_mantissa_int(MANTISSA_SIZE + 1) = '1') then
            -- Data Internal
            data_out_mantissa_int <= '0' & data_out_mantissa_int(MANTISSA_SIZE + 1 downto 1);
            data_out_exponent_int <= std_logic_vector(unsigned(data_out_exponent_int) + unsigned(ONE_EXPONENT));
            if unsigned(data_out_exponent_int) = 2 ** EXPONENT_SIZE - 2 then overflow_out <= '1'; end if;

            -- Control Outputs
            ready <= '1';

            -- FSM Control
            adder_ctrl_fsm_int <= STATE_STARTER;
          elsif (data_out_mantissa_int(MANTISSA_SIZE) = '0') then
            -- Data Internal
            data_out_mantissa_int <= data_out_mantissa_int(MANTISSA_SIZE downto 0) & '0';
            data_out_exponent_int <= std_logic_vector(unsigned(data_out_exponent_int) - unsigned(ONE_EXPONENT));
          else
            -- Control Outputs
            ready <= '1';

            -- FSM Control
            adder_ctrl_fsm_int <= STATE_STARTER;
          end if;

        when others =>

          -- FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

  -- Data Outputs
  data_out <= data_out_sign_int & data_out_exponent_int(EXPONENT_SIZE - 1 downto 0) & data_out_mantissa_int(MANTISSA_SIZE - 1 downto 0);

end architecture accelerator_scalar_float_subtractor_architecture;
