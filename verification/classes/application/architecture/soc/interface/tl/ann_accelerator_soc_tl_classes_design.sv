// Bind the shared tasks/verilog/application/architecture/soc/interface/tl fixture to the classes virtual interface.
module ann_accelerator_soc_tl_classes_design (ann_accelerator_if vif);
  ann_accelerator_soc_classes_monitor monitor_i (vif.clk, vif.rst_n, vif.start, vif.ready);
  ann_accelerator_soc_tl_design fixture (
    .clk(vif.clk), .rst_n(vif.rst_n), .start(vif.start), .op(vif.op),
    .a(vif.a), .b(vif.b), .ready(vif.ready), .result(vif.result), .flag(vif.flag)
  );
endmodule
