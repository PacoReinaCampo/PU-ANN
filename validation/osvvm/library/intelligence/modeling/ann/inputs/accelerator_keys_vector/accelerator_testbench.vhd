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
  use std.env.all;

library osvvm;
  use osvvm.RandomPkg.all;
  use osvvm.CoveragePkg.all;

-- Drive the same operands into both adders until OSVVM covers the requested input pairs.

entity accelerator_testbench is
end entity accelerator_testbench;

  -- Bind the design and reference components in this architecture.
  use work.accelerator_model_pkg.all;
  use work.accelerator_design_pkg.all;

-- Connect stimulus and response signals for the selected test cases.

architecture accelerator_testbench_architecture of accelerator_testbench is

  ------------------------------------------------------------------------------
  -- Constants
  ------------------------------------------------------------------------------

  -- width of adder inputs
  constant DATA_SIZE : positive := 8;

  -- clock period
  constant PERIOD : time := 20 ns;

  -- how many bins should be generated
  constant C_MAX_BINS : natural := 16;

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- GLOBAL
  -- Use the local clock to time stimulus transitions.
  signal clk_int : std_logic := '0';
  signal rst_int : std_logic := '0';

  -- CONTROL
  -- coverage object of (protected) type CovPType

  -- SCALAR ADDER
  signal data_a_in_int : unsigned(DATA_SIZE - 1 downto 0);
  signal data_b_in_int : unsigned(DATA_SIZE - 1 downto 0);

  -- Carry the result bits back to the test driver.
  signal data_out_model_int  : unsigned(DATA_SIZE downto 0) := (others => '0');
  signal data_out_design_int : unsigned(DATA_SIZE downto 0) := (others => '0');

  -- Track operand pairs independently of the registered outputs.
  shared variable sv_coverage : CovPType;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- clk generation
  clk_int <= not clk_int after PERIOD / 2;

  -- rst generation
  rst_int <= '1' after 100 ns;

  -- MODEL
  -- Provide reference results for the adder comparison.
  u_model_adder : accelerator_model
    generic map (
      DATA_SIZE => DATA_SIZE
    )
    port map (
      clk => clk_int,
      rst => rst_int,

      data_a_in => data_a_in_int,
      data_b_in => data_b_in_int,
      data_out  => data_out_model_int
    );

  -- DUT
  -- Drive the implementation with the same operands as the reference.
  u_design_adder : accelerator_design
    generic map (
      DATA_SIZE => DATA_SIZE
    )
    port map (
      clk => clk_int,
      rst => rst_int,

      data_a_in => data_a_in_int,
      data_b_in => data_b_in_int,
      data_out  => data_out_design_int
    );

  -- stimulus & coverage of adder inputs
  p_drive_coverage : process is

    -- holds the two random values from sv_coverage object
    variable operands : integer_vector(0 to 1);

  begin

    data_a_in_int <= (others => '0');
    data_b_in_int <= (others => '0');

    -- cross bins for all possible combinations (very slow on large vector widths):
    -- sv_coverage.AddCross(GenBin(0, 2**DATA_SIZE-1), GenBin(0, 2**DATA_SIZE-1));

    -- cross bins for maximum of C_MAX_BINS slices with same width:
    sv_coverage.AddCross(GenBin(0, 2 ** DATA_SIZE - 1, C_MAX_BINS), GenBin(0, 2 ** DATA_SIZE - 1, C_MAX_BINS));

    -- cross bins for corner cases (min against max):
    sv_coverage.AddCross(GenBin(0), GenBin(2 ** DATA_SIZE - 1));
    sv_coverage.AddCross(GenBin(2 ** DATA_SIZE - 1), GenBin(0));

    -- loop until reaching coverage goal
    while not sv_coverage.IsCovered loop

      wait until rising_edge(clk_int);
      -- generate random values depending on coverage hole
      operands := sv_coverage.RandCovPoint;

      data_a_in_int <= to_unsigned(operands(0), DATA_SIZE);
      data_b_in_int <= to_unsigned(operands(1), DATA_SIZE);

      -- save generated random values in coverage object
      sv_coverage.ICover(operands);

    end loop;

    wait for 2 * PERIOD;
    -- print coverage report
    report ("CovBin Coverage details");
    sv_coverage.WriteBin;
    stop;

  end process p_drive_coverage;

  -- check if outputs of both adders are equal
  p_check_sum : process is
  begin

    wait until rising_edge(clk_int);
    -- Compare the implementation with the independent reference sum.
    a_reference_sum : assert data_out_model_int = data_out_design_int
      report "FAILURE: data_out_model_int (0x" & to_hstring(data_out_model_int)
             & ") & data_out_design_int (0x" & to_hstring(data_out_design_int) & ") are not equal!"
      severity failure;

  end process p_check_sum;

end architecture accelerator_testbench_architecture;
