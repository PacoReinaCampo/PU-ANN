// Share the detector clock, reset, serial input and match indication.
interface design_if (
  // Start the simulation clock at the low level.
  input bit clk
);

  // Declaration of signals
  logic rst;
  logic in;
  logic out;

  // Clocking block
  clocking cb @(posedge clk);
    default input #1step output #3ns;
    input out;
    output in;
  endclocking
endinterface
