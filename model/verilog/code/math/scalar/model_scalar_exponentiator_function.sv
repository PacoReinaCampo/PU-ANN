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

// Evaluate the exponentiator function on scalar inputs.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
module model_scalar_exponentiator_function #(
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

  // Input operands and corresponding result word.
  input      [DATA_SIZE-1:0] DATA_IN,
  output reg [DATA_SIZE-1:0] DATA_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // State encoding for the exponentiator sequencer.
  typedef enum logic [0:0] {
    STATE_STARTER,
    STATE_ENDER
  } exponentiator_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  exponentiator_ctrl_fsm_t exponentiator_ctrl_fsm_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = exponentiator(DATA_IN)

  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      exponentiator_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      DATA_OUT <= ZERO_DATA;

      // Control Outputs
      READY <= 1'b0;

    end else begin

      case (exponentiator_ctrl_fsm_int)
        STATE_STARTER: begin
          // Control Outputs
          READY <= 1'b0;

          if (START == 1'b1) begin
            // FSM Control
            exponentiator_ctrl_fsm_int <= STATE_ENDER;
          end

        end
        STATE_ENDER: begin

          // Data Outputs
          DATA_OUT <= function_scalar_exponentiator(DATA_IN);

          // Control Outputs
          READY <= 1'b1;

          // FSM Control
          exponentiator_ctrl_fsm_int <= STATE_STARTER;

        end
        default: begin
          // FSM Control
          exponentiator_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule : model_scalar_exponentiator_function
