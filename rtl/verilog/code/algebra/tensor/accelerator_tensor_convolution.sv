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
module accelerator_tensor_convolution #(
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

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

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
    STATE_SCALAR_MULTIPLIER_I,
    STATE_SCALAR_MULTIPLIER_J,
    STATE_SCALAR_MULTIPLIER_K,
    STATE_SCALAR_ADDER_I,
    STATE_SCALAR_ADDER_J,
    STATE_SCALAR_ADDER_K
  } convolution_ctrl_fsm_t;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  convolution_ctrl_fsm_t convolution_ctrl_fsm_int;

  // Buffer
  // Buffered operands for the tensor operation.
  tensor_buffer_t tensor_a_int;
  tensor_buffer_t tensor_b_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;
  reg [CONTROL_SIZE-1:0] index_k_loop;
  reg [CONTROL_SIZE-1:0] index_m_loop;
  reg [CONTROL_SIZE-1:0] index_n_loop;
  reg [CONTROL_SIZE-1:0] index_p_loop;

  // Track received operand samples until the element operation can start.
  reg data_a_in_i_convolution_int;
  reg data_a_in_j_convolution_int;
  reg data_a_in_k_convolution_int;
  reg data_b_in_i_convolution_int;
  reg data_b_in_j_convolution_int;
  reg data_b_in_k_convolution_int;

  // SCALAR ADDER
  // Launch an element operation on the floating-point adder.
  reg  start_scalar_float_adder;
  // Completion from the floating-point adder.
  wire ready_scalar_float_adder;

  // Retain the add or subtract selection for the current element.
  reg operation_scalar_float_adder;

  // Operand storage for the floating-point adder.
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_adder;

  // Result from the floating-point adder with overflow status.
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;
  wire                 overflow_out_scalar_float_adder;

  // SCALAR MULTIPLIER
  // Launch an element operation on the floating-point multiplier.
  reg  start_scalar_float_multiplier;
  // Completion from the floating-point multiplier.
  wire ready_scalar_float_multiplier;

  // Operand storage for the floating-point multiplier.
  reg [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;

  // Result from the floating-point multiplier with overflow status.
  wire [DATA_SIZE-1:0] data_out_scalar_float_multiplier;
  wire                 overflow_out_scalar_float_multiplier;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN · DATA_B_IN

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
      start_scalar_float_adder      <= 1'b0;
      start_scalar_float_multiplier <= 1'b0;

      operation_scalar_float_adder <= 1'b0;

      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_k_loop <= ZERO_CONTROL;
      index_m_loop <= ZERO_CONTROL;
      index_n_loop <= ZERO_CONTROL;
      index_p_loop <= ZERO_CONTROL;

      data_a_in_i_convolution_int <= 1'b0;
      data_a_in_j_convolution_int <= 1'b0;
      data_a_in_k_convolution_int <= 1'b0;
      data_b_in_i_convolution_int <= 1'b0;
      data_b_in_j_convolution_int <= 1'b0;
      data_b_in_k_convolution_int <= 1'b0;

      // Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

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
              index_n_loop <= ZERO_CONTROL;
              index_p_loop <= ZERO_CONTROL;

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
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_A_IN;

            // Control Internal
            data_a_in_i_convolution_int <= 1'b1;
            data_a_in_j_convolution_int <= 1'b1;
            data_a_in_k_convolution_int <= 1'b1;
          end

          if ((DATA_B_IN_I_ENABLE == 1'b1) && (DATA_B_IN_J_ENABLE == 1'b1) && (DATA_B_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_B_IN;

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
            convolution_ctrl_fsm_int <= STATE_ENDER_K;
          end

        end
        STATE_INPUT_J: begin  // STEP 2

          if ((DATA_A_IN_J_ENABLE == 1'b1) && (DATA_A_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_A_IN;

            // Control Internal
            data_a_in_j_convolution_int <= 1'b1;
            data_a_in_k_convolution_int <= 1'b1;
          end

          if ((DATA_B_IN_J_ENABLE == 1'b1) && (DATA_B_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_B_IN;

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
            if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
              convolution_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              convolution_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_INPUT_K: begin  // STEP 3

          if (DATA_A_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_A_IN;

            // Control Internal
            data_a_in_k_convolution_int <= 1'b1;
          end

          if (DATA_B_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)] <= DATA_B_IN;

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
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN_I;
          end else if ((index_i_loop < SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) &&
                       (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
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
            DATA_K_ENABLE <= 1'b1;

            // Control Internal
            index_k_loop <= index_k_loop + ONE_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT_K;
          end

        end
        STATE_CLEAN_I: begin  // STEP 7

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_m_loop, index_n_loop, index_p_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(
            index_i_loop-index_m_loop, index_j_loop-index_n_loop, index_k_loop-index_p_loop
          )];

          // Control Outputs
          DATA_I_ENABLE <= 1'b0;
          DATA_J_ENABLE <= 1'b0;
          DATA_K_ENABLE <= 1'b0;

          DATA_OUT_I_ENABLE <= 1'b0;
          DATA_OUT_J_ENABLE <= 1'b0;
          DATA_OUT_K_ENABLE <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end

        end
        STATE_CLEAN_J: begin  // STEP 8

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_m_loop, index_n_loop, index_p_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(
            index_i_loop-index_m_loop, index_j_loop-index_n_loop, index_k_loop-index_p_loop
          )];

          // Control Outputs
          DATA_J_ENABLE <= 1'b0;
          DATA_K_ENABLE <= 1'b0;

          DATA_OUT_J_ENABLE <= 1'b0;
          DATA_OUT_K_ENABLE <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end

        end
        STATE_CLEAN_K: begin  // STEP 9

          // Data Inputs
          data_a_in_scalar_float_multiplier <= tensor_a_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];
          data_b_in_scalar_float_multiplier <= tensor_b_int[tensor_index(index_i_loop, index_j_loop, index_k_loop)];

          // Control Outputs
          DATA_K_ENABLE <= 1'b0;

          DATA_OUT_K_ENABLE <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          if ((index_j_loop == SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_I;
          end else if (index_k_loop == SIZE_B_K_IN - ONE_CONTROL) begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_J;
          end else begin
            convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER_K;
          end

        end
        STATE_SCALAR_MULTIPLIER_I: begin  // STEP 10

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_m_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_I;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_MULTIPLIER_J: begin  // STEP 11

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_n_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_J;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_MULTIPLIER_K: begin  // STEP 12

          if (ready_scalar_float_multiplier == 1'b1) begin
            // Control Internal
            start_scalar_float_adder <= 1'b1;

            operation_scalar_float_adder <= 1'b0;

            // Data Internal
            data_a_in_scalar_float_adder <= data_out_scalar_float_multiplier;

            if (index_p_loop == ZERO_CONTROL) begin
              data_b_in_scalar_float_adder <= ZERO_DATA;
            end else begin
              data_b_in_scalar_float_adder <= data_out_scalar_float_adder;
            end

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER_K;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_I: begin  // STEP 13

          if (ready_scalar_float_adder == 1'b1) begin
            if ((index_i_loop == SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) &&
                (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                DATA_OUT <= data_out_scalar_float_adder;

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
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= STATE_CLEAN_I;
              end
            end else if ((index_i_loop < SIZE_A_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_A_J_IN - ONE_CONTROL) &&
                         (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                DATA_OUT <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_I_ENABLE <= 1'b1;
                DATA_OUT_J_ENABLE <= 1'b1;
                DATA_OUT_K_ENABLE <= 1'b1;

                // Control Internal
                index_i_loop <= index_i_loop + ONE_CONTROL;
                index_j_loop <= ZERO_CONTROL;
                index_k_loop <= ZERO_CONTROL;
                index_m_loop <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_I;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_J: begin  // STEP 14

          if (ready_scalar_float_adder == 1'b1) begin
            if ((index_j_loop < SIZE_A_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_B_K_IN - ONE_CONTROL)) begin
              if (index_n_loop == index_j_loop) begin
                // Data Outputs
                DATA_OUT <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_J_ENABLE <= 1'b1;
                DATA_OUT_K_ENABLE <= 1'b1;

                // Control Internal
                index_j_loop <= index_j_loop + ONE_CONTROL;
                index_k_loop <= ZERO_CONTROL;
                index_n_loop <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_n_loop <= index_n_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_J;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER_K: begin  // STEP 15

          if (ready_scalar_float_adder == 1'b1) begin
            if (index_k_loop < SIZE_B_K_IN - ONE_CONTROL) begin
              if (index_p_loop == index_k_loop) begin
                // Data Outputs
                DATA_OUT <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_K_ENABLE <= 1'b1;

                // Control Internal
                index_k_loop <= index_k_loop + ONE_CONTROL;
                index_p_loop <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_p_loop <= index_p_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN_K;
            end
          end else begin
            // Control Internal
            start_scalar_float_adder <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          convolution_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // SCALAR ADDER
  accelerator_scalar_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_float_adder (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_adder),
    .READY(ready_scalar_float_adder),

    .OPERATION(operation_scalar_float_adder),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_adder),
    .DATA_B_IN(data_b_in_scalar_float_adder),

    .DATA_OUT    (data_out_scalar_float_adder),
    .OVERFLOW_OUT(overflow_out_scalar_float_adder)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_float_multiplier (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_float_multiplier),
    .READY(ready_scalar_float_multiplier),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_multiplier),
    .DATA_B_IN(data_b_in_scalar_float_multiplier),

    .DATA_OUT    (data_out_scalar_float_multiplier),
    .OVERFLOW_OUT(overflow_out_scalar_float_multiplier)
  );

endmodule : accelerator_tensor_convolution
