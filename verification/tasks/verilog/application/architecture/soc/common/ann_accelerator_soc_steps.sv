`timescale 1ns / 1ps

// Define the register transactions shared by the SoC bus fixtures.
package ann_accelerator_soc_steps_pkg;
  import ann_accelerator_vectors_pkg::*;
  // Number of architecture-specific test transactions.
  localparam int ARCH_COUNT = 28;

  function automatic vector_t arch_step(input int index,  // Transaction index in the test sequence.
                                        input bit halfword);
    case (index)
      // Distinct operands in banks 0 and 1.
      0:       return write_reg(64'h0, 64'h25, 1'b0);
      1:       return write_reg(64'h4, 64'h5, 1'b0);
      2:       return write_reg(64'h100, 64'h13, 1'b0);
      3:       return write_reg(64'h104, 64'h7, 1'b0);
      4:       return read_reg(64'h0, 64'h25, 1'b0);
      5:       return read_reg(64'h100, 64'h13, 1'b0);
      6:       return read_reg(64'h200, 64'h0, !halfword);
      // SIMD: issue once, retire both lanes. Either alias selects the common command.
      7:       return write_reg(64'h8, 64'h1, 1'b0);
      8:       return read_reg(64'hc, 64'h1, 1'b0);
      9:       return read_reg(64'h10c, 64'h1, 1'b0);
      10:      return read_reg(64'h10, 64'h2a, 1'b0);
      11:      return read_reg(64'h110, 64'h1a, 1'b0);
      12:      return write_reg(64'h108, 64'h3, 1'b0);
      13:      return read_reg(64'h10, 64'h20, 1'b0);
      14:      return read_reg(64'h110, 64'hc, 1'b0);
      15:      return write_reg(64'h8, 64'h8, 1'b0);
      16:      return read_reg(64'h10c, 64'h0, 1'b0);
      // Check common shape and abort with independent ANN samples.
      17:      return write_reg(64'h14, 64'h111211, 1'b0);
      18:      return read_reg(64'h114, halfword ? 64'h1211 : 64'h111211, 1'b0);
      19:      return write_reg(64'h30, 64'h7, 1'b0);
      20:      return write_reg(64'h130, 64'h8, 1'b0);
      21:      return read_reg(64'h30, 64'h7, 1'b0);
      22:      return read_reg(64'h130, 64'h8, 1'b0);
      23:      return write_reg(64'h8, 64'h5, 1'b0);
      24:      return read_reg(64'h10c, 64'h2, 1'b0);
      25:      return write_reg(64'h108, 64'h10, 1'b0);
      26:      return read_reg(64'hc, 64'h0, 1'b0);
      27:      return read_reg(64'h10c, 64'h0, 1'b0);
      default: $fatal(1, "Invalid architecture vector %0d", index);
    endcase
  endfunction
endpackage
