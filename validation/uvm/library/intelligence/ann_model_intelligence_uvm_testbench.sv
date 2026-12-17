`timescale 1ns/1ps

// Select the ANN controller and the standard model_fnn and model_lstm variants.
// Compile the DUT, tasks/verilog/library/ann_model_vectors.sv, tasks/verilog/application/intelligence/ann_model_intelligence_design.sv,
// uvm/library/ann_model_uvm_pkg.sv and uvm/application/intelligence/ann_model_intelligence_uvm_design.sv first.
module ann_model_intelligence_uvm_testbench;
  import ann_model_vectors::*;
  import ann_model_intelligence_data::*;
  import uvm_pkg::*;
  import ann_model_uvm_pkg::*;

  bit clk = 0;
  always #5 clk = ~clk;
  ann_model_if vif (clk);
  ann_model_intelligence_uvm_design binding_i (vif);

  initial begin
    ann_sequence seq;
    seq = new("seq");
    seq.tolerance = TOLERANCE;
    for (int i = 0; i < COUNT; i++) seq.vectors.push_back(get_vector(i));
    uvm_config_db#(virtual ann_model_if)::set(null, "uvm_test_top", "vif", vif);
    uvm_config_db#(ann_sequence)::set(null, "uvm_test_top", "seq", seq);
    run_test("ann_model_test");
  end
endmodule
