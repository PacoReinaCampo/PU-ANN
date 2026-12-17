// Bind the shared tasks/verilog/application/architecture/mpsoc/interface/apb4 fixture to the classes virtual interface.
module ann_model_mpsoc_apb4_classes_design (ann_model_if vif);
  ann_model_mpsoc_classes_monitor monitor_i (vif.clk, vif.rst_n, vif.start, vif.ready);
  ann_model_mpsoc_apb4_design fixture (
    .clk(vif.clk), .rst_n(vif.rst_n), .start(vif.start), .op(vif.op),
    .a(vif.a), .b(vif.b), .ready(vif.ready), .result(vif.result), .flag(vif.flag)
  );
endmodule
