import peripheral_ahb4_pkg::*;

// Expose bus signals to drivers and monitors through a shared virtual interface.
interface peripheral_uvm_if;

  // Control flags
  bit has_checks = 1;
  bit has_coverage = 1;

  // Actual Signals
  logic hclk;
  logic hresetn;

  // AHB address selection and transfer attributes.
  logic                  hsel;
  logic [HADDR_SIZE-1:0] haddr;
  // Input operand words for this transaction.
  wire  [HDATA_SIZE-1:0] hwdata;
  // AHB read data and response status.
  logic [HDATA_SIZE-1:0] hrdata;
  logic                  hwrite;
  logic [           2:0] hburst;
  logic [           2:0] hsize;
  logic [           3:0] hprot;
  logic [           1:0] htrans;
  logic                  hmastlock;
  logic                  hreadyout;
  logic                  hready;
  logic                  hresp;

  // Select the driver for the bidirectional data path.
  logic rw;

  assign hwdata = rw ? hrdata : 32'bz;

  // Coverage and assertions to be implemented here.

endinterface : peripheral_uvm_if
