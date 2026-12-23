////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _               //
//                                           / _(_)    | |   | |              //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              //
//                  | |                                                       //
//                  |_|                                                       //
//                                                                            //
//                                                                            //
//              Peripheral-ANN for MPSoC                                      //
//              Artificial Neural Network for MPSoC                           //
//                                                                            //
////////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2020-2021 by the author(s)
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.
//
////////////////////////////////////////////////////////////////////////////////
// Author(s):
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>

// Expose start and completion control for one neuron when the accelerator is enabled.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module model_pu #(
  // Sample width, dimension width and optional neural datapath.
  parameter DATA_SIZE              = 64,
  parameter CONTROL_SIZE           = 4,
  parameter ENABLE_ACCELERATOR_TOP = 1'b0
) (
  // Rising-edge clock and active-low reset.
  input CLK,
  input RST,

  // START requests an operation and READY indicates completion.
  input       START,
  output wire READY
);

  // Control-only entry point. Run one zero-input neuron when enabled.
  generate
    // Instantiate the controller with fixed stimulus for the standalone processing unit.
    if (ENABLE_ACCELERATOR_TOP) begin : gen_enabled
      // Run the controller with unit dimensions and zero-valued samples.
      model_controller #(
        .DATA_SIZE   (DATA_SIZE),
        .CONTROL_SIZE(CONTROL_SIZE)
      ) u_core (
        .CLK             (CLK),
        .RST             (RST),
        .START           (START),
        .READY           (READY),
        .W_IN_L_ENABLE   (1'b1),
        .W_IN_X_ENABLE   (1'b1),
        .W_OUT_L_ENABLE  (),
        .W_OUT_X_ENABLE  (),
        .K_IN_I_ENABLE   (1'b1),
        .K_IN_L_ENABLE   (1'b1),
        .K_IN_K_ENABLE   (1'b1),
        .K_OUT_I_ENABLE  (),
        .K_OUT_L_ENABLE  (),
        .K_OUT_K_ENABLE  (),
        .D_IN_I_ENABLE   (1'b1),
        .D_IN_L_ENABLE   (1'b1),
        .D_IN_M_ENABLE   (1'b1),
        .D_OUT_I_ENABLE  (),
        .D_OUT_L_ENABLE  (),
        .D_OUT_M_ENABLE  (),
        .U_IN_L_ENABLE   (1'b1),
        .U_IN_P_ENABLE   (1'b1),
        .U_OUT_L_ENABLE  (),
        .U_OUT_P_ENABLE  (),
        .V_IN_L_ENABLE   (1'b1),
        .V_IN_S_ENABLE   (1'b1),
        .V_OUT_L_ENABLE  (),
        .V_OUT_S_ENABLE  (),
        .B_IN_ENABLE     (1'b1),
        .B_OUT_ENABLE    (),
        .X_IN_ENABLE     (1'b1),
        .X_OUT_ENABLE    (),
        .R_IN_I_ENABLE   (1'b1),
        .R_IN_K_ENABLE   (1'b1),
        .R_OUT_I_ENABLE  (),
        .R_OUT_K_ENABLE  (),
        .RHO_IN_I_ENABLE (1'b1),
        .RHO_IN_M_ENABLE (1'b1),
        .RHO_OUT_I_ENABLE(),
        .RHO_OUT_M_ENABLE(),
        .XI_IN_ENABLE    (1'b1),
        .XI_OUT_ENABLE   (),
        .H_IN_ENABLE     (1'b1),
        .H_OUT_ENABLE    (),
        .SIZE_X_IN       (CONTROL_SIZE'(1)),
        .SIZE_W_IN       (CONTROL_SIZE'(1)),
        .SIZE_L_IN       (CONTROL_SIZE'(1)),
        .SIZE_R_IN       (CONTROL_SIZE'(1)),
        .SIZE_S_IN       (CONTROL_SIZE'(1)),
        .SIZE_M_IN       (CONTROL_SIZE'(1)),
        .W_IN            ({DATA_SIZE{1'b0}}),
        .D_IN            ({DATA_SIZE{1'b0}}),
        .K_IN            ({DATA_SIZE{1'b0}}),
        .U_IN            ({DATA_SIZE{1'b0}}),
        .V_IN            ({DATA_SIZE{1'b0}}),
        .B_IN            ({DATA_SIZE{1'b0}}),
        .X_IN            ({DATA_SIZE{1'b0}}),
        .R_IN            ({DATA_SIZE{1'b0}}),
        .RHO_IN          ({DATA_SIZE{1'b0}}),
        .XI_IN           ({DATA_SIZE{1'b0}}),
        .H_IN            ({DATA_SIZE{1'b0}}),
        .W_OUT           (),
        .D_OUT           (),
        .K_OUT           (),
        .U_OUT           (),
        .V_OUT           (),
        .B_OUT           (),
        .H_OUT           ()
      );
    end else begin : gen_disabled  // Tie off the controller outputs when the neural datapath is absent.
      assign READY = 1'b0;
    end
  endgenerate

endmodule : model_pu

// PU register interface. Byte addresses, little-endian lanes, 32-bit words.
// 00/04  Scalar operands A/B. 10 returns the low 16 bits of A +/- B.
// 08     Command strobes: bit 0 start, 1 subtract, 2 select ANN, 3 acknowledge, 4 abort.
// 0C     Status: bit 0 done (IRQ), 1 busy, 2 Y valid. Acknowledge is accepted when idle.
// 14     X,W,L,R,S,M dimensions in consecutive nibbles, least significant first.
// 18     Push one sample per selected input. 1C holds pending requests until pushed.
// 24     Output index (bits 3:0) and number of captured words (bits 11:8).
// 28/2C  Selected Y, low word first. Defaults to the last word received.
// H_OUT_ENABLE qualifies output only. Count the L hidden inputs separately.
// 30..84 W,K,U,V,D,B,X,R,RHO,XI,H samples, two words each. Push and request bits use this order.
// The bus adapter checks alignment. Invalid addresses and writes to read-only words fail.
// Route register accesses to arithmetic and neural operations and retain their completion status.
module model_pu_registers #(
  // Include the neural datapath when enabled.
  parameter ENABLE_ACCELERATOR_TOP = 1'b1
) (
  // Register access with byte strobes, error indication and completion interrupt.
  input  wire        clk,
  input  wire        rst_n,
  input  wire        access_en,
  input  wire        wr,
  input  wire [31:0] addr,
  input  wire [31:0] wdata,
  input  wire [ 3:0] strb,
  output reg  [31:0] rdata,
  output reg         error,
  output wire        irq
);

  // Operand, dimension and result storage for memory-mapped commands.
  reg [31:0] lhs;
  reg [31:0] rhs;
  reg [31:0] sizes;
  reg [63:0] samples[0:10];
  reg [63:0] results[0:14];
  reg [3:0] y_index;
  reg [3:0] y_count;
  // Result sample and dimension validity check.
  wire [63:0] y_sample = y_index < y_count ? results[y_index] : 0;
  wire sizes_valid = |sizes[3:0] && |sizes[7:4] && |sizes[11:8] && |sizes[15:12] && |sizes[19:16] && |sizes[23:20];
  // Command strobes and execution status for register accesses.
  reg [15:0] value;
  reg [10:0] pending;
  reg [10:0] push;
  reg start_ann;
  reg start_alu;
  reg subtract;
  reg busy;
  reg done;
  reg valid;
  reg abort_op;
  reg running_ann;
  // Arithmetic result and controller transfer signals.
  wire [63:0] sum;
  wire [63:0] y_out;
  wire [10:0] req;
  // Count hidden input samples still expected for the current command.
  reg [3:0] h_left;
  // Datapath status and register access qualifiers.
  wire ready_ann;
  wire ready_alu;
  wire y_valid;
  wire core_rst_n = rst_n && !abort_op;
  wire [31:0] mask = {{8{strb[3]}}, {8{strb[2]}}, {8{strb[1]}}, {8{strb[0]}}};
  wire [31:0] data = wdata & mask;
  wire [3:0] slot = addr[6:3] - 4'd6;
  wire sample_sel = addr >= 32'h30 && addr < 32'h88;
  // Indices for traversing the sample and result arrays.
  integer i;

  assign irq     = done;
  assign req[10] = h_left != 0 && !push[10];

  // Decode register offsets and flag unsupported accesses.
  always @* begin : p_decode
    error = |addr[1:0];
    rdata = 0;
    case (addr)
      32'h00: rdata = lhs;
      32'h04: rdata = rhs;
      32'h08: error = !wr || (data[0] && (busy || (data[2] && (!ENABLE_ACCELERATOR_TOP || !sizes_valid))));
      32'h0c: begin
        rdata = {29'b0, valid, busy, done};
        error = wr;
      end
      32'h10: begin
        rdata = {16'b0, value};
        error = wr;
      end
      32'h14: begin
        rdata = sizes;
        error = wr && busy;
      end
      32'h18: error = !wr || !running_ann || !busy;
      32'h1c: begin
        rdata = {21'b0, pending};
        error = wr;
      end
      32'h24: begin
        rdata = {20'b0, y_count, 4'b0, y_index};
        error = wr && (busy || (strb[0] && data[3:0] >= y_count));
      end
      32'h28: begin
        rdata = y_sample[31:0];
        error = wr;
      end
      32'h2c: begin
        rdata = y_sample[63:32];
        error = wr;
      end
      default: begin
        if (sample_sel) rdata = addr[2] ? samples[slot][63:32] : samples[slot][31:0];
        else error = 1;
      end
    endcase
  end

  // Latch accepted writes and track completion from the selected datapath.
  always @(posedge clk or negedge rst_n) begin : p_registers
    if (!rst_n) begin
      h_left  <= 0;
      lhs     <= 0;
      rhs     <= 0;
      sizes   <= 32'h00222222;
      value   <= 0;
      y_count <= 0;
      y_index <= 0;
      for (i = 0; i < 11; i = i + 1) samples[i] <= 0;
      pending     <= 0;
      push        <= 0;
      start_alu   <= 0;
      start_ann   <= 0;
      running_ann <= 0;
      abort_op    <= 0;
      subtract    <= 0;
      busy        <= 0;
      done        <= 0;
      valid       <= 0;
    end else begin
      start_alu <= 0;
      start_ann <= 0;
      abort_op  <= 0;
      push      <= 0;

      if (busy && running_ann) begin
        pending <= pending | req;
        if (push[10] && h_left != 0) h_left <= h_left - 1'b1;
        if (y_valid) begin
          results[y_count] <= y_out;
          y_index          <= y_count;
          y_count          <= y_count + 1'b1;
          valid            <= 1;
        end
      end

      if (busy && (running_ann ? ready_ann : ready_alu)) begin
        if (!running_ann) value <= sum[15:0];
        busy    <= 0;
        done    <= 1;
        pending <= 0;
      end

      if (access_en && wr && !error) begin
        case (addr)
          32'h00: lhs <= (lhs & ~mask) | data;
          32'h04: rhs <= (rhs & ~mask) | data;
          32'h08: begin
            // Completion takes priority over a simultaneous acknowledgement.
            if ((data[3] && !busy) || data[4] || data[0]) begin
              done  <= 0;
              valid <= 0;
            end
            if (data[4] || data[0]) begin
              y_count <= 0;
              y_index <= 0;
            end
            if (data[4]) begin
              abort_op <= 1;
              busy     <= 0;
              pending  <= 0;
            end else if (data[0]) begin
              h_left      <= sizes[11:8];
              running_ann <= data[2];
              start_ann   <= data[2];
              start_alu   <= !data[2];
              subtract    <= data[1];
              busy        <= 1;
              pending     <= 0;
            end
          end
          32'h24: if (strb[0]) y_index <= data[3:0];
          32'h14: sizes <= (sizes & ~mask) | data;
          32'h18: begin
            push    <= data[10:0] & (pending | req);
            pending <= (pending | req) & ~data[10:0];
          end
          default:
          if (sample_sel) begin
            if (addr[2]) samples[slot][63:32] <= (samples[slot][63:32] & ~mask) | data;
            else samples[slot][31:0] <= (samples[slot][31:0] & ~mask) | data;
          end
        endcase
      end
    end
  end

  // Execute scalar commands independently of the optional neural datapath.
  model_scalar_integer_adder u_arithmetic (
    .CLK         (clk),
    .RST         (core_rst_n),
    .START       (start_alu),
    .READY       (ready_alu),
    .OPERATION   (subtract),
    .DATA_A_IN   ({32'b0, lhs}),
    .DATA_B_IN   ({32'b0, rhs}),
    .DATA_OUT    (sum),
    .OVERFLOW_OUT()
  );

  generate
    // Connect the neural datapath to the sample and result registers.
    if (ENABLE_ACCELERATOR_TOP) begin : gen_ann
      // Run the controller with unit dimensions and zero-valued samples.
      model_controller u_core (
        .CLK             (clk),
        .RST             (core_rst_n),
        .START           (start_ann),
        .READY           (ready_ann),
        .W_IN_L_ENABLE   (push[0]),
        .W_IN_X_ENABLE   (push[0]),
        .W_OUT_L_ENABLE  (),
        .W_OUT_X_ENABLE  (req[0]),
        .K_IN_I_ENABLE   (push[1]),
        .K_IN_L_ENABLE   (push[1]),
        .K_IN_K_ENABLE   (push[1]),
        .K_OUT_I_ENABLE  (),
        .K_OUT_L_ENABLE  (),
        .K_OUT_K_ENABLE  (req[1]),
        .D_IN_I_ENABLE   (push[4]),
        .D_IN_L_ENABLE   (push[4]),
        .D_IN_M_ENABLE   (push[4]),
        .D_OUT_I_ENABLE  (),
        .D_OUT_L_ENABLE  (),
        .D_OUT_M_ENABLE  (req[4]),
        .U_IN_L_ENABLE   (push[2]),
        .U_IN_P_ENABLE   (push[2]),
        .U_OUT_L_ENABLE  (),
        .U_OUT_P_ENABLE  (req[2]),
        .V_IN_L_ENABLE   (push[3]),
        .V_IN_S_ENABLE   (push[3]),
        .V_OUT_L_ENABLE  (),
        .V_OUT_S_ENABLE  (req[3]),
        .B_IN_ENABLE     (push[5]),
        .B_OUT_ENABLE    (req[5]),
        .X_IN_ENABLE     (push[6]),
        .X_OUT_ENABLE    (req[6]),
        .R_IN_I_ENABLE   (push[7]),
        .R_IN_K_ENABLE   (push[7]),
        .R_OUT_I_ENABLE  (),
        .R_OUT_K_ENABLE  (req[7]),
        .RHO_IN_I_ENABLE (push[8]),
        .RHO_IN_M_ENABLE (push[8]),
        .RHO_OUT_I_ENABLE(),
        .RHO_OUT_M_ENABLE(req[8]),
        .XI_IN_ENABLE    (push[9]),
        .XI_OUT_ENABLE   (req[9]),
        .H_IN_ENABLE     (push[10]),
        .H_OUT_ENABLE    (y_valid),
        .SIZE_X_IN       (sizes[3:0]),
        .SIZE_W_IN       (sizes[7:4]),
        .SIZE_L_IN       (sizes[11:8]),
        .SIZE_R_IN       (sizes[15:12]),
        .SIZE_S_IN       (sizes[19:16]),
        .SIZE_M_IN       (sizes[23:20]),
        .W_IN            (samples[0]),
        .D_IN            (samples[4]),
        .K_IN            (samples[1]),
        .U_IN            (samples[2]),
        .V_IN            (samples[3]),
        .B_IN            (samples[5]),
        .X_IN            (samples[6]),
        .R_IN            (samples[7]),
        .RHO_IN          (samples[8]),
        .XI_IN           (samples[9]),
        .H_IN            (samples[10]),
        .W_OUT           (),
        .D_OUT           (),
        .K_OUT           (),
        .U_OUT           (),
        .V_OUT           (),
        .B_OUT           (),
        .H_OUT           (y_out)
      );
    end else begin : gen_disabled  // Tie off the controller outputs when the neural datapath is absent.
      assign ready_ann = 0;
      assign y_valid   = 0;
      assign req[9:0]  = 0;
      assign y_out     = 0;
    end
  endgenerate
endmodule : model_pu_registers
