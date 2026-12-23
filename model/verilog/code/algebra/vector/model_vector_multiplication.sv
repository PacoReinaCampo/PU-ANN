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

// Sequence the input and result transfers for vector multiplication.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module model_vector_multiplication #(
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
  input DATA_IN_ENABLE,
  input DATA_IN_LENGTH_ENABLE,

  // Request input samples along the active dimensions.
  output reg DATA_ENABLE,
  output reg DATA_LENGTH_ENABLE,

  // Coordinate outgoing transfers along the active stream dimensions.
  output reg DATA_OUT_ENABLE,

  // Dimension limits and data words for the active streams.
  input      [CONTROL_SIZE-1:0] SIZE_IN,
  input      [CONTROL_SIZE-1:0] LENGTH_IN,
  input      [   DATA_SIZE-1:0] DATA_IN,
  output reg [   DATA_SIZE-1:0] DATA_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_INPUT_LENGTH,
    STATE_ENDER,
    STATE_ENDER_LENGTH,
    STATE_CLEAN,
    STATE_OPERATION
  } multiplication_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  multiplication_ctrl_fsm_t multiplication_ctrl_fsm_int;

  // Buffer
  // Collect incoming samples in packed order for the model functions.
  matrix_buffer_t vector_in_int;

  // Hold packed results while transferring individual output samples.
  vector_buffer_t vector_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_loop;
  reg [CONTROL_SIZE-1:0] index_l_loop;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = multiplication(DATA_IN)

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      multiplication_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      DATA_OUT <= ZERO_DATA;

      // Control Outputs
      READY <= 1'b0;

      DATA_ENABLE        <= 1'b0;
      DATA_LENGTH_ENABLE <= 1'b0;

      DATA_OUT_ENABLE <= 1'b0;

      // Control Internal
      index_loop   <= ZERO_CONTROL;
      index_l_loop <= ZERO_CONTROL;

    end else begin

      case (multiplication_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          READY <= 1'b0;

          DATA_OUT_ENABLE <= 1'b0;

          if (START == 1'b1) begin
            // Control Outputs
            DATA_ENABLE        <= 1'b1;
            DATA_LENGTH_ENABLE <= 1'b1;

            // Control Internal
            index_loop   <= ZERO_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            // FSM Control
            multiplication_ctrl_fsm_int <= STATE_INPUT;
          end else begin
            // Control Outputs
            DATA_ENABLE        <= 1'b0;
            DATA_LENGTH_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if ((DATA_IN_ENABLE == 1'b1) && (DATA_IN_LENGTH_ENABLE == 1'b1)) begin
            // Data Inputs
            vector_in_int[matrix_index(int'(index_loop), int'(index_l_loop))] <= DATA_IN;

            // FSM Control
            if (index_l_loop == LENGTH_IN - ONE_CONTROL) begin
              multiplication_ctrl_fsm_int <= STATE_ENDER;
            end else begin
              multiplication_ctrl_fsm_int <= STATE_ENDER_LENGTH;
            end
          end

          // Control Outputs
          DATA_ENABLE        <= 1'b0;
          DATA_LENGTH_ENABLE <= 1'b0;

        end
        STATE_INPUT_LENGTH: begin  // STEP 2

          if (DATA_IN_LENGTH_ENABLE == 1'b1) begin
            // Data Inputs
            vector_in_int[matrix_index(int'(index_loop), int'(index_l_loop))] <= DATA_IN;

            // FSM Control
            if (index_l_loop == LENGTH_IN - ONE_CONTROL) begin
              multiplication_ctrl_fsm_int <= STATE_ENDER;
            end else begin
              multiplication_ctrl_fsm_int <= STATE_ENDER_LENGTH;
            end
          end

          // Control Outputs
          DATA_ENABLE        <= 1'b0;
          DATA_LENGTH_ENABLE <= 1'b0;

        end
        STATE_ENDER: begin  // STEP 3

          if ((index_loop == SIZE_IN - ONE_CONTROL) && (index_l_loop == LENGTH_IN - ONE_CONTROL)) begin
            // Control Internal
            index_loop   <= ZERO_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            // Data Internal
            vector_out_int <= function_vector_multiplication(SIZE_IN, LENGTH_IN, vector_in_int);

            // FSM Control
            multiplication_ctrl_fsm_int <= STATE_CLEAN;
          end else if ((index_loop < SIZE_IN - ONE_CONTROL) && (index_l_loop == LENGTH_IN - ONE_CONTROL)) begin
            // Control Outputs
            DATA_ENABLE        <= 1'b1;
            DATA_LENGTH_ENABLE <= 1'b1;

            // Control Internal
            index_loop   <= index_loop + ONE_CONTROL;
            index_l_loop <= ZERO_CONTROL;

            // FSM Control
            multiplication_ctrl_fsm_int <= STATE_INPUT;
          end

        end
        STATE_ENDER_LENGTH: begin  // STEP 4

          if (index_l_loop < LENGTH_IN - ONE_CONTROL) begin
            // Control Outputs
            DATA_LENGTH_ENABLE <= 1'b1;

            // Control Internal
            index_l_loop <= index_l_loop + ONE_CONTROL;

            // FSM Control
            multiplication_ctrl_fsm_int <= STATE_INPUT_LENGTH;
          end

        end
        STATE_CLEAN: begin  // STEP 5

          // Control Outputs
          DATA_ENABLE        <= 1'b0;
          DATA_LENGTH_ENABLE <= 1'b0;

          DATA_OUT_ENABLE <= 1'b0;

          // FSM Control
          multiplication_ctrl_fsm_int <= STATE_OPERATION;

        end
        STATE_OPERATION: begin  // STEP 7

          if ((index_loop == SIZE_IN - ONE_CONTROL)) begin
            // Data Outputs
            DATA_OUT <= vector_out_int[index_loop];

            // Control Outputs
            READY <= 1'b1;

            DATA_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            multiplication_ctrl_fsm_int <= STATE_STARTER;
          end else if ((index_loop < SIZE_IN - ONE_CONTROL)) begin
            // Data Outputs
            DATA_OUT <= vector_out_int[index_loop];

            // Control Outputs
            DATA_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_loop <= index_loop + ONE_CONTROL;

            // FSM Control
            multiplication_ctrl_fsm_int <= STATE_CLEAN;
          end

        end
        default: begin
          // FSM Control
          multiplication_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule : model_vector_multiplication
