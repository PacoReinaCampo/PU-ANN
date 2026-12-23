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
module accelerator_vector_convolution #(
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

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_ENDER,
    STATE_CLEAN,
    STATE_SCALAR_MULTIPLIER,
    STATE_SCALAR_ADDER
  } convolution_ctrl_fsm_t;

  // Buffer

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  convolution_ctrl_fsm_t convolution_ctrl_fsm_int;

  // Buffer
  // Buffered operands for the vector operation.
  vector_buffer_t vector_a_int;
  vector_buffer_t vector_b_int;

  // Data Internal
  reg [CONTROL_SIZE-1:0] index_i_loop;
  reg [CONTROL_SIZE-1:0] index_m_loop;

  // Track received operand samples until the element operation can start.
  reg data_a_in_convolution_int;
  reg data_b_in_convolution_int;

  // SCALAR ADDER
  // Launch an element operation on the floating-point adder.
  reg  start_scalar_float_adder;
  // Completion from the floating-point adder.
  wire ready_scalar_float_adder;

  // Retain the add or subtract selection for the current element.
  reg operation_scalar_float_adder;

  // Operand storage for the floating-point adder.
  reg  [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  reg  [DATA_SIZE-1:0] data_b_in_scalar_float_adder;
  // Result from the floating-point adder.
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;

  // SCALAR MULTIPLIER
  // Launch an element operation on the floating-point multiplier.
  reg  start_scalar_float_multiplier;
  // Completion from the floating-point multiplier.
  wire ready_scalar_float_multiplier;

  // Operand storage for the floating-point multiplier.
  reg  [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  reg  [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;
  // Result from the floating-point multiplier.
  wire [DATA_SIZE-1:0] data_out_scalar_float_multiplier;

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

      DATA_ENABLE <= 1'b0;

      DATA_OUT_ENABLE <= 1'b0;

      // Data Internal
      data_a_in_scalar_float_adder <= ZERO_DATA;
      data_b_in_scalar_float_adder <= ZERO_DATA;

      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

      // Control Internal
      start_scalar_float_adder      <= 1'b0;
      start_scalar_float_multiplier <= 1'b0;

      operation_scalar_float_adder <= 1'b0;

      data_a_in_convolution_int <= 1'b0;
      data_b_in_convolution_int <= 1'b0;

      index_i_loop <= ZERO_CONTROL;
      index_m_loop <= ZERO_CONTROL;

      // Data Internal
      data_a_in_scalar_float_multiplier <= ZERO_DATA;
      data_b_in_scalar_float_multiplier <= ZERO_DATA;

    end else begin
      case (convolution_ctrl_fsm_int)
        STATE_STARTER: begin  // STEP 0
          // Control Outputs
          READY <= 1'b0;

          DATA_ENABLE <= 1'b0;

          DATA_OUT_ENABLE <= 1'b0;

          if (START == 1'b1) begin
            // Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_m_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end

        end
        STATE_INPUT: begin  // STEP 1

          if (DATA_A_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_a_int[index_i_loop] <= DATA_A_IN;

            // Control Internal
            data_a_in_convolution_int <= 1'b1;
          end

          if (DATA_B_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_b_int[index_i_loop] <= DATA_B_IN;

            // Control Internal
            data_b_in_convolution_int <= 1'b1;
          end

          if (data_a_in_convolution_int == 1'b1 && data_b_in_convolution_int == 1'b1) begin
            // Control Internal
            data_a_in_convolution_int <= 1'b0;
            data_b_in_convolution_int <= 1'b0;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_ENDER;
          end

          // Control Outputs
          DATA_ENABLE <= 1'b0;

        end
        STATE_ENDER: begin  // STEP 2

          if (index_i_loop == LENGTH_IN - ONE_CONTROL) begin
            // Control Internal
            index_i_loop <= ZERO_CONTROL;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_CLEAN;
          end else begin
            // Control Internal
            index_i_loop <= index_i_loop + ONE_CONTROL;

            // Control Outputs
            DATA_ENABLE <= 1'b1;

            // FSM Control
            convolution_ctrl_fsm_int <= STATE_INPUT;
          end

          // Data Outputs
          DATA_OUT <= ZERO_DATA;

        end
        STATE_CLEAN: begin  // STEP 3

          // Control Outputs
          DATA_ENABLE <= 1'b0;

          DATA_OUT_ENABLE <= 1'b0;

          // Data Internal
          data_a_in_scalar_float_multiplier <= vector_a_int[index_m_loop];
          data_b_in_scalar_float_multiplier <= vector_b_int[int'(index_i_loop)-int'(index_m_loop)];

          // Control Internal
          start_scalar_float_multiplier <= 1'b1;

          // FSM Control
          convolution_ctrl_fsm_int <= STATE_SCALAR_MULTIPLIER;

        end
        STATE_SCALAR_MULTIPLIER: begin  // STEP 4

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
            convolution_ctrl_fsm_int <= STATE_SCALAR_ADDER;
          end else begin
            // Control Internal
            start_scalar_float_multiplier <= 1'b0;
          end

        end
        STATE_SCALAR_ADDER: begin  // STEP 5

          if (ready_scalar_float_adder == 1'b1) begin
            if (index_i_loop == LENGTH_IN - ONE_CONTROL) begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                DATA_OUT <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_ENABLE <= 1'b1;

                READY <= 1'b1;

                // Control Internal
                index_i_loop <= ZERO_CONTROL;
                index_m_loop <= ZERO_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= STATE_STARTER;
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;

                // FSM Control
                convolution_ctrl_fsm_int <= STATE_CLEAN;
              end
            end else begin
              if (index_m_loop == index_i_loop) begin
                // Data Outputs
                DATA_OUT <= data_out_scalar_float_adder;

                // Control Outputs
                DATA_OUT_ENABLE <= 1'b1;

                // Control Internal
                index_i_loop <= index_i_loop + ONE_CONTROL;
                index_m_loop <= ZERO_CONTROL;
              end else begin
                // Control Internal
                index_m_loop <= index_m_loop + ONE_CONTROL;
              end

              // FSM Control
              convolution_ctrl_fsm_int <= STATE_CLEAN;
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
    .DATA_A_IN   (data_a_in_scalar_float_adder),
    .DATA_B_IN   (data_b_in_scalar_float_adder),
    .DATA_OUT    (data_out_scalar_float_adder),
    .OVERFLOW_OUT()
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
    .DATA_A_IN   (data_a_in_scalar_float_multiplier),
    .DATA_B_IN   (data_b_in_scalar_float_multiplier),
    .DATA_OUT    (data_out_scalar_float_multiplier),
    .OVERFLOW_OUT()
  );

endmodule : accelerator_vector_convolution
