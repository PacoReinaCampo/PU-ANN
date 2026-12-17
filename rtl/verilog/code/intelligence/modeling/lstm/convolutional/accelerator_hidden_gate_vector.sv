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

module accelerator_hidden_gate_vector #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input  wire  CLK,
  input  wire  RST,

  // CONTROL
  input  wire  START,
  output logic READY,
  input  wire  S_IN_ENABLE,
  input  wire  O_IN_ENABLE,
  output logic S_OUT_ENABLE,
  output logic O_OUT_ENABLE,
  output logic H_OUT_ENABLE,

  // DATA
  input  wire  [CONTROL_SIZE-1:0] SIZE_L_IN,
  input  wire  [DATA_SIZE-1:0] S_IN,
  input  wire  [DATA_SIZE-1:0] O_IN,
  output logic [DATA_SIZE-1:0] H_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // h[t] = o[t]*tanh(s[t]).
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  localparam integer MAX_DIM = 2**CONTROL_SIZE-1;
  typedef enum logic [1:0] {
    STARTER_STATE,
    INPUT_STATE,
    HIDDEN_STATE
  } controller_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  controller_fsm state;
  logic [$clog2(MAX_DIM+1)-1:0] len_l;
  logic [$clog2(MAX_DIM+1)-1:0] idx_l;
  logic [$clog2(MAX_DIM+1)-1:0] count_s;
  logic [$clog2(MAX_DIM+1)-1:0] count_o;

  ann_word s_buf [0:MAX_DIM-1];
  ann_word o_buf [0:MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      state <= STARTER_STATE;
      READY <= 1'b0;
      S_OUT_ENABLE <= 1'b0;
      O_OUT_ENABLE <= 1'b0;
      H_OUT_ENABLE <= 1'b0;
      H_OUT <= ZERO_DATA;
      idx_l <= 0;
      len_l <= 0;
      count_s <= 0;
      count_o <= 0;
    end else begin
      READY <= 1'b0;
      S_OUT_ENABLE <= 1'b0;
      O_OUT_ENABLE <= 1'b0;
      H_OUT_ENABLE <= 1'b0;
      case (state)

        STARTER_STATE: begin
          if (START == 1'b1) begin
            len_l <= SIZE_L_IN;
            idx_l <= 0;
            if (SIZE_L_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_s <= 0;
              S_OUT_ENABLE <= 1'b1;
              count_o <= 0;
              O_OUT_ENABLE <= 1'b1;
              state <= INPUT_STATE;
            end
          end
        end

        INPUT_STATE: begin
          if (count_s < len_l && S_IN_ENABLE == 1'b1) begin
            s_buf[count_s] <= S_IN;
            count_s <= count_s + 1;
            if (count_s + 1 < len_l) begin
              S_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_o < len_l && O_IN_ENABLE == 1'b1) begin
            o_buf[count_o] <= O_IN;
            count_o <= count_o + 1;
            if (count_o + 1 < len_l) begin
              O_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_s == len_l && count_o == len_l) begin
            state <= HIDDEN_STATE;
          end
        end

        HIDDEN_STATE: begin
          H_OUT <= fp_mul(o_buf[idx_l], fp_tanh(s_buf[idx_l]));
          H_OUT_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STARTER_STATE;
            READY <= 1'b1;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        default: state <= STARTER_STATE;
      endcase
    end
  end

endmodule
