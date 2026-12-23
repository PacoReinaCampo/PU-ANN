`timescale 1ns / 1ps

// Shared request and scoreboard for the tasks, classes and UVM suites.
package ann_model_vectors_pkg;
  // First ANN frame. Initialize all eleven binary64 input slots.
  // D = [1, -1], RHO = 1. Equal key scores give attention weights of 1/2.
  // Use binary64 exp(-0.5) for both logistic results.
  localparam int ANN_STEPS = 22 + 49;
  localparam int BB_STEPS = 44 + 57;

  // Bundle a request with the data and status expected by the scoreboard.
  typedef struct packed {
    // Operation selector, operands and expected response fields.
    logic op;
    logic [63:0] a;
    logic [63:0] b;
    logic [63:0] expected;
    logic flag;
  } vector_t;

  // Bundle the observed result with its status flag.
  typedef struct packed {
    // Captured result word and associated status.
    logic [63:0] result;
    logic flag;
  } sample_t;

  function automatic void check_sample(input int index,  // Transaction index in the test sequence.
                                       input vector_t v,  // Expected transaction and status.
                                       input sample_t s,  // Response captured from the design.
                                       input int tolerance);
    // Absolute difference between expected and observed encodings.
    logic [63:0] delta;
    delta = (s.result >= v.expected) ? s.result - v.expected : v.expected - s.result;
    if ($isunknown(s) || s.flag !== v.flag || delta > tolerance)
      $fatal(1, "%m vector %0d got %h/%b, expected %h/%b", index, s.result, s.flag, v.expected, v.flag);
  endfunction

  function automatic vector_t write_reg(input logic [63:0] addr,  // Byte address of the register.
                                        input logic [63:0] data,  // Write payload.
                                        input logic error);
    return {1'b1, addr, data, 64'b0, error};
  endfunction

  function automatic vector_t read_reg(input logic [63:0] addr,  // Byte address of the register.
                                       input logic [63:0] data,  // Read payload.
                                       input logic error);
    return {1'b0, addr, 64'b0, data, error};
  endfunction

  function automatic vector_t ann_step(input int index,  // Transaction index in the test sequence.
                                       input bit halfword);
    // Number of register writes needed to supply all input words.
    int          words;
    logic [63:0] address;
    logic [63:0] data;
    words = halfword ? 44 : 22;
    if (index < words) begin
      address = 64'h30 + index * (halfword ? 2 : 4);
      data    = 0;
      if (halfword && (address == 64'h56 || address == 64'h76)) data = 64'h3ff0;
      if (!halfword && (address == 64'h54 || address == 64'h74)) data = 64'h3ff00000;
      return write_reg(address, data, 1'b0);
    end
    if (!halfword) begin
      case (index - words)
        // Reject an empty shape and check that START did not change status.
        0:       return write_reg(64'h14, 64'h0, 1'b0);
        1:       return write_reg(64'h08, 64'h5, 1'b1);
        2:       return read_reg(64'h0c, 64'h0, 1'b0);
        // X=W=R=S=M=1, L=2. Check both ends of the sample window.
        3:       return write_reg(64'h14, 64'h111211, 1'b0);
        4:       return read_reg(64'h84, 64'h0, 1'b0);
        5:       return write_reg(64'h08, 64'h5, 1'b0);
        6:       return read_reg(64'h1c, 64'h7ff, 1'b0);
        // Send W, K and D first. Other pending requests must survive a partial push.
        7:       return write_reg(64'h18, 64'h13, 1'b0);
        8:       return read_reg(64'h1c, 64'h7ff, 1'b0);
        9:       return write_reg(64'h54, 64'hbff00000, 1'b0);
        10:      return write_reg(64'h18, 64'h7ec, 1'b0);
        11:      return read_reg(64'h1c, 64'h43f, 1'b0);
        12:      return write_reg(64'h18, 64'h43f, 1'b0);
        13:      return read_reg(64'h1c, 64'h4, 1'b0);
        14:      return write_reg(64'h18, 64'h4, 1'b0);
        15:      return read_reg(64'h1c, 64'h4, 1'b0);
        16:      return write_reg(64'h18, 64'h4, 1'b0);
        17:      return read_reg(64'h1c, 64'h0, 1'b0);
        // Bit 63 waits for IRQ. Read sigmoid(-0.5) first, then sigmoid(+0.5).
        18:      return read_reg(64'h800000000000000c, 64'h5, 1'b0);
        19:      return read_reg(64'h24, 64'h201, 1'b0);
        20:      return read_reg(64'h28, 64'h565978df, 1'b0);
        21:      return read_reg(64'h2c, 64'h3fd829a0, 1'b0);
        22:      return write_reg(64'h24, 64'h2, 1'b1);
        23:      return read_reg(64'h24, 64'h201, 1'b0);
        24:      return write_reg(64'h24, 64'h0, 1'b0);
        25:      return read_reg(64'h24, 64'h200, 1'b0);
        26:      return read_reg(64'h28, 64'hd4d34391, 1'b0);
        27:      return read_reg(64'h2c, 64'h3fe3eb2f, 1'b0);
        28:      return write_reg(64'h08, 64'h8, 1'b0);
        29:      return read_reg(64'h0c, 64'h0, 1'b0);
        // Start a fresh one-position frame. Check that the old result count is cleared.
        30:      return write_reg(64'h14, 64'h111111, 1'b0);
        31:      return write_reg(64'h54, 64'h0, 1'b0);
        // U = 0.5, H = 1.25, B = -0.625. The recurrent term cancels the bias.
        32:      return write_reg(64'h44, 64'h3fe00000, 1'b0);
        33:      return write_reg(64'h84, 64'h3ff40000, 1'b0);
        34:      return write_reg(64'h5c, 64'hbfe40000, 1'b0);
        35:      return read_reg(64'h84, 64'h3ff40000, 1'b0);
        36:      return write_reg(64'h08, 64'h5, 1'b0);
        37:      return read_reg(64'h24, 64'h0, 1'b0);
        38:      return read_reg(64'h1c, 64'h7ff, 1'b0);
        39:      return write_reg(64'h18, 64'h3ff, 1'b0);
        40:      return read_reg(64'h1c, 64'h400, 1'b0);
        41:      return read_reg(64'h0c, 64'h2, 1'b0);
        42:      return write_reg(64'h18, 64'h400, 1'b0);
        43:      return read_reg(64'h800000000000000c, 64'h5, 1'b0);
        44:      return read_reg(64'h24, 64'h100, 1'b0);
        45:      return read_reg(64'h28, 64'h0, 1'b0);
        46:      return read_reg(64'h2c, 64'h3fe00000, 1'b0);
        47:      return write_reg(64'h08, 64'h8, 1'b0);
        48:      return read_reg(64'h0c, 64'h0, 1'b0);
        default: $fatal(1, "Invalid ANN step %0d", index);
      endcase
    end else begin
      case (index - words)
        // Reject an empty shape and check that START did not change status.
        0:       return write_reg(64'h14, 64'h0, 1'b0);
        1:       return write_reg(64'h16, 64'h0, 1'b0);
        2:       return write_reg(64'h08, 64'h5, 1'b0);
        3:       return read_reg(64'h0c, 64'h0, 1'b0);
        // X=W=R=S=M=1, L=2. Check both ends of the sample window.
        4:       return write_reg(64'h14, 64'h1211, 1'b0);
        5:       return write_reg(64'h16, 64'h11, 1'b0);
        6:       return read_reg(64'h84, 64'h0, 1'b0);
        7:       return write_reg(64'h08, 64'h5, 1'b0);
        8:       return read_reg(64'h1c, 64'h7ff, 1'b0);
        // Send W, K and D first. Other pending requests must survive a partial push.
        9:       return write_reg(64'h18, 64'h13, 1'b0);
        10:      return read_reg(64'h1c, 64'h7ff, 1'b0);
        11:      return write_reg(64'h56, 64'hbff0, 1'b0);
        12:      return write_reg(64'h18, 64'h7ec, 1'b0);
        13:      return read_reg(64'h1c, 64'h43f, 1'b0);
        14:      return write_reg(64'h18, 64'h43f, 1'b0);
        15:      return read_reg(64'h1c, 64'h4, 1'b0);
        16:      return write_reg(64'h18, 64'h4, 1'b0);
        17:      return read_reg(64'h1c, 64'h4, 1'b0);
        18:      return write_reg(64'h18, 64'h4, 1'b0);
        19:      return read_reg(64'h1c, 64'h0, 1'b0);
        // Bit 63 waits for IRQ. Read sigmoid(-0.5) first, then sigmoid(+0.5).
        20:      return read_reg(64'h800000000000000c, 64'h5, 1'b0);
        21:      return read_reg(64'h24, 64'h201, 1'b0);
        22:      return read_reg(64'h28, 64'h78df, 1'b0);
        23:      return read_reg(64'h2a, 64'h5659, 1'b0);
        24:      return read_reg(64'h2c, 64'h29a0, 1'b0);
        25:      return read_reg(64'h2e, 64'h3fd8, 1'b0);
        26:      return write_reg(64'h24, 64'h2, 1'b0);
        27:      return read_reg(64'h24, 64'h201, 1'b0);
        28:      return write_reg(64'h24, 64'h0, 1'b0);
        29:      return read_reg(64'h24, 64'h200, 1'b0);
        30:      return read_reg(64'h28, 64'h4391, 1'b0);
        31:      return read_reg(64'h2a, 64'hd4d3, 1'b0);
        32:      return read_reg(64'h2c, 64'heb2f, 1'b0);
        33:      return read_reg(64'h2e, 64'h3fe3, 1'b0);
        34:      return write_reg(64'h08, 64'h8, 1'b0);
        35:      return read_reg(64'h0c, 64'h0, 1'b0);
        // Start a fresh one-position frame. Check that the old result count is cleared.
        36:      return write_reg(64'h14, 64'h1111, 1'b0);
        37:      return write_reg(64'h56, 64'h0, 1'b0);
        // U = 0.5, H = 1.25, B = -0.625. The recurrent term cancels the bias.
        38:      return write_reg(64'h46, 64'h3fe0, 1'b0);
        39:      return write_reg(64'h86, 64'h3ff4, 1'b0);
        40:      return write_reg(64'h5e, 64'hbfe4, 1'b0);
        41:      return read_reg(64'h86, 64'h3ff4, 1'b0);
        42:      return write_reg(64'h08, 64'h5, 1'b0);
        43:      return read_reg(64'h24, 64'h0, 1'b0);
        44:      return read_reg(64'h1c, 64'h7ff, 1'b0);
        45:      return write_reg(64'h18, 64'h3ff, 1'b0);
        46:      return read_reg(64'h1c, 64'h400, 1'b0);
        47:      return read_reg(64'h0c, 64'h2, 1'b0);
        48:      return write_reg(64'h18, 64'h400, 1'b0);
        49:      return read_reg(64'h800000000000000c, 64'h5, 1'b0);
        50:      return read_reg(64'h24, 64'h100, 1'b0);
        51:      return read_reg(64'h28, 64'h0, 1'b0);
        52:      return read_reg(64'h2a, 64'h0, 1'b0);
        53:      return read_reg(64'h2c, 64'h0, 1'b0);
        54:      return read_reg(64'h2e, 64'h3fe0, 1'b0);
        55:      return write_reg(64'h08, 64'h8, 1'b0);
        56:      return read_reg(64'h0c, 64'h0, 1'b0);
        default: $fatal(1, "Invalid ANN step %0d", index);
      endcase
    end
  endfunction
endpackage

// Drive a request, sample its response and wait for the interface to return to idle.
interface ann_model_if (
  // Clock used to drive and sample the test interface.
  input logic clk
);
  import ann_model_vectors_pkg::*;
  // Initial reset level and drive values for the request interface.
  logic                rst_n = 0;
  logic                start = 0;
  logic                op = 0;
  logic         [63:0] a = 0;
  logic         [63:0] b = 0;
  // Completion and status signals returned by the design.
  wire                 ready;
  wire                 flag;
  wire          [63:0] result;
  wire sample_t        sampled = {result, flag};

  // Hold reset across clock edges and check the idle response.
  task automatic reset_dut;
    repeat (3) @(negedge clk);
    if (ready !== 0) $fatal(1, "%m READY during reset");
    rst_n = 1;
    @(negedge clk);
  endtask

  // Drive the request and its operands before waiting for completion.
  task automatic present(  /* Input vector. */ input vector_t v);
    if (ready !== 0) $fatal(1, "%m Unexpected READY before START");
    op    = v.op;
    a     = v.a;
    b     = v.b;
    start = 1;
    @(negedge clk);
    start = 0;
    for (int cycle = 0; cycle < 1024 && ready === 0; cycle++) @(negedge clk);
    if ($isunknown(ready)) $fatal(1, "%m Unknown READY");
    if (ready !== 1) $fatal(1, "%m timeout for op=%b a=%h b=%h", op, a, b);
  endtask

  // Capture the current bus signals as a transaction.
  function automatic sample_t snapshot();
    return sampled;
  endfunction

  // Complete the handshake before presenting another transaction.
  task automatic retire;
    repeat (4) begin
      @(negedge clk);
      if (ready !== 0) $fatal(1, "%m Unexpected or extended READY");
    end
  endtask
endinterface

// Wait for the interrupt before starting a marked transfer. The driver bounds the wait.
module ann_model_launch (
  // Clocked request and completion interface for the test driver.
  input  logic clk,
  input  logic rst_n,
  input  logic start,
  input  logic wait_irq,
  input  logic irq,
  output wire  launch
);
  // Track the outstanding request and its response.
  logic pending;
  assign launch = (start && !wait_irq) || ((pending || start) && irq);

  // Delay the command until the requested interrupt condition is met.
  always @(posedge clk) begin : p_wait_for_irq
    if (!rst_n || launch) pending <= 0;
    else if (start && wait_irq) pending <= 1;
  end
endmodule
