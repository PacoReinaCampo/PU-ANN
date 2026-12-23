`timescale 1ns / 1ps

// Check MPSoC APB4 classes responses in vector order after releasing reset.
module ann_accelerator_mpsoc_apb4_classes_testbench;
  import ann_accelerator_vectors_pkg::*;
  import ann_accelerator_mpsoc_apb4_data_pkg::*;
  import ann_accelerator_classes_pkg::*;

  // Clock used to drive and sample the test interface.
  wire clk;
  // Signal test completion to the clock generator.
  bit  finished = 0;
  // Supply the test clock and monitor completion.
  ann_accelerator_mpsoc_classes_clock u_clock (
    finished,
    clk
  );

  // Share signal values between the fixture and the test driver.
  ann_accelerator_if u_vif (clk);
  // Bind the signal-level fixture to the shared transaction interface.
  ann_accelerator_mpsoc_apb4_classes_design u_binding (u_vif);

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
    $display("PASS ann_accelerator_mpsoc_apb4_classes %0d vectors", COUNT);
    finished = 1;
  end
endmodule
