// Bind the shared tasks/verilog/application/intelligence fixture to the classes virtual interface.
module ann_model_intelligence_classes_design (ann_model_if vif);
  ann_model_intelligence_design fixture (
    .clk(vif.clk), .rst_n(vif.rst_n), .start(vif.start), .op(vif.op),
    .a(vif.a), .b(vif.b), .ready(vif.ready), .result(vif.result), .flag(vif.flag)
  );
endmodule
