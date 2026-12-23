`timescale 1ns / 1ps

// Select the ANN controller and the standard model_fnn and model_lstm variants.
// Compile the DUT, procedures/verilog/library/ann_model_vectors.sv, procedures/verilog/application/intelligence/ann_model_intelligence_design.sv first.
module ann_model_intelligence_procedures_testbench;
`ifdef ANN_DUMP
  // Record waveforms for post-simulation inspection.
  initial begin : p_wave_dump
    $dumpfile("system.vcd");
    $dumpvars(0, ann_model_intelligence_procedures_testbench);
  end
`endif
  import ann_model_vectors_pkg::*;
  import ann_model_intelligence_data_pkg::*;

  // Stop toggling the clock after the last result check.
  bit clk = 0;
  bit finished = 0;
  // Toggle the simulation clock at each half-period.
  initial begin : p_clock
    while (!finished) #5 clk = ~clk;
  end

  // Share signal values between the fixture and the test driver.
  ann_model_if u_vif (clk);
  // Apply interface requests to the selected design and return sampled responses.
  ann_model_intelligence_design u_fixture (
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
    $display("PASS ann_model_intelligence_procedures %0d vectors", COUNT);
    finished = 1;
  end
endmodule
