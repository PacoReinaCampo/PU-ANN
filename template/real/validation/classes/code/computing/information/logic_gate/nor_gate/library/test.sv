`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
`include "environment.sv"

// Create and run the mailbox-based switch environment.
class test;
  // Verification environment shared by the switch tests.
  environment switch_env;

  function new();
    switch_env = new;
  endfunction

  // Execute the component transaction loop.
  task run();
    switch_env.run();
  endtask
endclass
