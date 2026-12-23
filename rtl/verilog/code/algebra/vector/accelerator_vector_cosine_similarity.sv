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

// Sequence the input and result transfers for vector cosine similarity.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
module accelerator_vector_cosine_similarity #(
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

  // Qualify incoming samples for the active stream dimensions.
  input DATA_A_IN_ENABLE,
  input DATA_B_IN_ENABLE,

  // Coordinate outgoing transfers along the active stream dimensions.
  output reg DATA_OUT_ENABLE,

  // Dimension limits and data words for the active streams.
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

  // State encoding for the operation sequence.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_ACCUMULATE,
    STATE_OUTPUT
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                    state;
  // Count iterations still needed to complete the operation.
  logic            [CONTROL_SIZE-1:0] remaining;
  logic                               have_a;
  logic                               have_b;
  // Operand samples and running reduction terms.
  ann_word_t                          sample_a;
  ann_word_t                          sample_b;
  ann_word_t                          total;
  ann_word_t                          square_a;
  ann_word_t                          square_b;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Cosine similarity. A zero norm returns zero.
  // Hold each input independently until the pair is complete.
  always @(posedge CLK or negedge RST) begin : p_control
    if (!RST) begin
      state           <= STATE_STARTER;
      READY           <= 1'b0;
      DATA_OUT        <= ZERO_DATA;
      DATA_OUT_ENABLE <= 1'b0;
      have_a          <= 1'b0;
      have_b          <= 1'b0;
    end else begin
      READY           <= 1'b0;
      DATA_OUT_ENABLE <= 1'b0;
      case (state)
        STATE_STARTER: begin
          if (START) begin
            remaining <= LENGTH_IN;
            total     <= ZERO_DATA;
            square_a  <= ZERO_DATA;
            square_b  <= ZERO_DATA;
            if (LENGTH_IN == 0) begin
              DATA_OUT <= ZERO_DATA;
              READY    <= 1'b1;
            end else begin
              state <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (!have_a && DATA_A_IN_ENABLE) begin
            sample_a <= DATA_A_IN;
            have_a   <= 1'b1;
          end
          if (!have_b && DATA_B_IN_ENABLE) begin
            sample_b <= DATA_B_IN;
            have_b   <= 1'b1;
          end
          if ((have_a || DATA_A_IN_ENABLE) && (have_b || DATA_B_IN_ENABLE)) begin
            state <= STATE_ACCUMULATE;
          end
        end

        STATE_ACCUMULATE: begin
          have_a   <= 1'b0;
          have_b   <= 1'b0;
          total    <= fp_add(total, fp_mul(sample_a, sample_b));
          square_a <= fp_add(square_a, fp_mul(sample_a, sample_a));
          square_b <= fp_add(square_b, fp_mul(sample_b, sample_b));
          state    <= STATE_OUTPUT;
        end

        STATE_OUTPUT: begin
          DATA_OUT_ENABLE <= 1'b1;
          if (remaining == 1) begin
            DATA_OUT <= fp_div(fp_div(total, fp_sqrt(square_a)), fp_sqrt(square_b));
            READY    <= 1'b1;
            state    <= STATE_STARTER;
          end else begin
            remaining <= remaining - 1'b1;
            state     <= STATE_INPUT;
          end
        end
      endcase
    end
  end

endmodule : accelerator_vector_cosine_similarity
