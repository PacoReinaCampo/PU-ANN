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

// Accumulate PNN parameter gradients from the sequence of hidden states.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module model_trainer #(
  // Sample and dimension widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // Rising-edge clock and active-low reset.
  input CLK,
  input RST,

  // START requests an operation and READY indicates completion.
  input      START,
  output reg READY,

  // Qualify incoming samples on the X path.
  input X_IN_T_ENABLE,
  input X_IN_X_ENABLE,

  // Coordinate sample transfers on the X path.
  output reg X_OUT_T_ENABLE,
  output reg X_OUT_X_ENABLE,

  // Qualify incoming samples on the H path.
  input H_IN_T_ENABLE,
  input H_IN_L_ENABLE,

  // Coordinate sample transfers on the H path.
  output reg H_OUT_T_ENABLE,
  output reg H_OUT_L_ENABLE,

  // Coordinate sample transfers on the W path.
  output reg W_OUT_L_ENABLE,
  output reg W_OUT_X_ENABLE,

  // Coordinate sample transfers on the B path.
  output reg B_OUT_L_ENABLE,

  // Extent of each active dimension.
  input [CONTROL_SIZE-1:0] SIZE_T_IN,
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  // Input sample words for the X, H streams.
  input [DATA_SIZE-1:0] X_IN,
  input [DATA_SIZE-1:0] H_IN,

  // Output sample words for the W, B streams.
  output reg [DATA_SIZE-1:0] W_OUT,
  output reg [DATA_SIZE-1:0] B_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_ann_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // dW = sum over t of dh[t,l]*x[t,x]. db = sum over t of dh[t,l].
  // Use unit time steps and a zero initial derivative.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Largest dimension representable by the control inputs.
  localparam integer MAX_DIM = 2 ** CONTROL_SIZE - 1;
  // State encoding for the operation sequence.
  typedef enum logic [3:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_DIFFERENCE,
    STATE_WEIGHT_START,
    STATE_WEIGHT_SUM,
    STATE_WEIGHT_STORE,
    STATE_BIAS_START,
    STATE_BIAS_SUM,
    STATE_BIAS_STORE
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                                 state;
  // Latched dimensions and counters for traversing the active samples.
  logic            [        $clog2(MAX_DIM+1)-1:0] len_t;
  logic            [        $clog2(MAX_DIM+1)-1:0] len_x;
  logic            [        $clog2(MAX_DIM+1)-1:0] len_l;
  logic            [        $clog2(MAX_DIM+1)-1:0] idx_l;
  logic            [        $clog2(MAX_DIM+1)-1:0] idx_t;
  logic            [        $clog2(MAX_DIM+1)-1:0] idx_x;
  logic            [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_x;
  logic            [        $clog2(MAX_DIM+1)-1:0] pos_x_1;
  logic            [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_h;
  logic            [        $clog2(MAX_DIM+1)-1:0] pos_h_1;

  // Weight and bias gradient accumulators with training samples.
  ann_word_t acc_weight;
  ann_word_t acc_bias;
  ann_word_t x_buf      [0:MAX_DIM*MAX_DIM-1];
  ann_word_t h_buf      [0:MAX_DIM*MAX_DIM-1];
  ann_word_t delta_buf  [0:MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      state          <= STATE_STARTER;
      READY          <= 1'b0;
      X_OUT_T_ENABLE <= 1'b0;
      X_OUT_X_ENABLE <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;
      B_OUT_L_ENABLE <= 1'b0;
      W_OUT          <= ZERO_DATA;
      B_OUT          <= ZERO_DATA;
      H_OUT_T_ENABLE <= 1'b0;
      H_OUT_L_ENABLE <= 1'b0;
      idx_l          <= 0;
      idx_t          <= 0;
      idx_x          <= 0;
      len_t          <= 0;
      len_x          <= 0;
      len_l          <= 0;
      count_x        <= 0;
      pos_x_1        <= 0;
      count_h        <= 0;
      pos_h_1        <= 0;
    end else begin
      READY          <= 1'b0;
      X_OUT_T_ENABLE <= 1'b0;
      X_OUT_X_ENABLE <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;
      B_OUT_L_ENABLE <= 1'b0;
      H_OUT_T_ENABLE <= 1'b0;
      H_OUT_L_ENABLE <= 1'b0;
      case (state)

        STATE_STARTER: begin
          if (START == 1'b1) begin
            len_t <= SIZE_T_IN;
            len_x <= SIZE_X_IN;
            len_l <= SIZE_L_IN;
            idx_l <= 0;
            idx_t <= 0;
            idx_x <= 0;
            if (SIZE_T_IN == 0 || SIZE_X_IN == 0 || SIZE_L_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_x        <= 0;
              pos_x_1        <= 0;
              X_OUT_T_ENABLE <= 1'b1;
              X_OUT_X_ENABLE <= 1'b1;
              count_h        <= 0;
              pos_h_1        <= 0;
              H_OUT_T_ENABLE <= 1'b1;
              H_OUT_L_ENABLE <= 1'b1;
              state          <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (count_x < len_t * len_x && X_IN_X_ENABLE == 1'b1 && (X_IN_T_ENABLE == 1'b1 || pos_x_1 != 0)) begin
            x_buf[count_x] <= X_IN;
            count_x        <= count_x + 1;
            if (count_x + 1 < len_t * len_x) begin
              if (pos_x_1 + 1 == len_x) begin
                X_OUT_T_ENABLE <= 1'b1;
              end
              X_OUT_X_ENABLE <= 1'b1;
            end
            if (pos_x_1 + 1 == len_x) begin
              pos_x_1 <= 0;
            end else begin
              pos_x_1 <= pos_x_1 + 1;
            end
          end
          if (count_h < len_t * len_l && H_IN_L_ENABLE == 1'b1 && (H_IN_T_ENABLE == 1'b1 || pos_h_1 != 0)) begin
            h_buf[count_h] <= H_IN;
            count_h        <= count_h + 1;
            if (count_h + 1 < len_t * len_l) begin
              if (pos_h_1 + 1 == len_l) begin
                H_OUT_T_ENABLE <= 1'b1;
              end
              H_OUT_L_ENABLE <= 1'b1;
            end
            if (pos_h_1 + 1 == len_l) begin
              pos_h_1 <= 0;
            end else begin
              pos_h_1 <= pos_h_1 + 1;
            end
          end
          if (count_x == len_t * len_x && count_h == len_t * len_l) begin
            state <= STATE_DIFFERENCE;
          end
        end

        STATE_DIFFERENCE: begin
          if (idx_t == 0) begin
            delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)] <= ZERO_DATA;
          end else begin
            delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)] <=
              fp_sub(h_buf[int'(idx_t)*int'(len_l)+int'(idx_l)], h_buf[(int'(idx_t)-1)*int'(len_l)+int'(idx_l)]);
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            if (idx_t + 1 == len_t) begin
              idx_t <= 0;
              state <= STATE_WEIGHT_START;
            end else begin
              idx_t <= idx_t + 1;
            end
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        STATE_WEIGHT_START: begin
          acc_weight <= ZERO_DATA;
          state      <= STATE_WEIGHT_SUM;
        end

        STATE_WEIGHT_SUM: begin
          acc_weight <= fp_add(
            acc_weight,
            fp_mul(
              delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)], x_buf[int'(idx_t)*int'(len_x)+int'(idx_x)])
          );
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= STATE_WEIGHT_STORE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        STATE_WEIGHT_STORE: begin
          W_OUT <= acc_weight;
          if (idx_x == 0) begin
            W_OUT_L_ENABLE <= 1'b1;
          end
          W_OUT_X_ENABLE <= 1'b1;
          if (idx_x + 1 == len_x) begin
            idx_x <= 0;
            if (idx_l + 1 == len_l) begin
              idx_l <= 0;
              state <= STATE_BIAS_START;
            end else begin
              idx_l <= idx_l + 1;
              state <= STATE_WEIGHT_START;
            end
          end else begin
            idx_x <= idx_x + 1;
            state <= STATE_WEIGHT_START;
          end
        end

        STATE_BIAS_START: begin
          acc_bias <= ZERO_DATA;
          state    <= STATE_BIAS_SUM;
        end

        STATE_BIAS_SUM: begin
          acc_bias <= fp_add(acc_bias, delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)]);
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= STATE_BIAS_STORE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        STATE_BIAS_STORE: begin
          B_OUT          <= acc_bias;
          B_OUT_L_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_STARTER;
            READY <= 1'b1;
          end else begin
            idx_l <= idx_l + 1;
            state <= STATE_BIAS_START;
          end
        end

        default: state <= STATE_STARTER;
      endcase
    end
  end

endmodule : model_trainer
