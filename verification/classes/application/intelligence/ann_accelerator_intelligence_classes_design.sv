// Bind the shared tasks/verilog/application/intelligence fixture to the classes virtual interface.
module ann_accelerator_intelligence_classes_design (
  // Shared interface for driving requests and sampling responses.
  ann_accelerator_if vif
);
  // Apply interface requests to the selected design and return sampled responses.
  ann_accelerator_intelligence_design u_fixture (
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
