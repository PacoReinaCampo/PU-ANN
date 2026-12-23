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

// Perform floating-point addition or subtraction on scalar operands.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
module accelerator_scalar_float_adder #(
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

  // Select addition or subtraction for the operand pair.
  input OPERATION,

  // Operand words for the current operation.
  input [DATA_SIZE-1:0] DATA_A_IN,
  input [DATA_SIZE-1:0] DATA_B_IN,

  // Result word and overflow indicator.
  output reg [DATA_SIZE-1:0] DATA_OUT,
  output reg                 OVERFLOW_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // State encoding for the adder sequencer.
  typedef enum logic [0:0] {
    STATE_STARTER,
    STATE_ENDER
  } adder_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  adder_ctrl_fsm_t adder_ctrl_fsm_int;

  // Data Internal
  logic      operation_int;
  // Operands retained across execution phases.
  ann_word_t data_a_int;
  ann_word_t data_b_int;

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      adder_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      DATA_OUT <= ZERO_DATA;

      OVERFLOW_OUT <= 1'b0;

      // Control Outputs
      READY <= 1'b0;

      // Data Internal
      data_a_int <= ZERO_DATA;
      data_b_int <= ZERO_DATA;

    end else begin
      case (adder_ctrl_fsm_int)
        STATE_STARTER: begin
          // Control Outputs
          READY <= 1'b0;

          if (START == 1'b1) begin
            // Data Internal
            operation_int <= OPERATION;
            data_a_int    <= DATA_A_IN;
            data_b_int    <= DATA_B_IN;

            // FSM Control
            adder_ctrl_fsm_int <= STATE_ENDER;
          end

        end
        STATE_ENDER: begin

          // Data Outputs
          if (operation_int == 1'b1) begin
            DATA_OUT <= fp_sub(data_a_int, data_b_int);
          end else begin
            DATA_OUT <= fp_add(data_a_int, data_b_int);
          end

          OVERFLOW_OUT <= 1'b0;

          // Control Outputs
          READY <= 1'b1;

          // FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;

        end
        default: begin
          // FSM Control
          adder_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule : accelerator_scalar_float_adder
