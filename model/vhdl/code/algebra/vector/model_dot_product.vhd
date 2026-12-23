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
  use ieee.math_real.all;
  use ieee.float_pkg.all;

-- Accumulate pairs of input samples and emit a running sum for each completed pair.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.

entity model_dot_product is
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

    -- Operand transfer strobes.
    data_a_in_enable : in    std_logic;
    data_b_in_enable : in    std_logic;

    -- Result transfer strobe.
    data_out_enable : out   std_logic;

    -- Active extent and data words.
    length_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_dot_product;

-- Buffer incoming samples and sequence computation and result transfers.

architecture model_dot_product_architecture of model_dot_product is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Control phases for accepting requests and producing results.

  type controller_fsm_t is (STATE_STARTER, STATE_INPUT, STATE_ACCUMULATE, STATE_OUTPUT);

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state     : controller_fsm_t;
  signal remaining : unsigned(CONTROL_SIZE - 1 downto 0);
  signal have_a    : std_logic;
  signal have_b    : std_logic;
  signal sample_a  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal sample_b  : std_logic_vector(DATA_SIZE - 1 downto 0);
  signal total     : std_logic_vector(DATA_SIZE - 1 downto 0);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Cumulative dot product. READY qualifies the final sum.
  -- Hold each input independently until the pair is complete.
  p_control : process (clk, rst)
  begin

    if rst = '0' then
      state           <= STATE_STARTER;
      ready           <= '0';
      data_out        <= ZERO_DATA;
      data_out_enable <= '0';
      have_a          <= '0';
      have_b          <= '0';
    elsif rising_edge(clk) then
      ready           <= '0';
      data_out_enable <= '0';

      case state is

        when STATE_STARTER =>

          if start = '1' then
            remaining <= unsigned(length_in);
            total     <= ZERO_DATA;
            if unsigned(length_in) = 0 then
              data_out <= ZERO_DATA;
              ready    <= '1';
            else
              state <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if have_a = '0' and data_a_in_enable = '1' then
            sample_a <= data_a_in;
            have_a   <= '1';
          end if;
          if have_b = '0' and data_b_in_enable = '1' then
            sample_b <= data_b_in;
            have_b   <= '1';
          end if;
          if (have_a or data_a_in_enable) = '1' and (have_b or data_b_in_enable) = '1' then
            state <= STATE_ACCUMULATE;
          end if;

        when STATE_ACCUMULATE =>

          have_a <= '0';
          have_b <= '0';
          total  <= function_scalar_float_adder('0', total, function_scalar_float_multiplier(sample_a, sample_b));
          state  <= STATE_OUTPUT;

        when STATE_OUTPUT =>

          data_out_enable <= '1';
          data_out        <= total;
          if remaining = 1 then
            ready <= '1';
            state <= STATE_STARTER;
          else
            remaining <= remaining - 1;
            state     <= STATE_INPUT;
          end if;

      end case;

    end if;

  end process p_control;

end architecture model_dot_product_architecture;
