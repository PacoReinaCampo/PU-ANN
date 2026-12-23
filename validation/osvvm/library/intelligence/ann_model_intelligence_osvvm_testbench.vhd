-- Select the ANN controller and the standard model_fnn and model_lstm variants.
-- Compile the DUT, procedures/vhdl/library/ann_model_vectors.vhd,
-- procedures/vhdl/application/intelligence/ann_model_intelligence_design.vhd,
-- osvvm/library/ann_model_coverage_pkg.vhd
-- and osvvm/application/intelligence/ann_model_intelligence_osvvm_design.vhd first.

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_model_vectors_pkg.all;
  use work.ann_model_intelligence_data_pkg.all;

library osvvm;
  use osvvm.CoveragePkg.all;
  use work.ann_model_coverage_pkg.all;

-- Check intelligence OSVVM responses in vector order after releasing reset.

entity ann_model_intelligence_osvvm_testbench is
end entity ann_model_intelligence_osvvm_testbench;

-- Drive requests in vector order and compare the completed transactions.

architecture sim of ann_model_intelligence_osvvm_testbench is

  -- Synchronize requests and responses with the fixture clock.
  signal clk      : std_logic := '0';
  signal rst_n    : std_logic := '0';
  signal start    : std_logic := '0';
  signal ready    : std_logic;
  signal request  : request_t := IDLE;
  signal actual   : sample_t;
  signal finished : boolean   := false;

begin

  clk <= not clk after 5 ns when not finished else '0';

  -- Route the stimulus and observed response through the suite adapter.
  u_binding : entity work.ann_model_intelligence_osvvm_design
    port map (clk, rst_n, start, request, ready, actual);

  -- Apply the test sequence and sample the response for comparison.
  p_stimulus : process

    -- Keep OSVVM handles for stimulus and functional coverage.
    variable coverage   : CoverageIDType;
    variable functional : CoverageIDType;

  begin

    for cycle in 1 to 3 loop

      wait until falling_edge(clk);

    end loop;

    -- Reject a completion while reset is asserted.
    a_ready_during_reset : assert ready = '0' report "READY during reset" severity failure;
    rst_n      <= '1';
    wait until falling_edge(clk);
    coverage   := create_coverage("ann_model_intelligence", VECTORS'length);
    functional := create_cross("intelligence_input_signs");

    for i in VECTORS'range loop

      transact(clk, start, ready, request, VECTORS(i).request);
      check_sample(i, VECTORS(i).expected, actual, TOLERANCE);
      ICover(coverage, i);
      sample_cross(functional, request.a(63), request.b(63));
      retire(clk, ready);

    end loop;

    -- Require all targeted combinations before declaring coverage complete.
    a_incomplete_functional_cross : assert IsCovered(functional) report "Incomplete functional cross" severity failure;
    -- Require coverage of every configured vector index.
    a_incomplete_intelligence_coverage : assert
      IsCovered(coverage) report "Incomplete intelligence coverage" severity failure;
    report "PASS ann_model_intelligence_osvvm " & integer'image(VECTORS'length) & " vectors";
    finished <= true;
    wait;

  end process p_stimulus;

end architecture sim;
