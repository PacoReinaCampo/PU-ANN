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

// Perform integer multiplication on tensor operands.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module accelerator_tensor_integer_multiplier #(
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

  // Coordinate outgoing transfers along the active stream dimensions.
  output reg DATA_OUT_I_ENABLE,
  output reg DATA_OUT_J_ENABLE,
  output reg DATA_OUT_K_ENABLE,

  // Dimension limits and data words for the active streams.
  input [CONTROL_SIZE-1:0] SIZE_I_IN,
  input [CONTROL_SIZE-1:0] SIZE_J_IN,
  input [CONTROL_SIZE-1:0] SIZE_K_IN,
  input [   DATA_SIZE-1:0] DATA_A_IN,
  input [   DATA_SIZE-1:0] DATA_B_IN,

  // Result word and overflow indicator.
  output reg [DATA_SIZE-1:0] DATA_OUT,
  output reg [DATA_SIZE-1:0] OVERFLOW_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // State encoding for the multiplier sequencer.
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT_I,
    STATE_INPUT_J,
    STATE_INPUT_K,
    STATE_ENDER_I,
    STATE_ENDER_J,
    STATE_ENDER_K
  } multiplier_ctrl_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  multiplier_ctrl_fsm_t multiplier_ctrl_fsm_int;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_j_loop;
  reg [CONTROL_SIZE-1:0] index_k_loop;

  // Track received operand samples until the element operation can start.
  reg data_a_in_i_integer_multiplier_int;
  reg data_a_in_j_integer_multiplier_int;
  reg data_a_in_k_integer_multiplier_int;
  reg data_b_in_i_integer_multiplier_int;
  reg data_b_in_j_integer_multiplier_int;
  reg data_b_in_k_integer_multiplier_int;

  // SCALAR MULTIPLIER
  // Launch an element operation on the integer multiplier.
  reg  start_scalar_integer_multiplier;
  // Completion from the integer multiplier.
  wire ready_scalar_integer_multiplier;

  // Operand storage for the integer multiplier.
  reg [DATA_SIZE-1:0] data_a_in_scalar_integer_multiplier;
  reg [DATA_SIZE-1:0] data_b_in_scalar_integer_multiplier;

  // Result from the integer multiplier with overflow status.
  wire [DATA_SIZE-1:0] data_out_scalar_integer_multiplier;
  wire [DATA_SIZE-1:0] overflow_out_scalar_integer_multiplier;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // DATA_OUT = DATA_A_IN · DATA_B_IN

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      multiplier_ctrl_fsm_int <= STATE_STARTER;

      // Data Outputs
      DATA_OUT     <= ZERO_DATA;
      OVERFLOW_OUT <= ZERO_DATA;

      // Control Outputs
      READY <= 1'b0;

      DATA_OUT_I_ENABLE <= 1'b0;
      DATA_OUT_J_ENABLE <= 1'b0;
      DATA_OUT_K_ENABLE <= 1'b0;

      // Control Internal
      start_scalar_integer_multiplier <= 1'b0;

      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;
      index_k_loop <= ZERO_CONTROL;

      data_a_in_i_integer_multiplier_int <= 1'b0;
      data_a_in_j_integer_multiplier_int <= 1'b0;
      data_a_in_k_integer_multiplier_int <= 1'b0;
      data_b_in_i_integer_multiplier_int <= 1'b0;
      data_b_in_j_integer_multiplier_int <= 1'b0;
      data_b_in_k_integer_multiplier_int <= 1'b0;

      // Data Internal
      data_a_in_scalar_integer_multiplier <= ZERO_DATA;
      data_b_in_scalar_integer_multiplier <= ZERO_DATA;

    end else begin
      case (multiplier_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          READY <= 1'b0;

          if (START == 1'b1) begin
            // Control Outputs
            DATA_OUT_I_ENABLE <= 1'b1;
            DATA_OUT_J_ENABLE <= 1'b1;
            DATA_OUT_K_ENABLE <= 1'b1;

            // Assignations
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;
            index_k_loop <= ZERO_CONTROL;

            // FSM Control
            multiplier_ctrl_fsm_int <= STATE_INPUT_I;
          end else begin
            // Control Outputs
            DATA_OUT_I_ENABLE <= 1'b0;
            DATA_OUT_J_ENABLE <= 1'b0;
            DATA_OUT_K_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_I: begin  // STEP 1

          if ((DATA_A_IN_I_ENABLE == 1'b1) && (DATA_A_IN_J_ENABLE == 1'b1) && (DATA_A_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            data_a_in_scalar_integer_multiplier <= DATA_A_IN;

            // Control Internal
            data_a_in_i_integer_multiplier_int <= 1'b1;
            data_a_in_j_integer_multiplier_int <= 1'b1;
            data_a_in_k_integer_multiplier_int <= 1'b1;
          end

          if ((DATA_B_IN_I_ENABLE == 1'b1) && (DATA_B_IN_J_ENABLE == 1'b1) && (DATA_B_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            data_b_in_scalar_integer_multiplier <= DATA_B_IN;

            // Control Internal
            data_b_in_i_integer_multiplier_int <= 1'b1;
            data_b_in_j_integer_multiplier_int <= 1'b1;
            data_b_in_k_integer_multiplier_int <= 1'b1;
          end

          // Control Outputs
          DATA_OUT_I_ENABLE <= 1'b0;
          DATA_OUT_J_ENABLE <= 1'b0;
          DATA_OUT_K_ENABLE <= 1'b0;

          if (data_a_in_i_integer_multiplier_int == 1'b1 && data_a_in_j_integer_multiplier_int == 1'b1 &&
              data_a_in_k_integer_multiplier_int == 1'b1 && data_b_in_i_integer_multiplier_int == 1'b1 &&
              data_b_in_j_integer_multiplier_int == 1'b1 && data_b_in_k_integer_multiplier_int == 1'b1) begin
            // Control Internal
            start_scalar_integer_multiplier <= 1'b1;

            data_a_in_i_integer_multiplier_int <= 1'b0;
            data_a_in_j_integer_multiplier_int <= 1'b0;
            data_a_in_k_integer_multiplier_int <= 1'b0;
            data_b_in_i_integer_multiplier_int <= 1'b0;
            data_b_in_j_integer_multiplier_int <= 1'b0;
            data_b_in_k_integer_multiplier_int <= 1'b0;

            // FSM Control
            if ((index_j_loop == SIZE_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_K_IN - ONE_CONTROL)) begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == SIZE_K_IN - ONE_CONTROL) begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_INPUT_J: begin  // STEP 2

          if ((DATA_A_IN_J_ENABLE == 1'b1) && (DATA_A_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            data_a_in_scalar_integer_multiplier <= DATA_A_IN;

            // Control Internal
            data_a_in_j_integer_multiplier_int <= 1'b1;
            data_a_in_k_integer_multiplier_int <= 1'b1;
          end

          if ((DATA_B_IN_J_ENABLE == 1'b1) && (DATA_B_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            data_b_in_scalar_integer_multiplier <= DATA_B_IN;

            // Control Internal
            data_b_in_j_integer_multiplier_int <= 1'b1;
            data_b_in_k_integer_multiplier_int <= 1'b1;
          end

          // Control Outputs
          DATA_OUT_J_ENABLE <= 1'b0;
          DATA_OUT_K_ENABLE <= 1'b0;

          if (data_a_in_j_integer_multiplier_int == 1'b1 && data_a_in_k_integer_multiplier_int == 1'b1 &&
              data_b_in_j_integer_multiplier_int == 1'b1 && data_b_in_k_integer_multiplier_int == 1'b1) begin
            // Control Internal
            start_scalar_integer_multiplier <= 1'b1;

            data_a_in_j_integer_multiplier_int <= 1'b0;
            data_a_in_k_integer_multiplier_int <= 1'b0;
            data_b_in_j_integer_multiplier_int <= 1'b0;
            data_b_in_k_integer_multiplier_int <= 1'b0;

            // FSM Control
            if ((index_j_loop == SIZE_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_K_IN - ONE_CONTROL)) begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == SIZE_K_IN - ONE_CONTROL) begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_INPUT_K: begin  // STEP 3

          if (DATA_A_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            data_a_in_scalar_integer_multiplier <= DATA_A_IN;

            // Control Internal
            data_a_in_k_integer_multiplier_int <= 1'b1;
          end

          if (DATA_B_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            data_b_in_scalar_integer_multiplier <= DATA_B_IN;

            // Control Internal
            data_b_in_k_integer_multiplier_int <= 1'b1;
          end

          // Control Outputs
          DATA_OUT_K_ENABLE <= 1'b0;

          if (data_a_in_k_integer_multiplier_int == 1'b1 && data_b_in_k_integer_multiplier_int == 1'b1) begin
            // Control Internal
            start_scalar_integer_multiplier <= 1'b1;

            data_a_in_k_integer_multiplier_int <= 1'b0;
            data_b_in_k_integer_multiplier_int <= 1'b0;

            // FSM Control
            if ((index_j_loop == SIZE_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_K_IN - ONE_CONTROL)) begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_I;
            end else if (index_k_loop == SIZE_K_IN - ONE_CONTROL) begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_J;
            end else begin
              multiplier_ctrl_fsm_int <= STATE_ENDER_K;
            end
          end

        end
        STATE_ENDER_I: begin  // STEP 4

          if (ready_scalar_integer_multiplier == 1'b1) begin
            if ((index_i_loop == SIZE_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_J_IN - ONE_CONTROL) &&
                (index_k_loop == SIZE_K_IN - ONE_CONTROL)) begin
              // Data Outputs
              DATA_OUT     <= data_out_scalar_integer_multiplier;
              OVERFLOW_OUT <= overflow_out_scalar_integer_multiplier;

              // Control Outputs
              DATA_OUT_I_ENABLE <= 1'b1;
              DATA_OUT_J_ENABLE <= 1'b1;
              DATA_OUT_K_ENABLE <= 1'b1;

              READY <= 1'b1;

              // Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;
              index_k_loop <= ZERO_CONTROL;

              // FSM Control
              multiplier_ctrl_fsm_int <= STATE_STARTER;
            end else if ((index_i_loop < SIZE_I_IN - ONE_CONTROL) && (index_j_loop == SIZE_J_IN - ONE_CONTROL) &&
                         (index_k_loop == SIZE_K_IN - ONE_CONTROL)) begin
              // Data Outputs
              DATA_OUT     <= data_out_scalar_integer_multiplier;
              OVERFLOW_OUT <= overflow_out_scalar_integer_multiplier;

              // Control Outputs
              DATA_OUT_I_ENABLE <= 1'b1;
              DATA_OUT_J_ENABLE <= 1'b1;
              DATA_OUT_K_ENABLE <= 1'b1;

              // Control Internal
              index_i_loop <= index_i_loop + ONE_CONTROL;
              index_j_loop <= ZERO_CONTROL;
              index_k_loop <= ZERO_CONTROL;

              // FSM Control
              multiplier_ctrl_fsm_int <= STATE_INPUT_I;
            end
          end else begin
            // Control Internal
            start_scalar_integer_multiplier <= 1'b0;
          end

        end
        STATE_ENDER_J: begin  // STEP 5

          if (ready_scalar_integer_multiplier == 1'b1) begin
            if ((index_j_loop < SIZE_J_IN - ONE_CONTROL) && (index_k_loop == SIZE_K_IN - ONE_CONTROL)) begin
              // Data Outputs
              DATA_OUT     <= data_out_scalar_integer_multiplier;
              OVERFLOW_OUT <= overflow_out_scalar_integer_multiplier;

              // Control Outputs
              DATA_OUT_J_ENABLE <= 1'b1;
              DATA_OUT_K_ENABLE <= 1'b1;

              // Control Internal
              index_j_loop <= index_j_loop + ONE_CONTROL;
              index_k_loop <= ZERO_CONTROL;

              // FSM Control
              multiplier_ctrl_fsm_int <= STATE_INPUT_J;
            end
          end else begin
            // Control Internal
            start_scalar_integer_multiplier <= 1'b0;
          end

        end
        STATE_ENDER_K: begin  // STEP 6

          if (ready_scalar_integer_multiplier == 1'b1) begin
            if (index_k_loop < SIZE_K_IN - ONE_CONTROL) begin
              // Data Outputs
              DATA_OUT     <= data_out_scalar_integer_multiplier;
              OVERFLOW_OUT <= overflow_out_scalar_integer_multiplier;

              // Control Outputs
              DATA_OUT_K_ENABLE <= 1'b1;

              // Control Internal
              index_k_loop <= index_k_loop + ONE_CONTROL;

              // FSM Control
              multiplier_ctrl_fsm_int <= STATE_INPUT_K;
            end
          end else begin
            // Control Internal
            start_scalar_integer_multiplier <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          multiplier_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

  // SCALAR MULTIPLIER
  accelerator_scalar_integer_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_integer_multiplier (
    // GLOBAL
    .CLK(CLK),
    .RST(RST),

    // CONTROL
    .START(start_scalar_integer_multiplier),
    .READY(ready_scalar_integer_multiplier),

    // DATA
    .DATA_A_IN(data_a_in_scalar_integer_multiplier),
    .DATA_B_IN(data_b_in_scalar_integer_multiplier),

    .DATA_OUT    (data_out_scalar_integer_multiplier),
    .OVERFLOW_OUT(overflow_out_scalar_integer_multiplier)
  );

endmodule : accelerator_tensor_integer_multiplier
