// Expose bus signals to drivers and monitors through a shared virtual interface.
interface peripheral_uvm_if;

  // Control flags
  bit has_checks = 1;
  bit has_coverage = 1;

  // Actual Signals
  logic pclk;
  logic presetn;

  // Address and write controls of the peripheral access.
  logic [15:0] paddr;
  logic [ 1:0] pstrb;
  logic        pwrite;
  logic        pready;
  logic        psel;
  // Input operand words for this transaction.
  wire  [ 7:0] pwdata;
  // Read data returned during the APB access phase.
  logic [ 7:0] prdata;
  logic        penable;
  logic        pslverr;

  // Select the driver for the bidirectional data path.
  logic rw;

  assign pwdata = rw ? prdata : 8'bz;

  // Coverage and assertions to be implemented here.

endinterface : peripheral_uvm_if
