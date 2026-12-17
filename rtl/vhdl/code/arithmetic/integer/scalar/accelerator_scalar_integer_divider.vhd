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

entity accelerator_scalar_integer_divider is
  generic (
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
    );
  port (
    -- GLOBAL
    CLK : in std_logic;
    RST : in std_logic;

    -- CONTROL
    START : in  std_logic;
    READY : out std_logic;

    -- DATA
    DATA_A_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    DATA_OUT      : out std_logic_vector(DATA_SIZE-1 downto 0);
    REMAINDER_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_scalar_integer_divider_architecture of accelerator_scalar_integer_divider is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  type divider_ctrl_fsm is (
    STARTER_STATE,                      -- STEP 0
    ENDER_STATE                         -- STEP 1
    );

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal divider_ctrl_fsm_int : divider_ctrl_fsm;

  -- Data Internal
  signal quotient, divisor, residual : unsigned(DATA_SIZE-1 downto 0);
  signal negative_q, negative_r : std_logic;
  signal remaining : natural range 0 to DATA_SIZE;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Restoring division, one quotient bit per clock. The remainder follows A.
  -- Division by zero returns quotient 1 and remainder 0.
  ctrl_fsm : process(CLK, RST)
    variable trial : unsigned(DATA_SIZE-1 downto 0);
  begin
    if (RST = '0') then
      divider_ctrl_fsm_int <= STARTER_STATE;
      DATA_OUT      <= (others => '0');
      REMAINDER_OUT <= (others => '0');
      READY         <= '0';
    elsif rising_edge(CLK) then
      READY <= '0';
      case divider_ctrl_fsm_int is
        when STARTER_STATE =>
          if (START = '1') then
            quotient   <= unsigned(abs(signed(DATA_A_IN)));
            divisor    <= unsigned(abs(signed(DATA_B_IN)));
            residual   <= (others => '0');
            negative_q <= DATA_A_IN(DATA_SIZE-1) xor DATA_B_IN(DATA_SIZE-1);
            negative_r <= DATA_A_IN(DATA_SIZE-1);
            remaining  <= DATA_SIZE;
            divider_ctrl_fsm_int <= ENDER_STATE;
          end if;

        when ENDER_STATE =>
          if divisor = 0 then
            DATA_OUT      <= std_logic_vector(to_unsigned(1, DATA_SIZE));
            REMAINDER_OUT <= (others => '0');
            READY         <= '1';
            divider_ctrl_fsm_int <= STARTER_STATE;
          elsif remaining = 0 then
            DATA_OUT      <= std_logic_vector(quotient);
            REMAINDER_OUT <= std_logic_vector(residual);
            if negative_q = '1' then DATA_OUT <= std_logic_vector(-signed(quotient)); end if;
            if negative_r = '1' then REMAINDER_OUT <= std_logic_vector(-signed(residual)); end if;
            READY <= '1';
            divider_ctrl_fsm_int <= STARTER_STATE;
          else
            trial := shift_left(residual, 1);
            trial(0) := quotient(DATA_SIZE-1);
            quotient <= shift_left(quotient, 1);
            if trial >= divisor then
              residual <= trial - divisor;
              quotient(0) <= '1';
            else
              residual <= trial;
            end if;
            remaining <= remaining - 1;
          end if;
      end case;
    end if;
  end process;

end architecture;
