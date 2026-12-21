library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_accelerator_vectors.all;
use work.ann_accelerator_pu_axi4_data.all;
use std.textio.all;

-- XSim executes the DUT and records the observed response to each request.
entity ann_accelerator_pu_axi4_osvvm_testbench_trace is
end entity;

architecture sim of ann_accelerator_pu_axi4_osvvm_testbench_trace is
  signal clk, rst_n, start : std_logic := '0';
  signal ready : std_logic;
  signal request : request_t := idle;
  signal actual : sample_t;
  signal finished : boolean := false;
begin
  clock_i : entity work.ann_accelerator_pu_osvvm_clock port map (finished, clk);
  binding_i : entity work.ann_accelerator_pu_axi4_osvvm_design
    port map (clk, rst_n, start, request, ready, actual);

  stimulus : process
    file trace : text open write_mode is "system.trace";
    variable row : line;
  begin
    for cycle in 1 to 3 loop
      wait until falling_edge(clk);
    end loop;
    assert ready = '0' report "READY during reset" severity failure;
    rst_n <= '1';
    wait until falling_edge(clk);
    for i in vectors'range loop
      transact(clk, start, ready, request, vectors(i).request);
      check_sample(i, vectors(i).expected, actual, tolerance);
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
    report "TRACE COMPLETE " & integer'image(vectors'length) & " vectors";
    finished <= true;
    wait;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_accelerator_vectors.all;
use work.ann_accelerator_pu_axi4_data.all;
use std.textio.all;
library osvvm;
use osvvm.CoveragePkg.all;
use work.ann_accelerator_coverage_pkg.all;

entity ann_accelerator_pu_axi4_osvvm_testbench is
  generic (REPLAY : boolean := false);
end entity;

architecture sim of ann_accelerator_pu_axi4_osvvm_testbench is
  signal clk, rst_n, start : std_logic := '0';
  signal ready : std_logic;
  signal request : request_t := idle;
  signal actual : sample_t;
  signal finished : boolean := false;
begin
  clock_i : entity work.ann_accelerator_pu_osvvm_clock port map (finished, clk);
  binding_i : entity work.ann_accelerator_pu_axi4_osvvm_design
    port map (clk, rst_n, start, request, ready, actual);

  stimulus : process
    variable coverage, functional : CoverageIDType;
    file trace : text;
    variable row : line;
    variable index : integer;
    variable operation : std_logic;
    variable observed : sample_t;
  begin
    for cycle in 1 to 3 loop
      wait until falling_edge(clk);
    end loop;
    assert ready = '0' report "READY during reset" severity failure;
    rst_n <= '1';
    wait until falling_edge(clk);
    coverage := create_coverage("ann_accelerator_pu_axi4", vectors'length);
    functional := create_cross("axi4_write_error");
    -- Replay uses the real OSVVM coverage models with responses from XSim.
    if REPLAY then file_open(trace, "system.trace", read_mode); end if;
    for i in vectors'range loop
      if REPLAY then
        assert not endfile(trace) report "Truncated XSim trace" severity failure;
        readline(trace, row);
        read(row, index);
        read(row, operation);
        hread(row, observed.result);
        read(row, observed.flag);
        assert index = i and operation = vectors(i).request.op
          report "Unexpected XSim transaction" severity failure;
      else
        transact(clk, start, ready, request, vectors(i).request);
        operation := request.op;
        observed := actual;
        retire(clk, ready);
      end if;
      check_sample(i, vectors(i).expected, observed, tolerance);
      ICover(coverage, i);
      sample_cross(functional, operation, observed.flag);
    end loop;
    if REPLAY then
      assert endfile(trace) report "Extra XSim transactions" severity failure;
      file_close(trace);
    end if;
    assert IsCovered(functional) report "Incomplete functional cross" severity failure;
    assert IsCovered(coverage) report "Incomplete axi4 coverage" severity failure;
    report "PASS ann_accelerator_pu_axi4_osvvm " & integer'image(vectors'length) & " vectors";
    finished <= true;
    wait;
  end process;
end architecture;
