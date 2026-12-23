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

// Use the start and ready handshake around an iterative modular product.
module accelerator_template #(
  // Width of each sample word in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 64
) (
  // Clock and reset for the current test.
  input clk,
  input rst,

  // Start and completion handshake for the test transaction.
  input      start,
  output reg ready,

  // Operands and result words for the test transaction.
  input      [DATA_SIZE-1:0] data_a_in,
  input      [DATA_SIZE-1:0] data_b_in,
  input      [DATA_SIZE-1:0] data_x_in,
  output reg [DATA_SIZE-1:0] data_out
);

  //////////////////////////////////////////////////////////////////////////////
  // Controller states
  //////////////////////////////////////////////////////////////////////////////

  // Controller state encodings including the initial idle state.
  parameter [2:0] STATE_IDLE = 0;
  parameter [2:0] STATE_CHECK_ADDEND = 1;
  parameter [2:0] STATE_REDUCE_ADDEND = 2;
  parameter [2:0] STATE_ACCUMULATE = 3;
  parameter [2:0] STATE_FINISH = 4;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Width-matched constants for control and indexing.
  parameter ZERO_CONTROL = 0;
  parameter ONE_CONTROL = 1;
  parameter TWO_CONTROL = 2;
  parameter THREE_CONTROL = 3;

  // Encoded data constants for the stimulus patterns.
  parameter ZERO_DATA = 0;
  parameter ONE_DATA = 1;
  parameter TWO_DATA = 2;
  parameter THREE_DATA = 3;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  reg [2:0] current_state;

  // Data Internal
  reg [DATA_SIZE:0] multiplier;
  reg [DATA_SIZE:0] addend;

  // Retain the running arithmetic result.
  reg [DATA_SIZE:0] accumulator;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // data_out = data_a_in · data_b_in mod data_x_in

  // CONTROL
  // The original sensitivity includes reset release. Preserve the low-level reset test.
  always @(posedge clk or posedge rst) begin : p_modular_product
    if (rst == 1'b0) begin
      // Data Outputs
      data_out <= ZERO_DATA;

      // Control Outputs
      ready <= 1'b0;

      // Assignation
      multiplier <= ZERO_DATA;
      addend     <= ZERO_DATA;

      accumulator <= ZERO_DATA;
    end else begin
      case (current_state)
        STATE_IDLE: begin  // STEP 0
          // Control Outputs
          ready <= 1'b0;

          if (start == 1'b1) begin
            // Assignation
            multiplier <= {1'b0, data_a_in};
            addend     <= {1'b0, data_b_in};

            if (data_a_in[0] == 1'b1) begin
              accumulator <= {1'b0, data_b_in};
            end else begin
              accumulator <= ZERO_DATA;
            end

            // FSM Control
            current_state <= STATE_CHECK_ADDEND;
          end
        end
        STATE_CHECK_ADDEND: begin  // STEP 1
          // Assignation
          multiplier <= multiplier;
          addend     <= addend;

          // FSM Control
          if (addend < {1'b0, data_x_in}) begin
            current_state <= STATE_ACCUMULATE;
          end else begin
            current_state <= STATE_REDUCE_ADDEND;
          end
        end
        STATE_REDUCE_ADDEND: begin  // STEP 2
          if (addend < {1'b0, data_x_in}) begin
            // FSM Control
            current_state <= STATE_ACCUMULATE;
          end else begin
            // Assignation
            addend <= (addend - {1'b0, data_x_in});
          end
        end
        STATE_ACCUMULATE: begin  // STEP 3
          // Assignation
          if (multiplier[0] == 1'b1) begin
            if ((accumulator + addend) < {1'b0, data_x_in}) begin
              accumulator <= (accumulator + addend);
            end else begin
              accumulator <= (accumulator + addend - {1'b0, data_x_in});
            end
          end else begin
            if (accumulator >= {1'b0, data_x_in}) begin
              accumulator <= (accumulator - data_x_in);
            end
          end
          // FSM Control
          current_state <= STATE_FINISH;
        end
        STATE_FINISH: begin  // STEP 4
          if (multiplier == {1'b0, ONE_CONTROL}) begin
            // Data Outputs
            data_out <= accumulator[DATA_SIZE-1:0];

            // Control Outputs
            ready <= 1'b1;

            // FSM Control
            current_state <= STATE_IDLE;
          end else begin
            // FSM Control
            current_state <= STATE_CHECK_ADDEND;
          end
        end
        default: begin
          // FSM Control
          current_state <= STATE_IDLE;
        end
      endcase
    end
  end

endmodule
