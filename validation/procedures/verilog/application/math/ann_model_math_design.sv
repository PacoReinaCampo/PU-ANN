`timescale 1ns/1ps

package ann_model_math_data;
  import ann_model_vectors::*;
  // Binary64 references from 80-digit exp(+x) and exp(-x). OP selects cosh or sinh.
  localparam int COUNT = 28;
  localparam int TOLERANCE = 2;

  function automatic vector_t get_vector(input int index);
    case (index)
      0: return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h3ff0000000000000, 1'b0};
      1: return {1'b0, 64'h3ff0000000000000, 64'h0000000000000000, 64'h3ff8b07551d9f550, 1'b0};
      2: return {1'b0, 64'h3fe0000000000000, 64'h0000000000000000, 64'h3ff20ac1862ae8d0, 1'b0};
      3: return {1'b0, 64'hbff0000000000000, 64'h0000000000000000, 64'h3ff8b07551d9f550, 1'b0};
      4: return {1'b0, 64'h4000000000000000, 64'h0000000000000000, 64'h400e18fa0df2d9bc, 1'b0};
      5: return {1'b0, 64'hc000000000000000, 64'h0000000000000000, 64'h400e18fa0df2d9bc, 1'b0};
      6: return {1'b0, 64'h3fd0000000000000, 64'h0000000000000000, 64'h3ff080ab05ca6146, 1'b0};
      7: return {1'b0, 64'hbfd0000000000000, 64'h0000000000000000, 64'h3ff080ab05ca6146, 1'b0};
      8: return {1'b0, 64'h3ff8000000000000, 64'h0000000000000000, 64'h4002d1bc21e22022, 1'b0};
      9: return {1'b0, 64'hbff8000000000000, 64'h0000000000000000, 64'h4002d1bc21e22022, 1'b0};
      10: return {1'b0, 64'h4010000000000000, 64'h0000000000000000, 64'h403b4ee858de3e80, 1'b0};
      11: return {1'b0, 64'hc010000000000000, 64'h0000000000000000, 64'h403b4ee858de3e80, 1'b0};
      12: return {1'b0, 64'h401a000000000000, 64'h0000000000000000, 64'h4074c92524bd9ddc, 1'b0};
      13: return {1'b0, 64'hc01a000000000000, 64'h0000000000000000, 64'h4074c92524bd9ddc, 1'b0};
      14: return {1'b1, 64'h0000000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      15: return {1'b1, 64'h3ff0000000000000, 64'h0000000000000000, 64'h3ff2cd9fc44eb982, 1'b0};
      16: return {1'b1, 64'h3fe0000000000000, 64'h0000000000000000, 64'h3fe0acd00fe63b97, 1'b0};
      17: return {1'b1, 64'hbff0000000000000, 64'h0000000000000000, 64'hbff2cd9fc44eb982, 1'b0};
      18: return {1'b1, 64'h4000000000000000, 64'h0000000000000000, 64'h400d03cf63b6e19f, 1'b0};
      19: return {1'b1, 64'hc000000000000000, 64'h0000000000000000, 64'hc00d03cf63b6e19f, 1'b0};
      20: return {1'b1, 64'h3fd0000000000000, 64'h0000000000000000, 64'h3fd02accd9d08102, 1'b0};
      21: return {1'b1, 64'hbfd0000000000000, 64'h0000000000000000, 64'hbfd02accd9d08102, 1'b0};
      22: return {1'b1, 64'h3ff8000000000000, 64'h0000000000000000, 64'h400108c3aabd6a60, 1'b0};
      23: return {1'b1, 64'hbff8000000000000, 64'h0000000000000000, 64'hc00108c3aabd6a60, 1'b0};
      24: return {1'b1, 64'h4010000000000000, 64'h0000000000000000, 64'h403b4a3803703631, 1'b0};
      25: return {1'b1, 64'hc010000000000000, 64'h0000000000000000, 64'hc03b4a3803703631, 1'b0};
      26: return {1'b1, 64'h401a000000000000, 64'h0000000000000000, 64'h4074c91efc453b37, 1'b0};
      27: return {1'b1, 64'hc01a000000000000, 64'h0000000000000000, 64'hc074c91efc453b37, 1'b0};
      default: $fatal(1, "Invalid math vector %0d", index);
    endcase
  endfunction
endpackage

module ann_model_math_design (
  input logic clk, rst_n, start, op,
  input logic [63:0] a, b,
  output logic ready,
  output logic [63:0] result,
  output logic flag
);
  wire cosh_ready, sinh_ready;
  wire [63:0] cosh_result, sinh_result;
  assign flag = 0;
  assign ready = op ? sinh_ready : cosh_ready;
  assign result = op ? sinh_result : cosh_result;

  model_scalar_cosh_function cosh_dut (
    .CLK(clk), .RST(rst_n), .START(start && !op), .READY(cosh_ready), .DATA_IN(a), .DATA_OUT(cosh_result)
  );
  model_scalar_sinh_function sinh_dut (
    .CLK(clk), .RST(rst_n), .START(start && op), .READY(sinh_ready), .DATA_IN(a), .DATA_OUT(sinh_result)
  );
endmodule
