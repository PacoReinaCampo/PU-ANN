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
//              Peripheral-NTM for MPSoC                                      //
//              Neural Turing Machine for MPSoC                               //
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

// Sequence the input and result transfers for vector module.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
module accelerator_vector_module #(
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
  input  wire  DATA_IN_ENABLE,
  output logic DATA_ENABLE,
  output logic DATA_OUT_ENABLE,

  // Dimension limits and data words for the active streams.
  input  wire  [CONTROL_SIZE-1:0] LENGTH_IN,
  input  wire  [   DATA_SIZE-1:0] DATA_IN,
  output logic [   DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Euclidean norm. DATA_ENABLE requests a sample and DATA_OUT_ENABLE marks the result.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Largest dimension representable by the control inputs.
  localparam integer MAX_DIM = 2 ** CONTROL_SIZE - 1;
  // State encoding for the operation sequence.
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAR,
    STATE_SUM,
    STATE_OUTPUT
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                         state;
  // Latched dimensions and counters for traversing the active samples.
  logic            [$clog2(MAX_DIM+1)-1:0] len_i;
  logic            [$clog2(MAX_DIM+1)-1:0] idx_i;
  logic            [$clog2(MAX_DIM+1)-1:0] count_data;

  // Accumulate squared samples while retaining input data.
  ann_word_t squares;
  ann_word_t data_buf[0:MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      state           <= STATE_STARTER;
      READY           <= 1'b0;
      DATA_ENABLE     <= 1'b0;
      DATA_OUT_ENABLE <= 1'b0;
      DATA_OUT        <= ZERO_DATA;
      idx_i           <= 0;
      len_i           <= 0;
      count_data      <= 0;
    end else begin
      READY           <= 1'b0;
      DATA_ENABLE     <= 1'b0;
      DATA_OUT_ENABLE <= 1'b0;
      case (state)

        STATE_STARTER: begin
          if (START == 1'b1) begin
            len_i <= LENGTH_IN;
            idx_i <= 0;
            if (LENGTH_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_data  <= 0;
              DATA_ENABLE <= 1'b1;
              state       <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (count_data < len_i && DATA_IN_ENABLE == 1'b1) begin
            data_buf[count_data] <= DATA_IN;
            count_data           <= count_data + 1;
            if (count_data + 1 < len_i) begin
              DATA_ENABLE <= 1'b1;
            end
          end
          if (count_data == len_i) begin
            state <= STATE_CLEAR;
          end
        end

        STATE_CLEAR: begin
          squares <= ZERO_DATA;
          state   <= STATE_SUM;
        end

        STATE_SUM: begin
          squares <= fp_add(squares, fp_mul(data_buf[idx_i], data_buf[idx_i]));
          if (idx_i + 1 == len_i) begin
            idx_i <= 0;
            state <= STATE_OUTPUT;
          end else begin
            idx_i <= idx_i + 1;
          end
        end

        STATE_OUTPUT: begin
          DATA_OUT        <= fp_sqrt(squares);
          DATA_OUT_ENABLE <= 1'b1;
          state           <= STATE_STARTER;
          READY           <= 1'b1;
        end

        default: state <= STATE_STARTER;
      endcase
    end
  end

endmodule : accelerator_vector_module
