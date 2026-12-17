`timescale 1ns/1ps

module ann_accelerator_mpsoc_ahb4_procedures_testbench;
`ifdef ANN_DUMP
  initial begin
    $dumpfile("system.vcd");
    $dumpvars(0, ann_accelerator_mpsoc_ahb4_procedures_testbench);
  end
`endif
  import ann_accelerator_vectors::*;
  import ann_accelerator_mpsoc_ahb4_data::*;

  wire clk;
  bit finished = 0;
  ann_accelerator_mpsoc_procedures_clock clock_i (finished, clk);

  ann_accelerator_if vif (clk);
  ann_accelerator_mpsoc_ahb4_design fixture (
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
    $display("PASS ann_accelerator_mpsoc_ahb4_procedures %0d vectors", COUNT);
    finished = 1;
  end
endmodule
