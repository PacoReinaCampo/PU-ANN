`define PERIPHERAL_UVM_ADDR_WIDTH 16

`include "peripheral_uvm_pkg.sv"
`include "peripheral_uvm_if.sv"

// Connect the bus fixture and publish its interface before the UVM run phase.
module peripheral_uvm_testbench;
  import uvm_pkg::*;
  import peripheral_uvm_pkg::*;
  `include "peripheral_uvm_test_library.sv"

  // SystemVerilog Interface
  peripheral_uvm_if u_vif ();

  // Connect the design under test to the stimulus and response signals.
  peripheral_design u_dut (
    u_vif.pclk,
    u_vif.presetn,

    u_vif.paddr,
    u_vif.pstrb,
    u_vif.pwrite,
    u_vif.pready,
    u_vif.psel,
    u_vif.pwdata,
    u_vif.prdata,
    u_vif.penable,
    u_vif.pslverr
  );

  // Publish the interface handle for the UVM components.
  initial begin : p_configure_interface
    // Share the virtual interface through the UVM configuration database.
    uvm_config_db#(virtual peripheral_uvm_if)::set(uvm_root::get(), "*", "vif", u_vif);

    // Enable wave dump
    $dumpfile("dump.vcd");
    $dumpvars(0);
  end

  // Calling TestCase
  initial begin : p_run_test
    run_test();  // Start the selected UVM test.
  end

  // Generate Reset
  initial begin : p_reset
    u_vif.presetn <= 1'b1;
    #50;
    u_vif.presetn <= 1'b0;
  end

  // Generate Clock
  always begin : p_clock
    #5 u_vif.pclk = ~u_vif.pclk;
  end

  // Establish the initial clock level before periodic toggling.
  initial begin : p_initialize_clock
    u_vif.pclk <= 1'b1;
  end

endmodule
