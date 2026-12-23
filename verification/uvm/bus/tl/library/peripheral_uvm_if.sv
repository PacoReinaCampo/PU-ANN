// Expose bus signals to drivers and monitors through a shared virtual interface.
interface peripheral_uvm_if;

  // Control flags
  bit has_checks = 1;
  bit has_coverage = 1;

  // Actual Signals
  logic clk;
  logic rst;

  // Incoming address and burst attributes.
  logic [31:0] adri_i;
  // Data payload for the active write transfer.
  wire  [31:0] d_i;
  // Transfer size and byte lane information.
  logic [ 3:0] size_i;
  logic        we_i;
  logic [ 1:0] type_i;
  logic [ 2:0] prot_i;
  logic        lock_i;
  logic        stb_i;

  // Transfer completion returned to the master.
  logic        ack_o;
  logic        err_o;
  logic [31:0] q_o;

  // Indicate the active read and write directions.
  logic sig_read;
  logic sig_write;

  // Select the driver for the bidirectional data path.
  logic rw;

  assign d_i = rw ? q_o : 32'bz;

  // Coverage and assertions to be implemented here.

endinterface : peripheral_uvm_if
