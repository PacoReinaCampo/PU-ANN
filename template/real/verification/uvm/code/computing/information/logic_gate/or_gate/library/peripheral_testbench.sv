`include "uvm_macros.svh"
import uvm_pkg::*;

`include "design_if.sv"
`include "peripheral_test.sv"

// Publish the detector interface to UVM before starting the sample test.
module peripheral_testbench;
  // Clock declaration
  reg clk;

  // Clock Generation
  always begin : p_clock
    #10 clk = ~clk;
  end

  // Virtual interface
  design_if u_interface (.clk(clk));

  // DUT instantiation
  fsm u_detector (
    .clk(clk),
    .rst(u_interface.rst),

    .in (u_interface.in),
    .out(u_interface.out)
  );

  // Start the test sequence and coordinate simulation completion.
  initial begin : p_run_test
    clk <= 0;

    // Publish the virtual interface before UVM builds the test hierarchy.
    uvm_config_db#(virtual design_if)::set(null, "uvm_test_top", "design_if", u_interface);

    // Calling TestCase
    run_test("peripheral_sample");
  end
endmodule
