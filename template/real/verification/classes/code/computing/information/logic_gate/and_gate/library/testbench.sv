`include "switch_if.sv"
`include "test.sv"

// Release the switch from reset and run the mailbox test on the shared interface.
module testbench;
  // Clock used to drive and sample the test interface.
  reg clk;

  // Connect the transaction components to the design pins.
  switch_if u_interface (.clk(clk));

  // Route test transactions between the switch ports.
  switch u_switch (
    .clk   (clk),
    .rstn  (u_interface.rstn),
    .addr  (u_interface.addr),
    .data  (u_interface.data),
    .vld   (u_interface.vld),
    .addr_a(u_interface.addr_a),
    .data_a(u_interface.data_a),
    .addr_b(u_interface.addr_b),
    .data_b(u_interface.data_b)
  );

  // Test object that controls the switch environment.
  test switch_test;

  // Keep the clock between the DUT and stimulus to preserve the XSim random sequence.
  always begin : p_clock
    #10 clk = ~clk;
  end

  // Start the test sequence and coordinate simulation completion.
  initial begin : p_run_test
    {clk, u_interface.rstn} <= 0;

    // Apply reset and start stimulus
    #20 u_interface.rstn <= 1;
    switch_test                = new;
    switch_test.switch_env.vif = u_interface;
    switch_test.run();

    // Because multiple components and clock are running
    // in the background, we need to call $finish explicitly
    #50 $finish;
  end

  // System tasks to dump VCD waveform file
  initial begin : p_record_waveforms
    $dumpvars;
    $dumpfile("dump.vcd");
  end
endmodule
