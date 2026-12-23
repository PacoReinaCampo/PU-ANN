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

// Update the state gate vector for the convolutional LSTM controller.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module accelerator_state_gate_vector #(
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
  input  wire  I_IN_ENABLE,
  input  wire  F_IN_ENABLE,
  input  wire  A_IN_ENABLE,
  output logic I_OUT_ENABLE,
  output logic F_OUT_ENABLE,
  output logic A_OUT_ENABLE,
  input  wire  S_IN_ENABLE,
  output logic S_OUT_ENABLE,

  // Dimension limits and data words for the active streams.
  input  wire  [CONTROL_SIZE-1:0] SIZE_L_IN,
  input  wire  [   DATA_SIZE-1:0] S_IN,
  input  wire  [   DATA_SIZE-1:0] I_IN,
  input  wire  [   DATA_SIZE-1:0] F_IN,
  input  wire  [   DATA_SIZE-1:0] A_IN,
  output logic [   DATA_SIZE-1:0] S_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // s[t] = f[t]*s[t-1] + i[t]*a[t]. S_OUT_ENABLE qualifies results.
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
    STATE_STATE
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                         state;
  // Latched dimensions and counters for traversing the active samples.
  logic            [$clog2(MAX_DIM+1)-1:0] len_l;
  logic            [$clog2(MAX_DIM+1)-1:0] idx_l;
  logic            [$clog2(MAX_DIM+1)-1:0] count_i;
  logic            [$clog2(MAX_DIM+1)-1:0] count_f;
  logic            [$clog2(MAX_DIM+1)-1:0] count_a;
  logic            [$clog2(MAX_DIM+1)-1:0] count_s;

  // Buffer gate values and cell state for the next update.
  ann_word_t i_buf[0:MAX_DIM-1];
  ann_word_t f_buf[0:MAX_DIM-1];
  ann_word_t a_buf[0:MAX_DIM-1];
  ann_word_t s_buf[0:MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      state        <= STATE_STARTER;
      READY        <= 1'b0;
      I_OUT_ENABLE <= 1'b0;
      F_OUT_ENABLE <= 1'b0;
      A_OUT_ENABLE <= 1'b0;
      S_OUT_ENABLE <= 1'b0;
      S_OUT        <= ZERO_DATA;
      idx_l        <= 0;
      len_l        <= 0;
      count_i      <= 0;
      count_f      <= 0;
      count_a      <= 0;
      count_s      <= 0;
    end else begin
      READY        <= 1'b0;
      I_OUT_ENABLE <= 1'b0;
      F_OUT_ENABLE <= 1'b0;
      A_OUT_ENABLE <= 1'b0;
      S_OUT_ENABLE <= 1'b0;
      case (state)

        STATE_STARTER: begin
          if (START == 1'b1) begin
            len_l <= SIZE_L_IN;
            idx_l <= 0;
            if (SIZE_L_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_i      <= 0;
              I_OUT_ENABLE <= 1'b1;
              count_f      <= 0;
              F_OUT_ENABLE <= 1'b1;
              count_a      <= 0;
              A_OUT_ENABLE <= 1'b1;
              count_s      <= 0;
              state        <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (count_i < len_l && I_IN_ENABLE == 1'b1) begin
            i_buf[count_i] <= I_IN;
            count_i        <= count_i + 1;
            if (count_i + 1 < len_l) begin
              I_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_f < len_l && F_IN_ENABLE == 1'b1) begin
            f_buf[count_f] <= F_IN;
            count_f        <= count_f + 1;
            if (count_f + 1 < len_l) begin
              F_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_a < len_l && A_IN_ENABLE == 1'b1) begin
            a_buf[count_a] <= A_IN;
            count_a        <= count_a + 1;
            if (count_a + 1 < len_l) begin
              A_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_s < len_l && S_IN_ENABLE == 1'b1) begin
            s_buf[count_s] <= S_IN;
            count_s        <= count_s + 1;
          end
          if (count_i == len_l && count_f == len_l && count_a == len_l && count_s == len_l) begin
            state <= STATE_STATE;
          end
        end

        STATE_STATE: begin
          S_OUT        <= fp_add(fp_mul(f_buf[idx_l], s_buf[idx_l]), fp_mul(i_buf[idx_l], a_buf[idx_l]));
          S_OUT_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_STARTER;
            READY <= 1'b1;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        default: state <= STATE_STARTER;
      endcase
    end
  end

endmodule : accelerator_state_gate_vector
