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

module accelerator_vector_cosine_similarity #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input CLK,
  input RST,

  // CONTROL
  input      START,
  output reg READY,

  input DATA_A_IN_ENABLE,
  input DATA_B_IN_ENABLE,

  output reg DATA_OUT_ENABLE,

  // DATA
  input      [CONTROL_SIZE-1:0] LENGTH_IN,
  input      [   DATA_SIZE-1:0] DATA_A_IN,
  input      [   DATA_SIZE-1:0] DATA_B_IN,
  output reg [   DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  typedef enum logic [1:0] {
    STARTER_STATE, INPUT_STATE, ACCUMULATE_STATE, OUTPUT_STATE
  } controller_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  controller_fsm state;
  logic [CONTROL_SIZE-1:0] remaining;
  logic have_a, have_b;
  ann_word sample_a, sample_b, total;
  ann_word square_a, square_b;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Cosine similarity. A zero norm returns zero.
  // Hold each input independently until the pair is complete.
  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (!RST) begin
      state <= STARTER_STATE;
      READY <= 1'b0;
      DATA_OUT <= ZERO_DATA;
      DATA_OUT_ENABLE <= 1'b0;
      have_a <= 1'b0;
      have_b <= 1'b0;
    end else begin
      READY <= 1'b0;
      DATA_OUT_ENABLE <= 1'b0;
      case (state)
        STARTER_STATE: begin
          if (START) begin
            remaining <= LENGTH_IN;
            total <= ZERO_DATA;
            square_a <= ZERO_DATA;
            square_b <= ZERO_DATA;
            if (LENGTH_IN == 0) begin
              DATA_OUT <= ZERO_DATA;
              READY <= 1'b1;
            end else begin
              state <= INPUT_STATE;
            end
          end
        end

        INPUT_STATE: begin
          if (!have_a && DATA_A_IN_ENABLE) begin
            sample_a <= DATA_A_IN;
            have_a <= 1'b1;
          end
          if (!have_b && DATA_B_IN_ENABLE) begin
            sample_b <= DATA_B_IN;
            have_b <= 1'b1;
          end
          if ((have_a || DATA_A_IN_ENABLE) && (have_b || DATA_B_IN_ENABLE)) begin
            state <= ACCUMULATE_STATE;
          end
        end

        ACCUMULATE_STATE: begin
          have_a <= 1'b0;
          have_b <= 1'b0;
          total <= fp_add(total, fp_mul(sample_a, sample_b));
          square_a <= fp_add(square_a, fp_mul(sample_a, sample_a));
          square_b <= fp_add(square_b, fp_mul(sample_b, sample_b));
          state <= OUTPUT_STATE;
        end

        OUTPUT_STATE: begin
          DATA_OUT_ENABLE <= 1'b1;
          if (remaining == 1) begin
            DATA_OUT <= fp_div(fp_div(total, fp_sqrt(square_a)), fp_sqrt(square_b));
            READY <= 1'b1;
            state <= STARTER_STATE;
          end else begin
            remaining <= remaining - 1'b1;
            state <= INPUT_STATE;
          end
        end
      endcase
    end
  end

endmodule
