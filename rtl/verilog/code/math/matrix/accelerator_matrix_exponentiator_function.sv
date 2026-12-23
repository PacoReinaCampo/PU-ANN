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

// Evaluate the exponentiator function on matrix inputs.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module accelerator_matrix_exponentiator_function #(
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
  input DATA_IN_I_ENABLE,
  input DATA_IN_J_ENABLE,

  // Coordinate outgoing transfers along the active stream dimensions.
  output reg DATA_OUT_I_ENABLE,
  output reg DATA_OUT_J_ENABLE,

  // Dimension limits and data words for the active streams.
  input [CONTROL_SIZE-1:0] SIZE_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_J_IN,
  input [   DATA_SIZE-1:0] DATA_IN,

  // Result word for the current operation.
  output reg [DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // State encoding for the exponentiator sequencer.
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT_I,
    STATE_INPUT_J,
    STATE_ENDER_I,
    STATE_ENDER_J
  } exponentiator_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  exponentiator_ctrl_fsm_t exponentiator_ctrl_fsm_int;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;

  // SCALAR EXPONENTIATOR
  // Launch an element operation on the exponentiator function.
  reg  start_scalar_exponentiator_function;
  // Completion from the exponentiator function.
  wire ready_scalar_exponentiator_function;

  // Operand storage for the exponentiator function.
  reg [DATA_SIZE-1:0] data_in_scalar_exponentiator_function;
  reg [DATA_SIZE-1:0] data_b_in_scalar_exponentiator_function;

  // Result from the exponentiator function.
  wire [DATA_SIZE-1:0] data_out_scalar_exponentiator_function;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = exponentiator(DATA_IN)

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      exponentiator_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      DATA_OUT <= ZERO_DATA;

      // Control Outputs
      READY <= 1'b0;

      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;

      // Control Internal
      start_scalar_exponentiator_function <= 1'b0;

      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;

      // Data Internal
      data_in_scalar_exponentiator_function <= ZERO_DATA;

    end else begin
      case (exponentiator_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          READY <= 1'b0;

          if (START == 1'b1) begin
            // Control Outputs
            DATA_OUT_I_ENABLE <= 1'b1;
            DATA_OUT_J_ENABLE <= 1'b1;

            // Assignations
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            // FSM Control
            exponentiator_ctrl_fsm_int <= STATE_INPUT_I;
          end else begin
            // Control Outputs
            DATA_OUT_I_ENABLE <= 1'b0;
            DATA_OUT_J_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_I: begin  // STEP 1

          if ((DATA_IN_I_ENABLE == 1'b1) && (DATA_IN_J_ENABLE == 1'b1)) begin
            // Data Inputs
            data_in_scalar_exponentiator_function <= DATA_IN;

            // Control Internal
            start_scalar_exponentiator_function <= 1'b1;

            // FSM Control
            if (index_j_loop == SIZE_J_IN - ONE_CONTROL) begin
              exponentiator_ctrl_fsm_int <= STATE_ENDER_I;
            end else begin
              exponentiator_ctrl_fsm_int <= STATE_ENDER_J;
            end
          end

          // Control Outputs
          DATA_OUT_I_ENABLE <= 1'b0;
          DATA_OUT_J_ENABLE <= 1'b0;

        end
        STATE_INPUT_J: begin  // STEP 2

          if (DATA_IN_J_ENABLE == 1'b1) begin
            // Data Inputs
            data_in_scalar_exponentiator_function <= DATA_IN;

            // Control Internal
            start_scalar_exponentiator_function <= 1'b1;

            // FSM Control
            if (index_j_loop == SIZE_J_IN - ONE_CONTROL) begin
              exponentiator_ctrl_fsm_int <= STATE_ENDER_I;
            end else begin
              exponentiator_ctrl_fsm_int <= STATE_ENDER_J;
            end
          end

          // Control Outputs
          DATA_OUT_J_ENABLE <= 1'b0;

        end
        STATE_ENDER_I: begin  // STEP 3

          if (ready_scalar_exponentiator_function == 1'b1) begin
            if ((index_i_loop == SIZE_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_J_IN - ONE_CONTROL)) begin
              // Data Outputs
              DATA_OUT <= data_out_scalar_exponentiator_function;

              // Control Outputs
              DATA_OUT_I_ENABLE <= 1'b1;
              DATA_OUT_J_ENABLE <= 1'b1;

              READY <= 1'b1;

              // Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;

              // FSM Control
              exponentiator_ctrl_fsm_int <= STATE_STARTER;
            end else if ((index_i_loop < SIZE_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_J_IN - ONE_CONTROL)) begin
              // Data Outputs
              DATA_OUT <= data_out_scalar_exponentiator_function;

              // Control Outputs
              DATA_OUT_I_ENABLE <= 1'b1;
              DATA_OUT_J_ENABLE <= 1'b1;

              // Control Internal
              index_i_loop <= index_i_loop + ONE_CONTROL;
              index_j_loop <= ZERO_CONTROL;

              // FSM Control
              exponentiator_ctrl_fsm_int <= STATE_INPUT_I;
            end
          end else begin
            // Control Internal
            start_scalar_exponentiator_function <= 1'b0;
          end

        end
        STATE_ENDER_J: begin  // STEP 3

          if (ready_scalar_exponentiator_function == 1'b1) begin
            if (index_j_loop < SIZE_J_IN - ONE_CONTROL) begin
              // Data Outputs
              DATA_OUT <= data_out_scalar_exponentiator_function;

              // Control Outputs
              DATA_OUT_J_ENABLE <= 1'b1;

              // Control Internal
              index_j_loop <= index_j_loop + ONE_CONTROL;

              // FSM Control
              exponentiator_ctrl_fsm_int <= STATE_INPUT_J;
            end
          end else begin
            // Control Internal
            start_scalar_exponentiator_function <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          exponentiator_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // SCALAR EXPONENTIATOR
  accelerator_scalar_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_exponentiator_function (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_exponentiator_function),
    .READY(ready_scalar_exponentiator_function),

    // DATA
    .DATA_IN (data_in_scalar_exponentiator_function),
    .DATA_OUT(data_out_scalar_exponentiator_function)
  );

endmodule : accelerator_matrix_exponentiator_function
