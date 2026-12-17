`timescale 1ns/1ps

// Select the ANN controller and the standard model_fnn and model_lstm variants.
// Compile the DUT, procedures/verilog/library/ann_model_vectors.sv, procedures/verilog/application/intelligence/ann_model_intelligence_design.sv first.
module ann_model_intelligence_procedures_testbench;
`ifdef ANN_DUMP
  initial begin
    $dumpfile("system.vcd");
    $dumpvars(0, ann_model_intelligence_procedures_testbench);
  end
`endif
  import ann_model_vectors::*;
  import ann_model_intelligence_data::*;

  bit clk = 0;
  bit finished = 0;
  initial while (!finished) #5 clk = ~clk;

  ann_model_if vif (clk);
  ann_model_intelligence_design fixture (
    .clk(clk), .rst_n(vif.rst_n), .start(vif.start), .op(vif.op),
    .a(vif.a), .b(vif.b), .ready(vif.ready), .result(vif.result), .flag(vif.flag)
  );

  task automatic run_vectors;
    vector_t v;
    vif.reset_dut();
    for (int i = 0; i < COUNT; i++) begin
      v = get_vector(i);
      vif.present(v);
      check_sample(i, v, vif.snapshot(), TOLERANCE);
      vif.retire();
    end
  endtask

  initial begin
    run_vectors();
    $display("PASS ann_model_intelligence_procedures %0d vectors", COUNT);
    finished = 1;
  end
endmodule
