`timescale 1ns / 1ps

// Define the register transactions shared by the MPSoC bus fixtures.
package ann_accelerator_mpsoc_steps_pkg;
  import ann_accelerator_vectors_pkg::*;
  // Number of architecture-specific test transactions.
  localparam int ARCH_COUNT = 25;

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
      // Bit 62 marks status reads while CPU 1 also asserts the shared IRQ.
      // MIMD: hold CPU 0 in an ANN request while CPU 1 executes a subtraction.
      7:       return write_reg(64'h8, 64'h5, 1'b0);
      8:       return read_reg(64'hc, 64'h2, 1'b0);
      9:       return read_reg(64'h10c, 64'h0, 1'b0);
      10:      return write_reg(64'h108, 64'h3, 1'b0);
      11:      return read_reg(64'h10c, 64'h1, 1'b0);
      12:      return read_reg(64'h110, 64'hc, 1'b0);
      13:      return read_reg(64'h400000000000000c, 64'h2, 1'b0);
      14:      return write_reg(64'h8, 64'h10, 1'b0);
      15:      return read_reg(64'h10c, 64'h1, 1'b0);
      // CPU 0 completes an addition without disturbing CPU 1 or its interrupt.
      16:      return write_reg(64'h8, 64'h1, 1'b0);
      17:      return read_reg(64'h400000000000000c, 64'h1, 1'b0);
      18:      return read_reg(64'h10, 64'h2a, 1'b0);
      19:      return read_reg(64'h110, 64'hc, 1'b0);
      20:      return write_reg(64'h8, 64'h8, 1'b0);
      21:      return read_reg(64'h400000000000000c, 64'h0, 1'b0);
      22:      return read_reg(64'h10c, 64'h1, 1'b0);
      23:      return write_reg(64'h108, 64'h8, 1'b0);
      24:      return read_reg(64'hc, 64'h0, 1'b0);
      default: $fatal(1, "Invalid architecture vector %0d", index);
    endcase
  endfunction
endpackage
