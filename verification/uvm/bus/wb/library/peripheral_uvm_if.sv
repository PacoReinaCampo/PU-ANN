// Expose bus signals to drivers and monitors through a shared virtual interface.
interface peripheral_uvm_if;

  // Control flags
  bit has_checks = 1;
  bit has_coverage = 1;

  // Actual Signals
  logic clk;
  logic rst;

  // Incoming address and burst attributes.
  logic [31:0] adr_i;
  // Write payload and transfer attributes.
  wire  [31:0] dat_i;
  // Byte lane selection and transfer controls.
  logic [ 3:0] sel_i;
  logic        we_i;
  logic [ 1:0] bte_i;
  logic [ 2:0] cti_i;
  logic        cyc_i;
  logic        stb_i;

  // Transfer completion returned to the master.
  logic        ack_o;
  logic        err_o;
  logic [31:0] dat_o;

  // Indicate the active read and write directions.
  logic sig_read;
  logic sig_write;

  // Select the driver for the bidirectional data path.
  logic rw;

  assign dat_i = rw ? dat_o : 32'bz;

  // Coverage and assertions to be implemented here.

endinterface : peripheral_uvm_if
