`timescale 1ns / 1ps

// Define the register transactions shared by the PU bus fixtures.
package ann_accelerator_pu_steps_pkg;
  import ann_accelerator_vectors_pkg::*;
  // Number of architecture-specific test transactions.
  localparam int ARCH_COUNT = 6;

  function automatic vector_t arch_step(input int index,  // Transaction index in the test sequence.
                                        input bit halfword);
    case (index)
      // SISD: the second bank must not alias the first.
      0:       return write_reg(64'h0, 64'h25, 1'b0);
      1:       return read_reg(64'h100, 64'h0, !halfword);
      2:       return read_reg(64'h0, 64'h25, 1'b0);
      3:       return write_reg(64'h4, 64'h5, 1'b0);
      4:       return write_reg(64'h8, 64'h3, 1'b0);
      5:       return read_reg(64'h10, 64'h20, 1'b0);
      default: $fatal(1, "Invalid architecture vector %0d", index);
    endcase
  endfunction
endpackage
