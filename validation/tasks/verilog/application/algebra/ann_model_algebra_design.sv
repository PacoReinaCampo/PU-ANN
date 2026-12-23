`timescale 1ns / 1ps

// Pair algebra requests with their expected data and status.
package ann_model_algebra_data_pkg;
  import ann_model_vectors_pkg::*;
  // Row-major 2 x 2 matrices, most significant 16-bit element first.
  // OP=1 checks the running dot product for [a,1,a] and [1,b,b].
  localparam int COUNT = 14;
  localparam int TOLERANCE = 0;

  // Select the request and expected response by transaction index.
  function automatic vector_t get_vector(  /* Test vector number. */ input int index);
    case (index)
      0:       return {1'b0, 64'h0001000200030004, 64'h0000000000000000, 64'h0001000300020004, 1'b0};
      1:       return {1'b0, 64'hdeadbeef12345678, 64'h0000000000000000, 64'hdead1234beef5678, 1'b0};
      2:       return {1'b0, 64'hffff0000aaaa5555, 64'h0000000000000000, 64'hffffaaaa00005555, 1'b0};
      3:       return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h0000000000000000, 1'b0};
      4:       return {1'b0, 64'h0001000000000001, 64'h0000000000000000, 64'h0001000000000001, 1'b0};
      5:       return {1'b0, 64'h0000000080000000, 64'h0000000000000000, 64'h0000800000000000, 1'b0};
      6:       return {1'b0, 64'h0000800000000000, 64'h0000000000000000, 64'h0000000080000000, 1'b0};
      7:       return {1'b0, 64'h7fff8000ffff0000, 64'h0000000000000000, 64'h7fffffff80000000, 1'b0};
      8:       return {1'b1, 64'h3ff0000000000000, 64'h3ff0000000000000, 64'h4008000000000000, 1'b0};
      9:       return {1'b1, 64'hbff0000000000000, 64'h3ff0000000000000, 64'hbff0000000000000, 1'b0};
      10:      return {1'b1, 64'h3fe0000000000000, 64'h3fd0000000000000, 64'h3fec000000000000, 1'b0};
      11:      return {1'b1, 64'hbfd0000000000000, 64'hbfe0000000000000, 64'hbfe4000000000000, 1'b0};
      12:      return {1'b1, 64'h4000000000000000, 64'hbff0000000000000, 64'hbff0000000000000, 1'b0};
      13:      return {1'b1, 64'h3ff8000000000000, 64'h3fd0000000000000, 64'h4001000000000000, 1'b0};
      default: $fatal(1, "Invalid algebra vector %0d", index);
    endcase
  endfunction
endpackage

// Adapt the algebra interface to the shared transaction driver.
module ann_model_algebra_design (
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
  // Coordinate the requested input element.
  wire           request_i;
  wire           request_j;
  wire           valid_i;
  wire           valid_j;
  wire           complete;
  wire    [63:0] data_out;
  // Input data presented to the design under test.
  logic   [63:0] data_in;
  integer        sent;
  integer        received;

  // Observe completion and sample validity for the dot product.
  wire        dot_valid;
  wire        dot_ready;
  wire [63:0] dot_result;
  wire [63:0] dot_a = received == 1 ? 64'h3ff0000000000000 : a;
  wire [63:0] dot_b = received == 0 ? 64'h3ff0000000000000 : b;
  wire        feed = op && !dot_valid;
  // Check the accumulated dot product for the supplied operand pairs.
  model_dot_product u_dot (
    .CLK             (clk),
    .RST             (rst_n),
    .START           (start && op),
    .READY           (dot_ready),
    .DATA_A_IN_ENABLE(feed),
    .DATA_B_IN_ENABLE(feed),
    .DATA_OUT_ENABLE (dot_valid),
    .LENGTH_IN       (4'd3),
    .DATA_A_IN       (dot_a),
    .DATA_B_IN       (dot_b),
    .DATA_OUT        (dot_result)
  );

  // Check the order of the transposed output elements.
  model_matrix_transpose u_transpose (
    .CLK              (clk),
    .RST              (rst_n),
    .START            (start && !op),
    .READY            (complete),
    .DATA_IN_I_ENABLE (request_i),
    .DATA_IN_J_ENABLE (request_j),
    .DATA_I_ENABLE    (request_i),
    .DATA_J_ENABLE    (request_j),
    .DATA_OUT_I_ENABLE(valid_i),
    .DATA_OUT_J_ENABLE(valid_j),
    .SIZE_I_IN        (4'd2),
    .SIZE_J_IN        (4'd2),
    .DATA_IN          (data_in),
    .DATA_OUT         (data_out)
  );

  assign flag = 1'b0;
  // Select the element returned by the active unit.
  always_comb begin : p_select_element
    data_in = (a >> (48 - 16 * (sent % 4))) & 64'hffff;
  end

  // Advance the bus transfer and capture the returned status.
  always @(posedge clk) begin : p_transfer
    ready <= 0;
    if (!rst_n || start) begin
      sent     <= 0;
      received <= 0;
      result   <= 0;
    end else if (op) begin
      if (dot_valid) begin
        if (dot_ready !== (received == 2)) $fatal(1, "Invalid dot product length");
        received <= received + 1;
        if ((received == 0 && dot_result !== a) || (received == 1 && dot_result !== $realtobits(
            $bitstoreal(a) + $bitstoreal(b)
          )))
          $fatal(1, "Invalid partial sum");
        result <= dot_result;
        ready  <= dot_ready;
      end else if (dot_ready) $fatal(1, "Missing dot product sample");
    end else begin
      if (request_j) sent <= sent + 1;
      if (valid_j) begin
        if (data_out[63:16] !== 0 || valid_i !== (received % 2 == 1))
          $fatal(1, "Invalid transpose element or row boundary");
        result   <= {result[47:0], data_out[15:0]};
        received <= received + 1;
      end
      if (complete) begin
        if (!valid_j || received != 3 || sent != 4) $fatal(1, "Invalid transpose length");
        ready <= 1;
      end
    end
  end
endmodule
