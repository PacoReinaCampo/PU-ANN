`timescale 1ns/1ps

// Compile the DUT, tasks/verilog/library/ann_accelerator_vectors.sv, tasks/verilog/application/intelligence/ann_accelerator_intelligence_design.sv,
// uvm/library/ann_accelerator_uvm_pkg.sv and uvm/application/intelligence/ann_accelerator_intelligence_uvm_design.sv first.
module ann_accelerator_intelligence_uvm_testbench;
  import ann_accelerator_vectors::*;
  import ann_accelerator_intelligence_data::*;
  import uvm_pkg::*;
  import ann_accelerator_uvm_pkg::*;

  bit clk = 0;
  always #5 clk = ~clk;
  ann_accelerator_if vif (clk);
  ann_accelerator_intelligence_uvm_design binding_i (vif);

  initial begin
    ann_sequence seq;
    seq = new("seq");
    seq.tolerance = TOLERANCE;
    for (int i = 0; i < COUNT; i++) seq.vectors.push_back(get_vector(i));
    uvm_config_db#(virtual ann_accelerator_if)::set(null, "uvm_test_top", "vif", vif);
    uvm_config_db#(ann_sequence)::set(null, "uvm_test_top", "seq", seq);
    run_test("ann_accelerator_test");
  end
endmodule
