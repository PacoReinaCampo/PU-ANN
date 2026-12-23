// Bind the shared tasks/verilog/application/architecture/mpsoc/interface/wb fixture to the classes virtual interface.
module ann_accelerator_mpsoc_wb_classes_design (
  // Shared interface for driving requests and sampling responses.
  ann_accelerator_if vif
);
  // Observe bus transfers independently of command generation.
  ann_accelerator_mpsoc_classes_monitor u_monitor (
    vif.clk,
    vif.rst_n,
    vif.start,
    vif.ready
  );
  // Apply interface requests to the selected design and return sampled responses.
  ann_accelerator_mpsoc_wb_design u_fixture (
    .clk   (vif.clk),
    .rst_n (vif.rst_n),
    .start (vif.start),
    .op    (vif.op),
    .a     (vif.a),
    .b     (vif.b),
    .ready (vif.ready),
    .result(vif.result),
    .flag  (vif.flag)
  );
endmodule
