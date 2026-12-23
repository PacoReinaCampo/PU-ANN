`timescale 1ns / 1ps

// Pair arithmetic requests with their expected data and status.
package ann_model_arithmetic_data_pkg;
  import ann_model_vectors_pkg::*;
  // Unsigned carry / borrow, including wraparound at 64 bits.
  localparam int COUNT = 15;
  localparam int TOLERANCE = 0;

  // Select the request and expected response by transaction index.
  function automatic vector_t get_vector(  /* Test vector number. */ input int index);
    case (index)
      0:       return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      1:       return {1'b0, 64'h0000000000000013, 64'h0000000000000017, 64'h000000000000002a, 1'b0};
      2:       return {1'b1, 64'h0000000000000017, 64'h0000000000000013, 64'h0000000000000004, 1'b0};
      3:       return {1'b1, 64'h0000000000000000, 64'h0000000000000001, 64'hffffffffffffffff, 1'b1};
      4:       return {1'b0, 64'hffffffffffffffff, 64'h0000000000000001, 64'h0000000000000000, 1'b1};
      5:       return {1'b0, 64'h7fffffffffffffff, 64'h0000000000000001, 64'h8000000000000000, 1'b0};
      6:       return {1'b1, 64'hffffffffffffffff, 64'hffffffffffffffff, 64'h0000000000000000, 1'b0};
      7:       return {1'b0, 64'hffffffffffffffff, 64'hffffffffffffffff, 64'hfffffffffffffffe, 1'b1};
      8:       return {1'b1, 64'h8000000000000000, 64'h0000000000000001, 64'h7fffffffffffffff, 1'b0};
      9:       return {1'b1, 64'h0000000000000000, 64'hffffffffffffffff, 64'h0000000000000001, 1'b1};
      10:      return {1'b0, 64'haaaaaaaaaaaaaaaa, 64'h5555555555555555, 64'hffffffffffffffff, 1'b0};
      11:      return {1'b0, 64'h8000000000000000, 64'h8000000000000000, 64'h0000000000000000, 1'b1};
      12:      return {1'b1, 64'h8000000000000000, 64'hffffffffffffffff, 64'h8000000000000001, 1'b1};
      13:      return {1'b0, 64'h7fffffffffffffff, 64'h7fffffffffffffff, 64'hfffffffffffffffe, 1'b0};
      14:      return {1'b1, 64'h12345678abcdef01, 64'hda00001a00000031, 64'h3834565eabcdeed0, 1'b1};
      default: $fatal(1, "Invalid arithmetic vector %0d", index);
    endcase
  endfunction
endpackage

// Adapt the arithmetic interface to the shared transaction driver.
module ann_model_arithmetic_design (
  // Clocked request and completion interface for the test driver.
  input  logic        clk,
  input  logic        rst_n,
  input  logic        start,
  input  logic        op,
  input  logic [63:0] a,
  input  logic [63:0] b,
  output logic        ready,
  output logic [63:0] result,
  output logic        flag
);
  // Check the signed 128-bit product alongside the unsigned carry or borrow.
  wire                add_ready;
  wire                mul_ready;
  wire        [ 63:0] high_word;
  wire        [ 63:0] low_word;
  wire signed [127:0] product = $signed(a) * $signed(b);
  // Retain the partial result of the addition.
  logic               added;

  // Exercise addition and subtraction with the selected operands.
  model_scalar_integer_adder u_adder (
    .CLK         (clk),
    .RST         (rst_n),
    .START       (start),
    .READY       (add_ready),
    .OPERATION   (op),
    .DATA_A_IN   (a),
    .DATA_B_IN   (b),
    .DATA_OUT    (result),
    .OVERFLOW_OUT(flag)
  );
  // Exercise multiplication on the operand pair.
  model_scalar_integer_multiplier u_multiplier (
    .CLK         (clk),
    .RST         (rst_n),
    .START       (start),
    .READY       (mul_ready),
    .DATA_A_IN   (a),
    .DATA_B_IN   (b),
    .DATA_OUT    (low_word),
    .OVERFLOW_OUT(high_word)
  );

  assign ready = mul_ready;
  // Capture partial sums when the corresponding results are valid.
  always @(posedge clk) begin : p_collect_sums
    if (!rst_n || start) added <= 0;
    else begin
      if (add_ready && added) $fatal(1, "Duplicate adder completion");
      if (add_ready) added <= 1;
      if (mul_ready && (!(added || add_ready) || {high_word, low_word} !== product))
        $fatal(1, "Missing sum or invalid 128-bit product");
    end
  end
endmodule
