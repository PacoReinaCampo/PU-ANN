`timescale 1ns / 1ps

// Generate clock edges for the MPSoC procedures bench until the stimulus finishes.
module ann_accelerator_mpsoc_procedures_clock (
  // Signal test completion to the clock generator.
  input  wire finished,
  output bit  clk
);
  // Bound the test duration while generating the clock.
  initial begin : p_clock_watchdog
    clk = 0;
    while (!finished) begin
      #5 clk = ~clk;
      if ($time > 5000000) $fatal(1, "Architecture test timed out");
    end
  end
endmodule
