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
module accelerator_vector_multiplication #(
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
  input DATA_IN_LENGTH_ENABLE,
  input DATA_IN_ENABLE,

  // Request input samples along the active dimensions.
  output reg DATA_LENGTH_ENABLE,
  output reg DATA_ENABLE,

  // Coordinate outgoing transfers along the active stream dimensions.
  output reg DATA_OUT_ENABLE,

  // Dimension limits and data words for the active streams.
  input      [CONTROL_SIZE-1:0] SIZE_IN,
  input      [CONTROL_SIZE-1:0] LENGTH_IN,
  input      [   DATA_SIZE-1:0] DATA_IN,
  output reg [   DATA_SIZE-1:0] DATA_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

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
    STATE_SCALAR_MULTIPLIER
  } multiplication_ctrl_fsm_t;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  multiplication_ctrl_fsm_t multiplication_ctrl_fsm_int;

  // Buffer
  // Vector storage for indexed element access.
  vector_buffer_t vector_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_loop;
  reg [CONTROL_SIZE-1:0] index_l_loop;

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
      start_scalar_float_multiplier <= 1'b0;

      index_loop   <= ZERO_CONTROL;
      index_l_loop <= ZERO_CONTROL;

      // Data Internal
      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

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
            vector_int[index_loop] <= DATA_IN;

            // FSM Control
            multiplication_ctrl_fsm_int <= STATE_ENDER_LENGTH;
          end

          // Control Outputs
          DATA_ENABLE        <= 1'b0;
          DATA_LENGTH_ENABLE <= 1'b0;

        end
        STATE_INPUT_LENGTH: begin  // STEP 2

          if (DATA_IN_LENGTH_ENABLE == 1'b1) begin
            // Data Inputs
            vector_int[index_loop] <= DATA_IN;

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

          // Data Inputs
          data_a_in_scalar_float_multiplier <= vector_int[index_loop];

          if (index_loop == ZERO_CONTROL && index_l_loop == ZERO_CONTROL) begin
            data_b_in_scalar_float_multiplier <= ONE_DATA;
          end else begin
            data_b_in_scalar_float_multiplier <= data_out_scalar_float_multiplier;
          end

          // Control Outputs
          DATA_ENABLE        <= 1'b0;
          DATA_LENGTH_ENABLE <= 1'b0;

          DATA_OUT_ENABLE <= 1'b0;

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          multiplication_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER;

        end
        STATE_SCALAR_MULTIPLIER: begin  // STEP 7

          if (ready_scalar_float_multiplier == 1'b1) begin
            if ((index_loop == SIZE_IN - ONE_CONTROL)) begin
              // Control Outputs
              READY <= 1'b1;

              // Control Internal
              index_loop <= ZERO_CONTROL;

              // FSM Control
              multiplication_ctrl_fsm_int <= STATE_STARTER;
            end else if ((index_loop < SIZE_IN - ONE_CONTROL)) begin
              // Control Internal
              index_loop <= index_loop + ONE_CONTROL;

              // FSM Control
              multiplication_ctrl_fsm_int <= STATE_CLEAN;
            end

            // Data Outputs
            DATA_OUT <= data_out_scalar_float_multiplier;

            // Control Outputs
            DATA_OUT_ENABLE <= 1'b1;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        default: begin
          // FSM Control
          multiplication_ctrl_fsm_int <= STATE_STARTER;
        end
      endcase
    end
  end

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

endmodule : accelerator_vector_multiplication
