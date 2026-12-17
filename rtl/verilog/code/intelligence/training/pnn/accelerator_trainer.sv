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

module accelerator_trainer #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input  wire  CLK,
  input  wire  RST,

  // CONTROL
  input  wire  START,
  output logic READY,
  input  wire  X_IN_T_ENABLE,
  input  wire  X_IN_X_ENABLE,
  output logic X_OUT_T_ENABLE,
  output logic X_OUT_X_ENABLE,
  output logic W_OUT_L_ENABLE,
  output logic W_OUT_X_ENABLE,
  output logic B_OUT_L_ENABLE,

  // DATA
  input  wire  [CONTROL_SIZE-1:0] SIZE_T_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_X_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_L_IN,
  input  wire  [DATA_SIZE-1:0] X_IN,
  output logic [DATA_SIZE-1:0] W_OUT,
  output logic [DATA_SIZE-1:0] B_OUT,
  input  wire  H_IN_T_ENABLE,
  input  wire  H_IN_L_ENABLE,
  output logic H_OUT_T_ENABLE,
  output logic H_OUT_L_ENABLE,
  input  wire  [DATA_SIZE-1:0] H_IN
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // dW = sum over t of dh[t,l]*x[t,x]. db = sum over t of dh[t,l].
  // Use unit time steps and a zero initial derivative.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  localparam integer MAX_DIM = 2**CONTROL_SIZE-1;
  typedef enum logic [3:0] {
    STARTER_STATE,
    INPUT_STATE,
    DIFFERENCE_STATE,
    WEIGHT_START_STATE,
    WEIGHT_SUM_STATE,
    WEIGHT_STORE_STATE,
    BIAS_START_STATE,
    BIAS_SUM_STATE,
    BIAS_STORE_STATE
  } controller_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  controller_fsm state;
  logic [$clog2(MAX_DIM+1)-1:0] len_t;
  logic [$clog2(MAX_DIM+1)-1:0] len_x;
  logic [$clog2(MAX_DIM+1)-1:0] len_l;
  logic [$clog2(MAX_DIM+1)-1:0] idx_l;
  logic [$clog2(MAX_DIM+1)-1:0] idx_t;
  logic [$clog2(MAX_DIM+1)-1:0] idx_x;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_x;
  logic [$clog2(MAX_DIM+1)-1:0] pos_x_1;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_h;
  logic [$clog2(MAX_DIM+1)-1:0] pos_h_1;

  ann_word acc_weight;
  ann_word acc_bias;
  ann_word x_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word h_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word delta_buf [0:MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      state <= STARTER_STATE;
      READY <= 1'b0;
      X_OUT_T_ENABLE <= 1'b0;
      X_OUT_X_ENABLE <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;
      B_OUT_L_ENABLE <= 1'b0;
      W_OUT <= ZERO_DATA;
      B_OUT <= ZERO_DATA;
      H_OUT_T_ENABLE <= 1'b0;
      H_OUT_L_ENABLE <= 1'b0;
      idx_l <= 0;
      idx_t <= 0;
      idx_x <= 0;
      len_t <= 0;
      len_x <= 0;
      len_l <= 0;
      count_x <= 0;
      pos_x_1 <= 0;
      count_h <= 0;
      pos_h_1 <= 0;
    end else begin
      READY <= 1'b0;
      X_OUT_T_ENABLE <= 1'b0;
      X_OUT_X_ENABLE <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;
      B_OUT_L_ENABLE <= 1'b0;
      H_OUT_T_ENABLE <= 1'b0;
      H_OUT_L_ENABLE <= 1'b0;
      case (state)

        STARTER_STATE: begin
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
              count_x <= 0;
              pos_x_1 <= 0;
              X_OUT_T_ENABLE <= 1'b1;
              X_OUT_X_ENABLE <= 1'b1;
              count_h <= 0;
              pos_h_1 <= 0;
              H_OUT_T_ENABLE <= 1'b1;
              H_OUT_L_ENABLE <= 1'b1;
              state <= INPUT_STATE;
            end
          end
        end

        INPUT_STATE: begin
          if (count_x < len_t*len_x && X_IN_X_ENABLE == 1'b1 && (X_IN_T_ENABLE == 1'b1 || pos_x_1 != 0)) begin
            x_buf[count_x] <= X_IN;
            count_x <= count_x + 1;
            if (count_x + 1 < len_t*len_x) begin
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
          if (count_h < len_t*len_l && H_IN_L_ENABLE == 1'b1 && (H_IN_T_ENABLE == 1'b1 || pos_h_1 != 0)) begin
            h_buf[count_h] <= H_IN;
            count_h <= count_h + 1;
            if (count_h + 1 < len_t*len_l) begin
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
          if (count_x == len_t*len_x && count_h == len_t*len_l) begin
            state <= DIFFERENCE_STATE;
          end
        end

        DIFFERENCE_STATE: begin
          if (idx_t == 0) begin
            delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)] <= ZERO_DATA;
          end else begin
            delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)] <= fp_sub(h_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], h_buf[(int'(idx_t) - 1)*int'(len_l) + int'(idx_l)]);
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            if (idx_t + 1 == len_t) begin
              idx_t <= 0;
              state <= WEIGHT_START_STATE;
            end else begin
              idx_t <= idx_t + 1;
            end
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        WEIGHT_START_STATE: begin
          acc_weight <= ZERO_DATA;
          state <= WEIGHT_SUM_STATE;
        end

        WEIGHT_SUM_STATE: begin
          acc_weight <= fp_add(acc_weight, fp_mul(delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], x_buf[int'(idx_t)*int'(len_x) + int'(idx_x)]));
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= WEIGHT_STORE_STATE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        WEIGHT_STORE_STATE: begin
          W_OUT <= acc_weight;
          if (idx_x == 0) begin
            W_OUT_L_ENABLE <= 1'b1;
          end
          W_OUT_X_ENABLE <= 1'b1;
          if (idx_x + 1 == len_x) begin
            idx_x <= 0;
            if (idx_l + 1 == len_l) begin
              idx_l <= 0;
              state <= BIAS_START_STATE;
            end else begin
              idx_l <= idx_l + 1;
              state <= WEIGHT_START_STATE;
            end
          end else begin
            idx_x <= idx_x + 1;
            state <= WEIGHT_START_STATE;
          end
        end

        BIAS_START_STATE: begin
          acc_bias <= ZERO_DATA;
          state <= BIAS_SUM_STATE;
        end

        BIAS_SUM_STATE: begin
          acc_bias <= fp_add(acc_bias, delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)]);
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= BIAS_STORE_STATE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        BIAS_STORE_STATE: begin
          B_OUT <= acc_bias;
          B_OUT_L_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STARTER_STATE;
            READY <= 1'b1;
          end else begin
            idx_l <= idx_l + 1;
            state <= BIAS_START_STATE;
          end
        end

        default: state <= STARTER_STATE;
      endcase
    end
  end

endmodule
