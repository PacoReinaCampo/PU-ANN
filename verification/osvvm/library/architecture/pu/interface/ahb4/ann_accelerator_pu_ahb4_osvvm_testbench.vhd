library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_accelerator_vectors_pkg.all;
  use work.ann_accelerator_pu_ahb4_data_pkg.all;
  use std.textio.all;

-- XSim executes the DUT and records the observed response to each request.

entity ann_accelerator_pu_ahb4_osvvm_testbench_trace is
end entity ann_accelerator_pu_ahb4_osvvm_testbench_trace;

-- Drive requests in vector order and compare the completed transactions.

architecture sim of ann_accelerator_pu_ahb4_osvvm_testbench_trace is

  -- Synchronize requests and responses with the fixture clock.
  signal clk      : std_logic := '0';
  signal rst_n    : std_logic := '0';
  signal start    : std_logic := '0';
  signal ready    : std_logic;
  signal request  : request_t := IDLE;
  signal actual   : sample_t;
  signal finished : boolean   := false;

begin

  -- Stop generating clock edges when the stimulus finishes.
  u_clock : entity work.ann_accelerator_pu_osvvm_clock port map (finished, clk);

  -- Route the stimulus and observed response through the suite adapter.
  u_binding : entity work.ann_accelerator_pu_ahb4_osvvm_design
    port map (clk, rst_n, start, request, ready, actual);

  -- Apply the test sequence and sample the response for comparison.
  p_stimulus : process

    file trace : text open write_mode is "system.trace";

    -- Serialize each transaction on one trace line.
    variable row : line;

  begin

    for cycle in 1 to 3 loop

      wait until falling_edge(clk);

    end loop;

    -- Reject a completion while reset is asserted.
    a_ready_during_reset : assert ready = '0' report "READY during reset" severity failure;
    rst_n <= '1';
    wait until falling_edge(clk);

    for i in VECTORS'range loop

      transact(clk, start, ready, request, VECTORS(i).request);
      check_sample(i, VECTORS(i).expected, actual, TOLERANCE);
      write(row, i);
      write(row, string'(" "));
      write(row, request.op);
      write(row, string'(" "));
      hwrite(row, actual.result);
      write(row, string'(" "));
      write(row, actual.flag);
      writeline(trace, row);
      retire(clk, ready);

    end loop;

    file_close(trace);
    report "TRACE COMPLETE " & integer'image(VECTORS'length) & " vectors";
    finished <= true;
    wait;

  end process p_stimulus;

end architecture sim;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_accelerator_vectors_pkg.all;
  use work.ann_accelerator_pu_ahb4_data_pkg.all;
  use std.textio.all;

library osvvm;
  use osvvm.CoveragePkg.all;
  use work.ann_accelerator_coverage_pkg.all;

-- Check PU AHB4 OSVVM responses in vector order after releasing reset.

entity ann_accelerator_pu_ahb4_osvvm_testbench is
  generic (
    -- Select the replay path for recorded transactions.
    REPLAY : boolean := false
  );
end entity ann_accelerator_pu_ahb4_osvvm_testbench;

-- Drive requests in vector order and compare the completed transactions.

architecture sim of ann_accelerator_pu_ahb4_osvvm_testbench is

  -- Synchronize requests and responses with the fixture clock.
  signal clk      : std_logic := '0';
  signal rst_n    : std_logic := '0';
  signal start    : std_logic := '0';
  signal ready    : std_logic;
  signal request  : request_t := IDLE;
  signal actual   : sample_t;
  signal finished : boolean   := false;

begin

  -- Stop generating clock edges when the stimulus finishes.
  u_clock : entity work.ann_accelerator_pu_osvvm_clock port map (finished, clk);

  -- Route the stimulus and observed response through the suite adapter.
  u_binding : entity work.ann_accelerator_pu_ahb4_osvvm_design
    port map (clk, rst_n, start, request, ready, actual);

  -- Apply the test sequence and sample the response for comparison.
  p_stimulus : process

    file trace : text;

    -- Compare each trace row to the expected sample and update both coverage models.
    variable coverage   : CoverageIDType;
    variable functional : CoverageIDType;
    variable row        : line;
    variable index      : integer;
    variable operation  : std_logic;
    variable observed   : sample_t;

  begin

    for cycle in 1 to 3 loop

      wait until falling_edge(clk);

    end loop;

    -- Check that completion stays inactive throughout reset.
    a_ready_during_reset_2 : assert ready = '0' report "READY during reset" severity failure;
    rst_n      <= '1';
    wait until falling_edge(clk);
    coverage   := create_coverage("ann_accelerator_pu_ahb4", VECTORS'length);
    functional := create_cross("ahb4_write_error");
    -- Replay uses the real OSVVM coverage models with responses from XSim.
    if REPLAY then file_open(trace, "system.trace", read_mode); end if;

    for i in VECTORS'range loop

      if REPLAY then
        -- Require enough recorded samples to replay this test.
        a_truncated_xsim_trace : assert not endfile(trace) report "Truncated XSim trace" severity failure;
        readline(trace, row);
        read(row, index);
        read(row, operation);
        hread(row, observed.result);
        read(row, observed.flag);
        -- Match replayed transaction fields against the current request.
        a_unexpected_xsim_transaction : assert index = i and operation = VECTORS(i).request.op
          report "Unexpected XSim transaction" severity failure;
      else
        transact(clk, start, ready, request, VECTORS(i).request);
        operation := request.op;
        observed  := actual;
        retire(clk, ready);
      end if;

      check_sample(i, VECTORS(i).expected, observed, TOLERANCE);
      ICover(coverage, i);
      sample_cross(functional, operation, observed.flag);

    end loop;

    if REPLAY then
      -- Require the replay and stimulus sequences to end together.
      a_extra_xsim_transactions : assert endfile(trace) report "Extra XSim transactions" severity failure;
      file_close(trace);
    end if;

    -- Require all targeted combinations before declaring coverage complete.
    a_incomplete_functional_cross : assert IsCovered(functional) report "Incomplete functional cross" severity failure;
    -- Require coverage of every configured vector index.
    a_incomplete_ahb4_coverage : assert IsCovered(coverage) report "Incomplete ahb4 coverage" severity failure;
    report "PASS ann_accelerator_pu_ahb4_osvvm " & integer'image(VECTORS'length) & " vectors";
    finished <= true;
    wait;

  end process p_stimulus;

end architecture sim;
