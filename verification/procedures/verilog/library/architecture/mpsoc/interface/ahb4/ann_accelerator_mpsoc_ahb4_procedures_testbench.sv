`timescale 1ns / 1ps

// Check MPSoC AHB4 procedures responses in vector order after releasing reset.
module ann_accelerator_mpsoc_ahb4_procedures_testbench;
`ifdef ANN_DUMP
  // Record waveforms for post-simulation inspection.
  initial begin : p_wave_dump
    $dumpfile("system.vcd");
    $dumpvars(0, ann_accelerator_mpsoc_ahb4_procedures_testbench);
  end
`endif
  import ann_accelerator_vectors_pkg::*;
  import ann_accelerator_mpsoc_ahb4_data_pkg::*;

  // Clock used to drive and sample the test interface.
  wire clk;
  // Signal test completion to the clock generator.
  bit  finished = 0;
  // Supply the test clock and monitor completion.
  ann_accelerator_mpsoc_procedures_clock u_clock (
    finished,
    clk
  );

  // Share signal values between the fixture and the test driver.
  ann_accelerator_if u_vif (clk);
  // Apply interface requests to the selected design and return sampled responses.
  ann_accelerator_mpsoc_ahb4_design u_fixture (
    .clk   (clk),
    .rst_n (u_vif.rst_n),
    .start (u_vif.start),
    .op    (u_vif.op),
    .a     (u_vif.a),
    .b     (u_vif.b),
    .ready (u_vif.ready),
    .result(u_vif.result),
    .flag  (u_vif.flag)
  );

  // Reset the design and check every response before issuing the next vector.
  task automatic run_vectors;
    // Request vector and expected response for the current transaction.
    vector_t v;
    u_vif.reset_dut();
    for (int i = 0; i < COUNT; i++) begin
      v = get_vector(i);
      u_vif.present(v);
      check_sample(i, v, u_vif.snapshot(), TOLERANCE);
      u_vif.retire();
    end
  endtask

  // Stop the test clock only after all responses have been checked.
  initial begin : p_run_test
    run_vectors();  // Apply the test vectors in order.
    $display("PASS ann_accelerator_mpsoc_ahb4_procedures %0d vectors", COUNT);
    finished = 1;
  end
endmodule
