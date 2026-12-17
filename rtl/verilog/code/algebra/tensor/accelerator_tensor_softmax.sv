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

module accelerator_tensor_softmax #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input  wire  CLK,
  input  wire  RST,

  // CONTROL
  input  wire  START,
  output logic READY,
  input  wire  DATA_IN_I_ENABLE,
  input  wire  DATA_IN_J_ENABLE,
  input  wire  DATA_IN_K_ENABLE,
  output logic DATA_I_ENABLE,
  output logic DATA_J_ENABLE,
  output logic DATA_K_ENABLE,
  output logic DATA_OUT_I_ENABLE,
  output logic DATA_OUT_J_ENABLE,
  output logic DATA_OUT_K_ENABLE,

  // DATA
  input  wire  [CONTROL_SIZE-1:0] SIZE_I_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_J_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_K_IN,
  input  wire  [DATA_SIZE-1:0] DATA_IN,
  output logic [DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Softmax along the last axis. Subtract the row maximum before exponentiation.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  localparam integer MAX_DIM = 2**CONTROL_SIZE-1;
  typedef enum logic [2:0] {
    STARTER_STATE,
    INPUT_STATE,
    ROW_INIT_STATE,
    ROW_MAX_STATE,
    ROW_EXP_STATE,
    ROW_SUM_STATE,
    ROW_OUTPUT_STATE,
    ROW_NEXT_STATE
  } controller_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  controller_fsm state;
  logic [$clog2(MAX_DIM+1)-1:0] len_i;
  logic [$clog2(MAX_DIM+1)-1:0] len_j;
  logic [$clog2(MAX_DIM+1)-1:0] len_k;
  logic [$clog2(MAX_DIM+1)-1:0] idx_i;
  logic [$clog2(MAX_DIM+1)-1:0] idx_j;
  logic [$clog2(MAX_DIM+1)-1:0] idx_k;
  logic [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_data;
  logic [$clog2(MAX_DIM+1)-1:0] pos_data_1;
  logic [$clog2(MAX_DIM+1)-1:0] pos_data_2;

  ann_word row_max;
  ann_word row_sum;
  ann_word data_buf [0:MAX_DIM*MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      state <= STARTER_STATE;
      READY <= 1'b0;
      DATA_I_ENABLE <= 1'b0;
      DATA_J_ENABLE <= 1'b0;
      DATA_K_ENABLE <= 1'b0;
      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;
      DATA_OUT_K_ENABLE <= 1'b0;
      DATA_OUT <= ZERO_DATA;
      idx_i <= 0;
      idx_j <= 0;
      idx_k <= 0;
      len_i <= 0;
      len_j <= 0;
      len_k <= 0;
      count_data <= 0;
      pos_data_1 <= 0;
      pos_data_2 <= 0;
    end else begin
      READY <= 1'b0;
      DATA_I_ENABLE <= 1'b0;
      DATA_J_ENABLE <= 1'b0;
      DATA_K_ENABLE <= 1'b0;
      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;
      DATA_OUT_K_ENABLE <= 1'b0;
      case (state)

        STARTER_STATE: begin
          if (START == 1'b1) begin
            len_i <= SIZE_I_IN;
            len_j <= SIZE_J_IN;
            len_k <= SIZE_K_IN;
            idx_i <= 0;
            idx_j <= 0;
            idx_k <= 0;
            if (SIZE_I_IN == 0 || SIZE_J_IN == 0 || SIZE_K_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_data <= 0;
              pos_data_1 <= 0;
              pos_data_2 <= 0;
              DATA_I_ENABLE <= 1'b1;
              DATA_J_ENABLE <= 1'b1;
              DATA_K_ENABLE <= 1'b1;
              state <= INPUT_STATE;
            end
          end
        end

        INPUT_STATE: begin
          if (count_data < len_i*len_j*len_k && DATA_IN_K_ENABLE == 1'b1 && (DATA_IN_I_ENABLE == 1'b1 || pos_data_1 != 0 || pos_data_2 != 0) && (DATA_IN_J_ENABLE == 1'b1 || pos_data_2 != 0)) begin
            data_buf[count_data] <= DATA_IN;
            count_data <= count_data + 1;
            if (count_data + 1 < len_i*len_j*len_k) begin
              if (pos_data_1 + 1 == len_j && pos_data_2 + 1 == len_k) begin
                DATA_I_ENABLE <= 1'b1;
              end
              if (pos_data_2 + 1 == len_k) begin
                DATA_J_ENABLE <= 1'b1;
              end
              DATA_K_ENABLE <= 1'b1;
            end
            if (pos_data_2 + 1 == len_k) begin
              pos_data_2 <= 0;
              if (pos_data_1 + 1 == len_j) begin
                pos_data_1 <= 0;
              end else begin
                pos_data_1 <= pos_data_1 + 1;
              end
            end else begin
              pos_data_2 <= pos_data_2 + 1;
            end
          end
          if (count_data == len_i*len_j*len_k) begin
            state <= ROW_INIT_STATE;
          end
        end

        ROW_INIT_STATE: begin
          row_sum <= ZERO_DATA;
          row_max <= data_buf[((int'(idx_i)*int'(len_j) + int'(idx_j))*int'(len_k) + 0)];
          state <= ROW_MAX_STATE;
        end

        ROW_MAX_STATE: begin
          if (fp_less(row_max, data_buf[((int'(idx_i)*int'(len_j) + int'(idx_j))*int'(len_k) + int'(idx_k))])) begin
            row_max <= data_buf[((int'(idx_i)*int'(len_j) + int'(idx_j))*int'(len_k) + int'(idx_k))];
          end
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            state <= ROW_EXP_STATE;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        ROW_EXP_STATE: begin
          data_buf[((int'(idx_i)*int'(len_j) + int'(idx_j))*int'(len_k) + int'(idx_k))] <= exp_negative(fp_sub(row_max, data_buf[((int'(idx_i)*int'(len_j) + int'(idx_j))*int'(len_k) + int'(idx_k))]));
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            state <= ROW_SUM_STATE;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        ROW_SUM_STATE: begin
          row_sum <= fp_add(row_sum, data_buf[((int'(idx_i)*int'(len_j) + int'(idx_j))*int'(len_k) + int'(idx_k))]);
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            state <= ROW_OUTPUT_STATE;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        ROW_OUTPUT_STATE: begin
          DATA_OUT <= fp_div(data_buf[((int'(idx_i)*int'(len_j) + int'(idx_j))*int'(len_k) + int'(idx_k))], row_sum);
          if (idx_j == 0 && idx_k == 0) begin
            DATA_OUT_I_ENABLE <= 1'b1;
          end
          if (idx_k == 0) begin
            DATA_OUT_J_ENABLE <= 1'b1;
          end
          DATA_OUT_K_ENABLE <= 1'b1;
          if (idx_k + 1 == len_k) begin
            idx_k <= 0;
            state <= ROW_NEXT_STATE;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        ROW_NEXT_STATE: begin
          if (idx_j + 1 == len_j) begin
            idx_j <= 0;
            if (idx_i + 1 == len_i) begin
              idx_i <= 0;
              state <= STARTER_STATE;
              READY <= 1'b1;
            end else begin
              idx_i <= idx_i + 1;
              state <= ROW_INIT_STATE;
            end
          end else begin
            idx_j <= idx_j + 1;
            state <= ROW_INIT_STATE;
          end
        end

        default: state <= STARTER_STATE;
      endcase
    end
  end

endmodule
