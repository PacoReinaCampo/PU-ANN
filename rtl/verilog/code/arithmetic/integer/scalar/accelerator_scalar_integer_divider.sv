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

// Perform integer division on scalar operands.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
module accelerator_scalar_integer_divider #(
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

  // Operand words for the current operation.
  input [DATA_SIZE-1:0] DATA_A_IN,
  input [DATA_SIZE-1:0] DATA_B_IN,

  // Result word and division remainder.
  output reg [DATA_SIZE-1:0] DATA_OUT,
  output reg [DATA_SIZE-1:0] REMAINDER_OUT
);

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // State encoding for the divider sequencer.
  typedef enum logic [0:0] {
    STATE_STARTER,
    STATE_ENDER
  } divider_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  divider_ctrl_fsm_t divider_ctrl_fsm_int;

  // Data Internal
  reg  [          DATA_SIZE-1:0] quotient;
  reg  [          DATA_SIZE-1:0] divisor;
  reg  [          DATA_SIZE-1:0] residual;
  reg                            negative_q;
  reg                            negative_r;
  reg  [$clog2(DATA_SIZE+1)-1:0] remaining;
  // Shift the next dividend bit into the partial remainder.
  wire [          DATA_SIZE-1:0] trial = (residual << 1) | DATA_SIZE'(quotient[DATA_SIZE-1]);

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Restoring division, one quotient bit per clock. The remainder follows A.
  // Division by zero returns quotient 1 and remainder 0.
  always @(posedge CLK or negedge RST) begin : p_control
    if (!RST) begin
      divider_ctrl_fsm_int <= STATE_STARTER;
      DATA_OUT             <= '0;
      REMAINDER_OUT        <= '0;
      READY                <= 1'b0;
    end else begin
      READY <= 1'b0;
      case (divider_ctrl_fsm_int)
        STATE_STARTER: begin
          if (START) begin
            quotient             <= DATA_A_IN[DATA_SIZE-1] ? -DATA_A_IN : DATA_A_IN;
            divisor              <= DATA_B_IN[DATA_SIZE-1] ? -DATA_B_IN : DATA_B_IN;
            residual             <= '0;
            negative_q           <= DATA_A_IN[DATA_SIZE-1] ^ DATA_B_IN[DATA_SIZE-1];
            negative_r           <= DATA_A_IN[DATA_SIZE-1];
            remaining            <= $clog2(DATA_SIZE + 1)'(DATA_SIZE);
            divider_ctrl_fsm_int <= STATE_ENDER;
          end
        end

        STATE_ENDER: begin
          if (divisor == 0) begin
            DATA_OUT             <= 1;
            REMAINDER_OUT        <= '0;
            READY                <= 1'b1;
            divider_ctrl_fsm_int <= STATE_STARTER;
          end else if (remaining == 0) begin
            DATA_OUT             <= negative_q ? -quotient : quotient;
            REMAINDER_OUT        <= negative_r ? -residual : residual;
            READY                <= 1'b1;
            divider_ctrl_fsm_int <= STATE_STARTER;
          end else begin
            quotient  <= (quotient << 1) | DATA_SIZE'(trial >= divisor);
            residual  <= trial >= divisor ? trial - divisor : trial;
            remaining <= remaining - 1'b1;
          end
        end
      endcase
    end
  end

endmodule : accelerator_scalar_integer_divider
