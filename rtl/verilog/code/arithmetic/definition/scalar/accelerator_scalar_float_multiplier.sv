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

// Perform floating-point multiplication on scalar operands.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
module accelerator_scalar_float_multiplier #(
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

  // Result word and overflow indicator.
  output wire [DATA_SIZE-1:0] DATA_OUT,
  output reg                  OVERFLOW_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Field widths for binary64 fraction and exponent extraction.
  localparam integer MANTISSA_SIZE = 52;
  localparam integer EXPONENT_SIZE = 11;

  // Width-matched constants for significand arithmetic.
  localparam logic [MANTISSA_SIZE-2:0] ZERO_MANTISSA = '0;
  localparam logic [MANTISSA_SIZE-2:0] ONE_MANTISSA = (MANTISSA_SIZE - 1)'(1);

  // Width-matched constants for exponent arithmetic.
  localparam logic [EXPONENT_SIZE:0] ZERO_EXPONENT = '0;
  localparam logic [EXPONENT_SIZE:0] ONE_EXPONENT = (EXPONENT_SIZE + 1)'(1);

  // All-set and all-clear significand masks.
  localparam logic [MANTISSA_SIZE-1:0] MANTISSA_FULL = '1;
  localparam logic [MANTISSA_SIZE-1:0] MANTISSA_EMPTY = '0;

  // All-set and all-clear exponent masks.
  localparam logic [EXPONENT_SIZE-1:0] EXPONENT_FULL = '1;
  localparam logic [EXPONENT_SIZE-1:0] EXPONENT_EMPTY = '0;

  // Full-width zero for product comparisons.
  localparam logic [2*MANTISSA_SIZE+1:0] ZERO_PRODUCT = '0;

  // Low-order padding for the widened operand.
  localparam logic [MANTISSA_SIZE:0] ZERO_PADDING = '0;

  // Bias for converting between stored and signed exponents.
  localparam logic [EXPONENT_SIZE:0] BIAS_EXPONENT = 12'b001111111111;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // State encoding for the multiplier sequencer.
  typedef enum logic [1:0] {
    STATE_STARTER,
    STATE_OPERATION,
    STATE_NORMALIZATION,
    STATE_ENDER
  } multiplier_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  multiplier_ctrl_fsm_t multiplier_ctrl_fsm_int;

  // Data Internal
  wire [MANTISSA_SIZE:0] data_a_in_mantissa_int;


  // Sign bits extracted from the two input words.
  wire data_a_in_sign_int;
  wire data_b_in_sign_int;

  // Retain the result significand before packing.
  reg [MANTISSA_SIZE-1:0] data_out_mantissa_int;

  // Retain the result exponent before packing.
  reg [EXPONENT_SIZE-1:0] data_out_exponent_int;

  // Sign bit for the packed result.
  reg data_out_sign_int;

  // Intermediate significand during normalization.
  reg [2*MANTISSA_SIZE+1:0] data_mantissa_int;
  reg [2*MANTISSA_SIZE+1:0] data_product_int;

  // Working exponent before final result encoding.
  reg [EXPONENT_SIZE:0] data_exponent_int;

  // Working sign of the arithmetic result.
  reg data_sign_int;

  // Control Internal
  integer index_loop;

  // Data Internal
  reg  [  DATA_SIZE-1:0] operand_a;
  reg  [  DATA_SIZE-1:0] operand_b;
  // Hold the second operand during evaluation.
  wire [MANTISSA_SIZE:0] latched_b = {1'b1, operand_b[MANTISSA_SIZE-1:0]};

  assign data_a_in_mantissa_int = {1'b1, DATA_A_IN[MANTISSA_SIZE-1:0]};


  assign data_a_in_sign_int = DATA_A_IN[DATA_SIZE-1];
  assign data_b_in_sign_int = DATA_B_IN[DATA_SIZE-1];

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      multiplier_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      OVERFLOW_OUT <= 1'b0;

      // Control Outputs
      READY <= 1'b0;

      // Data Internal
      data_out_mantissa_int <= MANTISSA_EMPTY;

      data_out_exponent_int <= EXPONENT_EMPTY;

      data_out_sign_int <= 1'b0;

      data_mantissa_int <= ZERO_PRODUCT;
      data_product_int  <= ZERO_PRODUCT;

      data_exponent_int <= ZERO_EXPONENT;

      data_sign_int <= 1'b0;

    end else begin
      case (multiplier_ctrl_fsm_int)
        STATE_STARTER: begin
          // Control Outputs
          READY        <= 1'b0;
          OVERFLOW_OUT <= 1'b0;

          if (START == 1'b1) begin
            // Hold both operands across the iterative operation.
            operand_a <= DATA_A_IN;
            operand_b <= DATA_B_IN;

            // Data Internal
            data_product_int  <= {ZERO_PADDING, data_a_in_mantissa_int};
            data_mantissa_int <= ZERO_PRODUCT;

            data_sign_int <= data_a_in_sign_int ^ data_b_in_sign_int;

            // Control Internal
            index_loop <= 0;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_OPERATION;
          end

        end
        STATE_OPERATION: begin

          if (operand_a[DATA_SIZE-2:MANTISSA_SIZE] == EXPONENT_FULL ||
              operand_b[DATA_SIZE-2:MANTISSA_SIZE] == EXPONENT_FULL) begin
            // Control Outputs
            READY <= 1'b1;

            // Data Internal
            data_out_exponent_int <= EXPONENT_FULL;
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_sign_int     <= data_sign_int;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_STARTER;
          end else if (operand_a[DATA_SIZE-2:MANTISSA_SIZE] == EXPONENT_EMPTY ||
                       operand_b[DATA_SIZE-2:MANTISSA_SIZE] == EXPONENT_EMPTY) begin
            // Control Outputs
            READY <= 1'b1;

            // Data Internal
            data_out_exponent_int <= EXPONENT_EMPTY;
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_sign_int     <= 1'b0;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_STARTER;
          end else begin
            // Data Internal
            if (latched_b[index_loop] == 1'b1) begin
              data_mantissa_int <= data_mantissa_int + data_product_int;
            end

            data_product_int <= {data_product_int[2*MANTISSA_SIZE:0], 1'b0};

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_NORMALIZATION;
          end

        end
        STATE_NORMALIZATION: begin

          // Data Internal
          if (data_mantissa_int[2*MANTISSA_SIZE+1] == 1'b1) begin
            data_out_mantissa_int <= data_mantissa_int[2*MANTISSA_SIZE:MANTISSA_SIZE+1] +
              ({ZERO_MANTISSA, data_mantissa_int[MANTISSA_SIZE]});

            data_exponent_int <= ({1'b0, operand_a[DATA_SIZE-2:MANTISSA_SIZE]}) +
              ({1'b0, operand_b[DATA_SIZE-2:MANTISSA_SIZE]}) + ONE_EXPONENT - BIAS_EXPONENT;
          end else begin
            data_out_mantissa_int <= data_mantissa_int[2*MANTISSA_SIZE-1:MANTISSA_SIZE] +
              ({ZERO_MANTISSA, data_mantissa_int[MANTISSA_SIZE-1]});

            data_exponent_int <= ({1'b0, operand_a[DATA_SIZE-2:MANTISSA_SIZE]}) +
              ({1'b0, operand_b[DATA_SIZE-2:MANTISSA_SIZE]}) - BIAS_EXPONENT;
          end

          if (index_loop == MANTISSA_SIZE) begin
            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_ENDER;
          end else begin
            // Control Internal
            index_loop <= index_loop + 1;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_OPERATION;
          end

        end
        STATE_ENDER: begin

          // Data Internal
          if (data_exponent_int[EXPONENT_SIZE:EXPONENT_SIZE-1] == 2'b10) begin
            // Overflow
            OVERFLOW_OUT          <= 1'b1;
            data_out_exponent_int <= EXPONENT_FULL;
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_sign_int     <= data_sign_int;
          end else if (data_exponent_int[EXPONENT_SIZE:EXPONENT_SIZE-1] == 2'b11) begin
            // Underflow
            data_out_exponent_int <= EXPONENT_EMPTY;
            data_out_mantissa_int <= MANTISSA_EMPTY;
            data_out_sign_int     <= 1'b0;
          end else begin
            // Normal
            data_out_exponent_int <= data_exponent_int[EXPONENT_SIZE-1:0];
            data_out_sign_int     <= data_sign_int;
          end

          // Control Outputs
          READY <= 1'b1;

          // FSM Control
          multiplier_ctrl_fsm_int <= STATE_STARTER;

        end
        default: begin
          // FSM Control
          multiplier_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // Data Outputs
  assign DATA_OUT = {data_out_sign_int, data_out_exponent_int, data_out_mantissa_int};

endmodule : accelerator_scalar_float_multiplier
