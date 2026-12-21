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

module accelerator_trainer_matrix_differentiation #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input X_IN_T_ENABLE,
  input X_IN_I_ENABLE,
  input X_IN_L_ENABLE,

  output reg X_OUT_T_ENABLE,
  output reg X_OUT_I_ENABLE,
  output reg X_OUT_L_ENABLE,

  output reg Y_OUT_T_ENABLE,
  output reg Y_OUT_I_ENABLE,
  output reg Y_OUT_L_ENABLE,

  // DATA
  input [CONTROL_SIZE-1:0] SIZE_T_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,

  input [DATA_SIZE-1:0] LENGTH_IN,

  input [DATA_SIZE-1:0] X_IN,

  output reg [DATA_SIZE-1:0] Y_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  // L varies fastest. Only the preceding time slice is needed.
  localparam integer MAX_DIM = 2**CONTROL_SIZE-1;
  localparam integer CAPACITY = MAX_DIM*MAX_DIM;
  reg [DATA_SIZE-1:0] history [0:CAPACITY-1];
  reg [DATA_SIZE-1:0] scale;
  reg [CONTROL_SIZE-1:0] frames, columns, column;
  reg [$clog2(CAPACITY+1)-1:0] span, slot;
  reg active, first_frame;

  always @(posedge CLK or negedge RST) begin
    if (!RST) begin
      active <= 1'b0;
      READY <= 1'b0;
      X_OUT_T_ENABLE <= 1'b0;
      X_OUT_I_ENABLE <= 1'b0;
      X_OUT_L_ENABLE <= 1'b0;
      Y_OUT_T_ENABLE <= 1'b0;
      Y_OUT_I_ENABLE <= 1'b0;
      Y_OUT_L_ENABLE <= 1'b0;
      Y_OUT <= ZERO_DATA;
    end else begin
      READY <= 1'b0;
      Y_OUT_T_ENABLE <= 1'b0;
      Y_OUT_I_ENABLE <= 1'b0;
      Y_OUT_L_ENABLE <= 1'b0;
      if (!active) begin
        if (START) begin
          if (SIZE_T_IN == 0 || SIZE_L_IN == 0 || SIZE_R_IN == 0) begin
            READY <= 1'b1;
          end else begin
            frames <= SIZE_T_IN;
            columns <= SIZE_L_IN;
            span <= SIZE_L_IN * SIZE_R_IN;
            scale <= LENGTH_IN;
            first_frame <= 1'b1;
            slot <= 0;
            column <= 0;
            active <= 1'b1;
            X_OUT_T_ENABLE <= 1'b1;
            X_OUT_I_ENABLE <= 1'b1;
            X_OUT_L_ENABLE <= 1'b1;
          end
        end
      end else if (X_IN_L_ENABLE && (slot != 0 || X_IN_T_ENABLE) && (column != 0 || X_IN_I_ENABLE)) begin
        history[slot] <= X_IN;
        Y_OUT <= first_frame ? ZERO_DATA : fp_mul(fp_sub(X_IN, history[slot]), scale);
        Y_OUT_T_ENABLE <= slot == 0;
        Y_OUT_I_ENABLE <= column == 0;
        Y_OUT_L_ENABLE <= 1'b1;
        X_OUT_T_ENABLE <= slot + 1 == span && frames > 1;
        X_OUT_I_ENABLE <= column + 1 == columns && (slot + 1 != span || frames > 1);
        column <= column + 1 == columns ? 0 : column + 1'b1;
        if (slot + 1 == span) begin
          first_frame <= 1'b0;
          slot <= 0;
          frames <= frames - 1'b1;
          if (frames == 1) begin
            active <= 1'b0;
            READY <= 1'b1;
            X_OUT_L_ENABLE <= 1'b0;
          end
        end else begin
          slot <= slot + 1'b1;
        end
      end
    end
  end

endmodule
