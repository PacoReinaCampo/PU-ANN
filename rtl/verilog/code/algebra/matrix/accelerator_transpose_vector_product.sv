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

// Sequence the input and result transfers for transpose vector product.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module accelerator_transpose_vector_product #(
  // Sample and dimension widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // Rising-edge clock and active-low reset.
  input wire CLK,
  input wire RST,

  // START and READY frame the operation. Enable signals coordinate individual transfers.
  input  wire  START,
  output logic READY,
  input  wire  DATA_A_IN_ENABLE,
  input  wire  DATA_B_IN_ENABLE,
  output logic DATA_ENABLE,
  output logic DATA_OUT_I_ENABLE,
  output logic DATA_OUT_J_ENABLE,

  // Dimension limits and data words for the active streams.
  input  wire  [CONTROL_SIZE-1:0] SIZE_A_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_B_IN,
  input  wire  [   DATA_SIZE-1:0] DATA_A_IN,
  input  wire  [   DATA_SIZE-1:0] DATA_B_IN,
  output logic [   DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Outer product of two independently stalled vectors. DATA_ENABLE requests the next pair.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Largest dimension representable by the control inputs.
  localparam integer MAX_DIM = 2 ** CONTROL_SIZE - 1;
  // State encoding for the operation sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_OUTPUT
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                         state;
  // Latched dimensions and counters for traversing the active samples.
  logic            [$clog2(MAX_DIM+1)-1:0] len_a;
  logic            [$clog2(MAX_DIM+1)-1:0] len_b;
  logic            [$clog2(MAX_DIM+1)-1:0] idx_i;
  logic            [$clog2(MAX_DIM+1)-1:0] idx_j;

  // Track independent arrival of each operand.
  logic      got_a;
  logic      got_b;
  // Input samples indexed by operand position.
  ann_word_t data_a_buf[0:MAX_DIM-1];
  ann_word_t data_b_buf[0:MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      state             <= STATE_STARTER;
      READY             <= 1'b0;
      DATA_ENABLE       <= 1'b0;
      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;
      DATA_OUT          <= ZERO_DATA;
      idx_i             <= 0;
      idx_j             <= 0;
      got_a             <= 1'b0;
      got_b             <= 1'b0;
      len_a             <= 0;
      len_b             <= 0;
    end else begin
      READY             <= 1'b0;
      DATA_ENABLE       <= 1'b0;
      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;
      case (state)

        STATE_STARTER: begin
          if (START == 1'b1) begin
            len_a <= SIZE_A_IN;
            len_b <= SIZE_B_IN;
            idx_i <= 0;
            idx_j <= 0;
            if (SIZE_A_IN == 0 || SIZE_B_IN == 0) begin
              READY <= 1'b1;
            end else begin
              DATA_ENABLE <= 1'b1;
              state       <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (!got_a && idx_i < len_a && DATA_A_IN_ENABLE) begin
            data_a_buf[idx_i] <= DATA_A_IN;
            got_a             <= 1'b1;
          end
          if (!got_b && idx_i < len_b && DATA_B_IN_ENABLE) begin
            data_b_buf[idx_i] <= DATA_B_IN;
            got_b             <= 1'b1;
          end
          if ((got_a || idx_i >= len_a) && (got_b || idx_i >= len_b)) begin
            got_a <= 1'b0;
            got_b <= 1'b0;
            if (idx_i + 1 >= len_a && idx_i + 1 >= len_b) begin
              idx_i <= 0;
              state <= STATE_OUTPUT;
            end else begin
              idx_i       <= idx_i + 1;
              DATA_ENABLE <= 1'b1;
            end
          end
        end

        STATE_OUTPUT: begin
          DATA_OUT <= fp_mul(data_a_buf[idx_i], data_b_buf[idx_j]);
          if (idx_j == 0) begin
            DATA_OUT_I_ENABLE <= 1'b1;
          end
          DATA_OUT_J_ENABLE <= 1'b1;
          if (idx_j + 1 == len_b) begin
            idx_j <= 0;
            if (idx_i + 1 == len_a) begin
              idx_i <= 0;
              state <= STATE_STARTER;
              READY <= 1'b1;
            end else begin
              idx_i <= idx_i + 1;
            end
          end else begin
            idx_j <= idx_j + 1;
          end
        end

        default: state <= STATE_STARTER;
      endcase
    end
  end

endmodule : accelerator_transpose_vector_product
