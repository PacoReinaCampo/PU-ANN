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

-- Perform integer division on scalar operands.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.

entity accelerator_scalar_integer_divider is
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

    -- Input operand words.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Quotient and remainder of the division.
    data_out      : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    remainder_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_scalar_integer_divider;

-- Accept the scalar request on start and signal result availability with ready.

architecture accelerator_scalar_integer_divider_architecture of accelerator_scalar_integer_divider is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Control phases for the divider datapath.

  type divider_ctrl_fsm_t is (
    STATE_STARTER, -- STEP 0
    STATE_ENDER    -- STEP 1
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal divider_ctrl_fsm_int : divider_ctrl_fsm_t;

  -- Data Internal
  signal quotient   : unsigned(DATA_SIZE - 1 downto 0);
  signal divisor    : unsigned(DATA_SIZE - 1 downto 0);
  signal residual   : unsigned(DATA_SIZE - 1 downto 0);
  signal negative_q : std_logic;
  signal negative_r : std_logic;
  signal remaining  : natural range 0 to DATA_SIZE;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Restoring division, one quotient bit per clock. The remainder follows A.
  -- Division by zero returns quotient 1 and remainder 0.
  p_control : process (clk, rst)

    -- Candidate remainder for the division step.
    variable trial : unsigned(DATA_SIZE - 1 downto 0);

  begin

    if (rst = '0') then
      divider_ctrl_fsm_int <= STATE_STARTER;
      data_out             <= (others => '0');
      remainder_out        <= (others => '0');
      ready                <= '0';
    elsif rising_edge(clk) then
      ready <= '0';

      case divider_ctrl_fsm_int is

        when STATE_STARTER =>

          if (start = '1') then
            quotient             <= unsigned(abs(signed(data_a_in)));
            divisor              <= unsigned(abs(signed(data_b_in)));
            residual             <= (others => '0');
            negative_q           <= data_a_in(DATA_SIZE - 1) xor data_b_in(DATA_SIZE - 1);
            negative_r           <= data_a_in(DATA_SIZE - 1);
            remaining            <= DATA_SIZE;
            divider_ctrl_fsm_int <= STATE_ENDER;
          end if;

        when STATE_ENDER =>

          if divisor = 0 then
            data_out             <= std_logic_vector(to_unsigned(1, DATA_SIZE));
            remainder_out        <= (others => '0');
            ready                <= '1';
            divider_ctrl_fsm_int <= STATE_STARTER;
          elsif remaining = 0 then
            data_out      <= std_logic_vector(quotient);
            remainder_out <= std_logic_vector(residual);
            if negative_q = '1' then data_out <= std_logic_vector(-signed(quotient)); end if;
            if negative_r = '1' then remainder_out <= std_logic_vector(-signed(residual)); end if;
            ready                                  <= '1';
            divider_ctrl_fsm_int                   <= STATE_STARTER;
          else
            trial    := shift_left(residual, 1);
            trial(0) := quotient(DATA_SIZE - 1);
            quotient <= shift_left(quotient, 1);
            if trial >= divisor then
              residual    <= trial - divisor;
              quotient(0) <= '1';
            else
              residual <= trial;
            end if;
            remaining <= remaining - 1;
          end if;

      end case;

    end if;

  end process p_control;

end architecture accelerator_scalar_integer_divider_architecture;
