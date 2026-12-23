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

// Sequence the input and result transfers for tensor convolution.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module model_tensor_convolution #(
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
  input DATA_A_IN_I_ENABLE,
  input DATA_A_IN_J_ENABLE,
  input DATA_A_IN_K_ENABLE,
  input DATA_B_IN_I_ENABLE,
  input DATA_B_IN_J_ENABLE,
  input DATA_B_IN_K_ENABLE,

  // Request input samples along the active dimensions.
  output reg DATA_I_ENABLE,
  output reg DATA_J_ENABLE,
  output reg DATA_K_ENABLE,

  // Coordinate outgoing transfers along the active stream dimensions.
  output reg DATA_OUT_I_ENABLE,
  output reg DATA_OUT_J_ENABLE,
  output reg DATA_OUT_K_ENABLE,

  // Extent of each active dimension.
  input [CONTROL_SIZE-1:0] SIZE_A_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_A_J_IN,
  input [CONTROL_SIZE-1:0] SIZE_A_K_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_J_IN,
  input [CONTROL_SIZE-1:0] SIZE_B_K_IN,

  // Input operands and corresponding result word.
  input      [DATA_SIZE-1:0] DATA_A_IN,
  input      [DATA_SIZE-1:0] DATA_B_IN,
  output reg [DATA_SIZE-1:0] DATA_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [3:0] {
    STATE_STARTER,
    STATE_INPUT_I,
    STATE_INPUT_J,
    STATE_INPUT_K,
    STATE_ENDER_I,
    STATE_ENDER_J,
    STATE_ENDER_K,
    STATE_CLEAN_I,
    STATE_CLEAN_J,
    STATE_CLEAN_K,
    STATE_OPERATION_I,
    STATE_OPERATION_J,
    STATE_OPERATION_K
  } convolution_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  convolution_ctrl_fsm_t convolution_ctrl_fsm_int;

  // Buffer
  // Buffered operands for the tensor operation.
  tensor_buffer_t tensor_a_int;
  tensor_buffer_t tensor_b_int;

  // Hold packed results while transferring individual output samples.
  tensor_buffer_t tensor_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;
  reg [CONTROL_SIZE-1:0] index_k_loop;
  reg [CONTROL_SIZE-1:0] index_m_loop;

  // Track received operand samples until the element operation can start.
  reg data_a_in_i_convolution_int;
  reg data_a_in_j_convolution_int;
  reg data_a_in_k_convolution_int;
  reg data_b_in_i_convolution_int;
  reg data_b_in_j_convolution_int;
  reg data_b_in_k_convolution_int;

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

      DATA_I_ENABLE <= 1'b0;
      DATA_J_ENABLE <= 1'b0;
      DATA_K_ENABLE <= 1'b0;

      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;
      DATA_OUT_K_ENABLE <= 1'b0;

      // Control Internal
      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_k_loop <= ZERO_CONTROL;
      index_m_loop <= ZERO_CONTROL;

      data_a_in_i_convolution_int <= 1'b0;
      data_a_in_j_convolution_int <= 1'b0;
      data_a_in_k_convolution_int <= 1'b0;
      data_b_in_i_convolution_int <= 1'b0;
      data_b_in_j_convolution_int <= 1'b0;
      data_b_in_k_convolution_int <= 1'b0;

    end else begin

      case (convolution_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          DATA_OUT_I_ENABLE <= 1'b0;
          DATA_OUT_J_ENABLE <= 1'b0;
          DATA_OUT_K_ENABLE <= 1'b0;

          if (START == 1'b1) begin
            if ((SIZE_A_I_IN == SIZE_B_I_IN) && (SIZE_A_K_IN == SIZE_B_J_IN)) begin
              // Control Outputs
              DATA_I_ENABLE <= 1'b1;
              DATA_J_ENABLE <= 1'b1;
              DATA_K_ENABLE <= 1'b1;

              // Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;
              index_k_loop <= ZERO_CONTROL;
              index_m_loop <= ZERO_CONTROL;

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_INPUT_I;
            end else begin
              // Control Outputs
              READY <= 1'b1;
            end
          end else begin
            // Control Outputs
            READY <= 1'b0;

            DATA_I_ENABLE <= 1'b0;
            DATA_J_ENABLE <= 1'b0;
            DATA_K_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_I: begin  // STEP 1

          if ((DATA_A_IN_I_ENABLE == 1'b1) && (DATA_A_IN_J_ENABLE == 1'b1) && (DATA_A_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_a_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))] <= DATA_A_IN;

            // Control Internal
            data_a_in_i_convolution_int <= 1'b1;
            data_a_in_j_convolution_int <= 1'b1;
            data_a_in_k_convolution_int <= 1'b1;
          end

          if ((DATA_B_IN_I_ENABLE == 1'b1) && (DATA_B_IN_J_ENABLE == 1'b1) && (DATA_B_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_b_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))] <= DATA_B_IN;

            // Control Internal
            data_b_in_i_convolution_int <= 1'b1;
            data_b_in_j_convolution_int <= 1'b1;
            data_b_in_k_convolution_int <= 1'b1;
          end

          // Control Outputs
          DATA_I_ENABLE <= 1'b0;
          DATA_J_ENABLE <= 1'b0;
          DATA_K_ENABLE <= 1'b0;

          if (data_a_in_i_convolution_int == 1'b1 && data_a_in_j_convolution_int == 1'b1 &&
              data_a_in_k_convolution_int == 1'b1 && data_b_in_i_convolution_int == 1'b1 &&
              data_b_in_j_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_i_convolution_int <= 1'b0;
            data_a_in_j_convolution_int <= 1'b0;
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_i_convolution_int <= 1'b0;
            data_b_in_j_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            if (index_j_loop == SIZE_A_J_IN - ONE_CONTROL && index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              convolution_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_INPUT_J: begin  // STEP 2

          if ((DATA_A_IN_J_ENABLE == 1'b1) && (DATA_A_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_a_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))] <= DATA_A_IN;

            // Control Internal
            data_a_in_j_convolution_int <= 1'b1;
            data_a_in_k_convolution_int <= 1'b1;
          end

          if ((DATA_B_IN_J_ENABLE == 1'b1) && (DATA_B_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_b_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))] <= DATA_B_IN;

            // Control Internal
            data_b_in_j_convolution_int <= 1'b1;
            data_b_in_k_convolution_int <= 1'b1;
          end

          // Control Outputs
          DATA_J_ENABLE <= 1'b0;
          DATA_K_ENABLE <= 1'b0;

          if (data_a_in_j_convolution_int == 1'b1 && data_a_in_k_convolution_int == 1'b1 &&
              data_b_in_j_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_j_convolution_int <= 1'b0;
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_j_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            if (index_j_loop == SIZE_A_J_IN - ONE_CONTROL && index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              convolution_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_INPUT_K: begin  // STEP 3

          if (DATA_A_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_a_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))] <= DATA_A_IN;

            // Control Internal
            data_a_in_k_convolution_int <= 1'b1;
          end

          if (DATA_B_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_b_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))] <= DATA_B_IN;

            // Control Internal
            data_b_in_k_convolution_int <= 1'b1;
          end

          // Control Outputs
          DATA_K_ENABLE <= 1'b0;

          if (data_a_in_k_convolution_int == 1'b1 && data_b_in_k_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_k_convolution_int <= 1'b0;
            data_b_in_k_convolution_int <= 1'b0;

            // FSM Control
            if (index_j_loop == SIZE_A_J_IN - ONE_CONTROL && index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              convolution_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_ENDER_I: begin  // STEP 4

          if ((index_i_loop == SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) &&
              (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // Data Internal
            tensor_out_int <= function_tensor_convolution(
              SIZE_A_I_IN, SIZE_A_J_IN, SIZE_A_K_IN, SIZE_B_I_IN, SIZE_B_J_IN, SIZE_B_K_IN, tensor_a_int, tensor_b_int
            );

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN_I;
          end else if ((index_i_loop < SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) &&
                       (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            // Control Outputs
            DATA_I_ENABLE <= 1'b1;
            DATA_J_ENABLE <= 1'b1;
            DATA_K_ENABLE <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_I;
          end

        end
        STATE_ENDER_J: begin  // STEP 5

          if ((index_j_loop < SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            // Control Outputs
            DATA_J_ENABLE <= 1'b1;
            DATA_K_ENABLE <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_J;
          end

        end
        STATE_ENDER_K: begin  // STEP 6

          if (index_k_loop < SIZE_B_K_IN - ONE_CONTROL) begin
            // Control Outputs
            DATA_K_ENABLE <= 1'b1;

            // Control Internal
            index_k_loop <= index_k_loop + ONE_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_K;
          end

        end
        STATE_CLEAN_I: begin  // STEP 7

          // Control Outputs
          DATA_I_ENABLE <= 1'b0;
          DATA_J_ENABLE <= 1'b0;
          DATA_K_ENABLE <= 1'b0;

          DATA_OUT_I_ENABLE <= 1'b0;
          DATA_OUT_J_ENABLE <= 1'b0;
          DATA_OUT_K_ENABLE <= 1'b0;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_I;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_K;
          end

        end
        STATE_CLEAN_J: begin  // STEP 8

          // Control Outputs
          DATA_J_ENABLE <= 1'b0;
          DATA_K_ENABLE <= 1'b0;

          DATA_OUT_J_ENABLE <= 1'b0;
          DATA_OUT_K_ENABLE <= 1'b0;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_I;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_K;
          end

        end
        STATE_CLEAN_K: begin  // STEP 9

          // Control Outputs
          DATA_K_ENABLE <= 1'b0;

          DATA_OUT_K_ENABLE <= 1'b0;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_I;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_OPERATION_K;
          end

        end
        STATE_OPERATION_I: begin  // STEP 10

          if ((index_i_loop == SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) &&
              (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            // Data Outputs
            DATA_OUT <= tensor_out_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))];

            // Control Outputs
            DATA_OUT_I_ENABLE <= 1'b1;
            DATA_OUT_J_ENABLE <= 1'b1;
            DATA_OUT_K_ENABLE <= 1'b1;

            READY <= 1'b1;

            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
            index_m_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_STARTER;
          end else if ((index_i_loop < SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) &&
                       (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            // Data Outputs
            DATA_OUT <= tensor_out_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))];

            // Control Outputs
            DATA_OUT_I_ENABLE <= 1'b1;
            DATA_OUT_J_ENABLE <= 1'b1;
            DATA_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;
            index_m_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN_I;
          end

        end
        STATE_OPERATION_J: begin  // STEP 11

          if ((index_j_loop < SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            // Data Outputs
            DATA_OUT <= tensor_out_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))];

            // Control Outputs
            DATA_OUT_J_ENABLE <= 1'b1;
            DATA_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_j_loop <= index_j_loop + ONE_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN_J;
          end

        end
        STATE_OPERATION_K: begin  // STEP 12

          if (index_k_loop < SIZE_B_K_IN - ONE_CONTROL) begin
            // Data Outputs
            DATA_OUT <= tensor_out_int[tensor_index(int'(index_i_loop), int'(index_j_loop), int'(index_k_loop))];

            // Control Outputs
            DATA_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_k_loop <= index_k_loop + ONE_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN_K;
          end

        end
        default: begin
          // FSM Control
          convolution_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

endmodule : model_tensor_convolution
