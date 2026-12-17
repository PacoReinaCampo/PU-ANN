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

module accelerator_vector_softmax #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input  wire  CLK,
  input  wire  RST,

  // CONTROL
  input  wire  START,
  output logic READY,
  input  wire  DATA_IN_ENABLE,
  output logic DATA_ENABLE,
  output logic DATA_OUT_ENABLE,

  // DATA
  input  wire  [CONTROL_SIZE-1:0] SIZE_IN,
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
    INIT_STATE,
    MAX_STATE,
    EXP_STATE,
    SUM_STATE,
    OUTPUT_STATE
  } controller_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  controller_fsm state;
  logic [$clog2(MAX_DIM+1)-1:0] len_i;
  logic [$clog2(MAX_DIM+1)-1:0] idx_i;
  logic [$clog2(MAX_DIM+1)-1:0] count_data;

  ann_word row_max;
  ann_word row_sum;
  ann_word data_buf [0:MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      state <= STARTER_STATE;
      READY <= 1'b0;
      DATA_ENABLE <= 1'b0;
      DATA_OUT_ENABLE <= 1'b0;
      DATA_OUT <= ZERO_DATA;
      idx_i <= 0;
      len_i <= 0;
      count_data <= 0;
    end else begin
      READY <= 1'b0;
      DATA_ENABLE <= 1'b0;
      DATA_OUT_ENABLE <= 1'b0;
      case (state)

        STARTER_STATE: begin
          if (START == 1'b1) begin
            len_i <= SIZE_IN;
            idx_i <= 0;
            if (SIZE_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_data <= 0;
              DATA_ENABLE <= 1'b1;
              state <= INPUT_STATE;
            end
          end
        end

        INPUT_STATE: begin
          if (count_data < len_i && DATA_IN_ENABLE == 1'b1) begin
            data_buf[count_data] <= DATA_IN;
            count_data <= count_data + 1;
            if (count_data + 1 < len_i) begin
              DATA_ENABLE <= 1'b1;
            end
          end
          if (count_data == len_i) begin
            state <= INIT_STATE;
          end
        end

        INIT_STATE: begin
          row_sum <= ZERO_DATA;
          row_max <= data_buf[0];
          state <= MAX_STATE;
        end

        MAX_STATE: begin
          if (fp_less(row_max, data_buf[idx_i])) begin
            row_max <= data_buf[idx_i];
          end
          if (idx_i + 1 == len_i) begin
            idx_i <= 0;
            state <= EXP_STATE;
          end else begin
            idx_i <= idx_i + 1;
          end
        end

        EXP_STATE: begin
          data_buf[idx_i] <= exp_negative(fp_sub(row_max, data_buf[idx_i]));
          if (idx_i + 1 == len_i) begin
            idx_i <= 0;
            state <= SUM_STATE;
          end else begin
            idx_i <= idx_i + 1;
          end
        end

        SUM_STATE: begin
          row_sum <= fp_add(row_sum, data_buf[idx_i]);
          if (idx_i + 1 == len_i) begin
            idx_i <= 0;
            state <= OUTPUT_STATE;
          end else begin
            idx_i <= idx_i + 1;
          end
        end

        OUTPUT_STATE: begin
          DATA_OUT <= fp_div(data_buf[idx_i], row_sum);
          DATA_OUT_ENABLE <= 1'b1;
          if (idx_i + 1 == len_i) begin
            idx_i <= 0;
            state <= STARTER_STATE;
            READY <= 1'b1;
          end else begin
            idx_i <= idx_i + 1;
          end
        end

        default: state <= STARTER_STATE;
      endcase
    end
  end

endmodule
