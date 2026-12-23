`timescale 1ns / 1ps

// Compile the DUT, tasks/verilog/library/ann_accelerator_vectors.sv, tasks/verilog/application/intelligence/ann_accelerator_intelligence_design.sv,
// classes/library/ann_accelerator_classes_pkg.sv and classes/application/intelligence/ann_accelerator_intelligence_classes_design.sv first.
module ann_accelerator_intelligence_classes_testbench;
  import ann_accelerator_vectors_pkg::*;
  import ann_accelerator_intelligence_data_pkg::*;
  import ann_accelerator_classes_pkg::*;

  // Stop toggling the clock after the last result check.
  bit clk = 0;
  bit finished = 0;
  // Toggle the simulation clock at each half-period.
  initial begin : p_clock
    while (!finished) #5 clk = ~clk;
  end

  // Share signal values between the fixture and the test driver.
  ann_accelerator_if u_vif (clk);
  // Bind the signal-level fixture to the shared transaction interface.
  ann_accelerator_intelligence_classes_design u_binding (u_vif);

  // Start the test sequence and coordinate simulation completion.
  initial begin : p_run_test
    // Transaction components used to apply and check stimulus.
    ann_driver     driver;
    ann_monitor    monitor;
    ann_scoreboard scoreboard;
    vector_t       v;
    driver     = new(u_vif);
    monitor    = new(u_vif);
    scoreboard = new();
    u_vif.reset_dut();
    for (int i = 0; i < COUNT; i++) begin
      v = get_vector(i);
      driver.drive(v);
      scoreboard.compare(v, monitor.observe(v), TOLERANCE);
      u_vif.retire();
    end
    if (scoreboard.checked != COUNT) $fatal(1, "Incomplete scoreboard");
    $display("PASS ann_accelerator_intelligence_classes %0d vectors", COUNT);
    finished = 1;
  end
endmodule
