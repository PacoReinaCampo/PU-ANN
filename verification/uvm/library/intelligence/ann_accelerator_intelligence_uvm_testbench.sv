`timescale 1ns / 1ps

// Compile the DUT, tasks/verilog/library/ann_accelerator_vectors.sv, tasks/verilog/application/intelligence/ann_accelerator_intelligence_design.sv,
// uvm/library/ann_accelerator_uvm_pkg.sv and uvm/application/intelligence/ann_accelerator_intelligence_uvm_design.sv first.
module ann_accelerator_intelligence_uvm_testbench;
  import ann_accelerator_vectors_pkg::*;
  import ann_accelerator_intelligence_data_pkg::*;
  import uvm_pkg::*;
  import ann_accelerator_uvm_pkg::*;

  // Start the simulation clock at the low level.
  bit clk = 0;
  // Toggle the simulation clock at each half-period.
  always begin : p_clock
    #5 clk = ~clk;
  end
  // Share signal values between the fixture and the test driver.
  ann_accelerator_if u_vif (clk);
  // Bind the signal-level fixture to the shared transaction interface.
  ann_accelerator_intelligence_uvm_design u_binding (u_vif);

  // Start the test sequence and coordinate simulation completion.
  initial begin : p_run_test
    // Ordered stimulus sequence selected for this run.
    ann_sequence seq;
    seq           = new("seq");
    seq.tolerance = TOLERANCE;
    for (int i = 0; i < COUNT; i++) seq.vectors.push_back(get_vector(i));
    uvm_config_db#(virtual ann_accelerator_if)::set(null, "uvm_test_top", "vif", u_vif);
    uvm_config_db#(ann_sequence)::set(null, "uvm_test_top", "seq", seq);
    run_test("ann_accelerator_test");
  end
endmodule
