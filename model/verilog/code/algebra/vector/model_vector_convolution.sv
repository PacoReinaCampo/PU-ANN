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

// Sequence the input and result transfers for vector convolution.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
module model_vector_convolution #(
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

  // Request input samples along the active dimensions.
  output reg DATA_ENABLE,

  // Coordinate outgoing transfers along the active stream dimensions.
  output reg DATA_OUT_ENABLE,

  // Dimension limits and data words for the active streams.
  input      [CONTROL_SIZE-1:0] LENGTH_IN,
  input      [   DATA_SIZE-1:0] DATA_A_IN,
  input      [   DATA_SIZE-1:0] DATA_B_IN,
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
    STATE_ENDER,
    STATE_CLEAN,
    STATE_OPERATION
  } convolution_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  convolution_ctrl_fsm_t convolution_ctrl_fsm_int;

  // Buffer
  // Buffered operands for the vector operation.
  vector_buffer_t vector_a_int;
  vector_buffer_t vector_b_int;

  // Hold packed results while transferring individual output samples.
  vector_buffer_t vector_out_int;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_loop;

  // Track received operand samples until the element operation can start.
  reg data_a_in_convolution_int;
  reg data_b_in_convolution_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN * DATA_B_IN

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      convolution_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      DATA_OUT <= ZERO_DATA;

      // Control Outputs
      READY <= 1'b0;

      DATA_ENABLE     <= 1'b0;
      DATA_OUT_ENABLE <= 1'b0;

      // Control Internal
      data_a_in_convolution_int <= 1'b0;
      data_b_in_convolution_int <= 1'b0;

      index_loop <= ZERO_CONTROL;

    end else begin

      case (convolution_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          READY <= 1'b0;

          DATA_ENABLE <= 1'b0;

          DATA_OUT_ENABLE <= 1'b0;

          if (START == 1'b1) begin
            // Control Outputs
            DATA_ENABLE <= 1'b1;

            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end else begin
            // Control Outputs
            DATA_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if (DATA_A_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_a_int[index_loop] <= DATA_A_IN;

            // Control Internal
            data_a_in_convolution_int <= 1'b1;
          end

          if (DATA_B_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_b_int[index_loop] <= DATA_B_IN;

            // Control Internal
            data_b_in_convolution_int <= 1'b1;
          end

          if (data_a_in_convolution_int == 1'b1 && data_b_in_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_convolution_int <= 1'b0;
            data_b_in_convolution_int <= 1'b0;

            // Data Internal
            vector_out_int <= function_vector_convolution(LENGTH_IN, vector_a_int, vector_b_int);

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_ENDER;
          end

          // Control Outputs
          DATA_ENABLE <= 1'b0;

        end
        STATE_ENDER: begin  // STEP 2

          if (index_loop == LENGTH_IN - ONE_CONTROL) begin
            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN;
          end else begin
            // Control Internal
            index_loop <= index_loop + ONE_CONTROL;

            // Control Outputs
            DATA_ENABLE <= 1'b1;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end

        end
        STATE_CLEAN: begin  // STEP 3

          // Control Outputs
          DATA_ENABLE <= 1'b0;

          DATA_OUT_ENABLE <= 1'b0;

          // FSM Control
          convolution_ctrl_fsm_int <= STATE_OPERATION;

        end
        STATE_OPERATION: begin  // STEP 4

          if (index_loop == LENGTH_IN - ONE_CONTROL) begin
            // Control Outputs
            READY <= 1'b1;

            // Control Internal
            index_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_STARTER;
          end else begin
            // Control Internal
            index_loop <= index_loop + ONE_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN;
          end

          // Data Outputs
          DATA_OUT <= vector_out_int[index_loop];

          // Control Outputs
          DATA_OUT_ENABLE <= 1'b1;

        end
        default: begin
          // FSM Control
          convolution_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule : model_vector_convolution
