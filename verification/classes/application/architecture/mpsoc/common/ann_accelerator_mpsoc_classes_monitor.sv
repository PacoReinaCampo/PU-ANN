`timescale 1ns / 1ps

// One bus request must retire exactly once before the next request.
module ann_accelerator_mpsoc_classes_monitor (
  // Clocked request and completion interface for the test driver.
  input wire clk,
  input wire rst_n,
  input wire start,
  input wire ready
);
  // Track the outstanding request and its response.
  bit pending;
  // Observe request timing independently of the stimulus driver.
  always @(posedge clk) begin : p_request_monitor
    if (!rst_n) pending <= 0;
    else if (start) begin
      if (pending) $fatal(1, "Overlapping bus request");
      pending <= 1;
    end else if (ready) begin
      if (!pending) $fatal(1, "Unexpected bus response");
      pending <= 0;
    end
  end
endmodule
