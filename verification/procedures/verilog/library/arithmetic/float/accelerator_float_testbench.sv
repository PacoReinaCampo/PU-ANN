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

// Connect the float stimulus to the selected test instances.
module accelerator_float_testbench;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // SYSTEM-SIZE
  parameter DATA_SIZE = 64;
  parameter CONTROL_SIZE = 4;

  // Dimension limits used to construct the stimulus sequences.
  parameter X = 64;
  parameter Y = 64;
  parameter N = 64;
  parameter W = 64;
  parameter L = 64;
  parameter R = 64;

  // SCALAR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_TEST = 0;

  // Enable case 0 for the scalar test operations.
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_0 = 0;

  // Enable case 1 for the scalar test operations.
  parameter STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_1 = 0;

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_TEST = 0;

  // Enable case 0 for the vector test operations.
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_0 = 0;

  // Enable case 1 for the vector test operations.
  parameter STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_1 = 0;

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_TEST = 0;

  // Enable case 0 for the matrix test operations.
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_0 = 0;

  // Enable case 1 for the matrix test operations.
  parameter STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_1 = 0;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Clock and reset for the current test.
  wire clk;
  wire rst;

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR ADDER
  // Start and completion handshake for the scalar floating-point adder test.
  wire start_scalar_float_adder;
  wire ready_scalar_float_adder;

  // Select addition or subtraction for the current test case.
  wire operation_scalar_float_adder;

  // Operands and result words for the test transaction.
  wire [DATA_SIZE-1:0] data_a_in_scalar_float_adder;
  wire [DATA_SIZE-1:0] data_b_in_scalar_float_adder;
  wire [DATA_SIZE-1:0] data_out_scalar_float_adder;

  // SCALAR MULTIPLIER
  // Start and completion handshake for the scalar floating-point multiplier test.
  wire start_scalar_float_multiplier;
  wire ready_scalar_float_multiplier;

  // Operands and result words for the test transaction.
  wire [DATA_SIZE-1:0] data_a_in_scalar_float_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_scalar_float_multiplier;
  wire [DATA_SIZE-1:0] data_out_scalar_float_multiplier;

  // SCALAR DIVIDER
  // Start and completion handshake for the scalar floating-point divider test.
  wire start_scalar_float_divider;
  wire ready_scalar_float_divider;

  // Operands and result words for the test transaction.
  wire [DATA_SIZE-1:0] data_a_in_scalar_float_divider;
  wire [DATA_SIZE-1:0] data_b_in_scalar_float_divider;
  wire [DATA_SIZE-1:0] data_out_scalar_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR ADDER
  // Start and completion handshake for the vector floating-point adder test.
  wire start_vector_float_adder;
  wire ready_vector_float_adder;

  // Select addition or subtraction for the current test case.
  wire operation_vector_float_adder;

  // Qualify incoming samples on the A stream.
  wire data_a_in_enable_vector_float_adder;
  wire data_b_in_enable_vector_float_adder;
  wire data_out_enable_vector_float_adder;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_in_vector_float_adder;
  wire [DATA_SIZE-1:0] data_a_in_vector_float_adder;
  wire [DATA_SIZE-1:0] data_b_in_vector_float_adder;
  wire [DATA_SIZE-1:0] data_out_vector_float_adder;

  // VECTOR MULTIPLIER
  // Start and completion handshake for the vector floating-point multiplier test.
  wire start_vector_float_multiplier;
  wire ready_vector_float_multiplier;

  // Qualify incoming samples on the A stream.
  wire data_a_in_enable_vector_float_multiplier;
  wire data_b_in_enable_vector_float_multiplier;
  wire data_out_enable_vector_float_multiplier;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_in_vector_float_multiplier;
  wire [DATA_SIZE-1:0] data_a_in_vector_float_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_vector_float_multiplier;
  wire [DATA_SIZE-1:0] data_out_vector_float_multiplier;

  // VECTOR DIVIDER
  // Start and completion handshake for the vector floating-point divider test.
  wire start_vector_float_divider;
  wire ready_vector_float_divider;

  // Qualify incoming samples on the A stream.
  wire data_a_in_enable_vector_float_divider;
  wire data_b_in_enable_vector_float_divider;
  wire data_out_enable_vector_float_divider;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_in_vector_float_divider;
  wire [DATA_SIZE-1:0] data_a_in_vector_float_divider;
  wire [DATA_SIZE-1:0] data_b_in_vector_float_divider;
  wire [DATA_SIZE-1:0] data_out_vector_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX ADDER
  // Start and completion handshake for the matrix floating-point adder test.
  wire start_matrix_float_adder;
  wire ready_matrix_float_adder;

  // Select addition or subtraction for the current test case.
  wire operation_matrix_float_adder;

  // Qualify incoming samples on the A stream.
  wire data_a_in_i_enable_matrix_float_adder;
  wire data_a_in_j_enable_matrix_float_adder;
  wire data_b_in_i_enable_matrix_float_adder;
  wire data_b_in_j_enable_matrix_float_adder;
  wire data_out_i_enable_matrix_float_adder;
  wire data_out_j_enable_matrix_float_adder;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_i_in_matrix_float_adder;
  wire [DATA_SIZE-1:0] size_j_in_matrix_float_adder;
  wire [DATA_SIZE-1:0] data_a_in_matrix_float_adder;
  wire [DATA_SIZE-1:0] data_b_in_matrix_float_adder;
  wire [DATA_SIZE-1:0] data_out_matrix_float_adder;

  // MATRIX MULTIPLIER
  // Start and completion handshake for the matrix floating-point multiplier test.
  wire start_matrix_float_multiplier;
  wire ready_matrix_float_multiplier;

  // Qualify incoming samples on the A stream.
  wire data_a_in_i_enable_matrix_float_multiplier;
  wire data_a_in_j_enable_matrix_float_multiplier;
  wire data_b_in_i_enable_matrix_float_multiplier;
  wire data_b_in_j_enable_matrix_float_multiplier;
  wire data_out_i_enable_matrix_float_multiplier;
  wire data_out_j_enable_matrix_float_multiplier;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_i_in_matrix_float_multiplier;
  wire [DATA_SIZE-1:0] size_j_in_matrix_float_multiplier;
  wire [DATA_SIZE-1:0] data_a_in_matrix_float_multiplier;
  wire [DATA_SIZE-1:0] data_b_in_matrix_float_multiplier;
  wire [DATA_SIZE-1:0] data_out_matrix_float_multiplier;

  // MATRIX DIVIDER
  // Start and completion handshake for the matrix floating-point divider test.
  wire start_matrix_float_divider;
  wire ready_matrix_float_divider;

  // Qualify incoming samples on the A stream.
  wire data_a_in_i_enable_matrix_float_divider;
  wire data_a_in_j_enable_matrix_float_divider;
  wire data_b_in_i_enable_matrix_float_divider;
  wire data_b_in_j_enable_matrix_float_divider;
  wire data_out_i_enable_matrix_float_divider;
  wire data_out_j_enable_matrix_float_divider;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_i_in_matrix_float_divider;
  wire [DATA_SIZE-1:0] size_j_in_matrix_float_divider;
  wire [DATA_SIZE-1:0] data_a_in_matrix_float_divider;
  wire [DATA_SIZE-1:0] data_b_in_matrix_float_divider;
  wire [DATA_SIZE-1:0] data_out_matrix_float_divider;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Generate float test vectors and coordinate their transfer.
  accelerator_float_stimulus #(
    // SYSTEM-SIZE
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE),

    .X(X),
    .Y(Y),
    .N(N),
    .W(W),
    .L(L),
    .R(R),

    // SCALAR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_SCALAR_ADDER_TEST       (STIMULUS_ACCELERATOR_SCALAR_ADDER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_DIVIDER_TEST     (STIMULUS_ACCELERATOR_SCALAR_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_0     (STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_1     (STIMULUS_ACCELERATOR_SCALAR_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_SCALAR_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_SCALAR_DIVIDER_CASE_1),

    // VECTOR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_VECTOR_ADDER_TEST       (STIMULUS_ACCELERATOR_VECTOR_ADDER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_DIVIDER_TEST     (STIMULUS_ACCELERATOR_VECTOR_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_0     (STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_1     (STIMULUS_ACCELERATOR_VECTOR_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_VECTOR_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_VECTOR_DIVIDER_CASE_1),

    // MATRIX-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_MATRIX_ADDER_TEST       (STIMULUS_ACCELERATOR_MATRIX_ADDER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_TEST  (STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_DIVIDER_TEST     (STIMULUS_ACCELERATOR_MATRIX_DIVIDER_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_0     (STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_0(STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_0   (STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_1     (STIMULUS_ACCELERATOR_MATRIX_ADDER_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_1(STIMULUS_ACCELERATOR_MATRIX_MULTIPLIER_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_1   (STIMULUS_ACCELERATOR_MATRIX_DIVIDER_CASE_1)
  ) u_float_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS SCALAR
    //////////////////////////////////////////////////////////////////////////////

    // SCALAR ADDER
    // CONTROL
    .scalar_adder_start(start_scalar_float_adder),
    .scalar_adder_ready(ready_scalar_float_adder),

    .scalar_adder_operation(operation_scalar_float_adder),

    // DATA
    .scalar_adder_data_a_in(data_a_in_scalar_float_adder),
    .scalar_adder_data_b_in(data_b_in_scalar_float_adder),
    .scalar_adder_data_out (data_out_scalar_float_adder),

    // SCALAR MULTIPLIER
    // CONTROL
    .scalar_multiplier_start(start_scalar_float_multiplier),
    .scalar_multiplier_ready(ready_scalar_float_multiplier),

    // DATA
    .scalar_multiplier_data_a_in(data_a_in_scalar_float_multiplier),
    .scalar_multiplier_data_b_in(data_b_in_scalar_float_multiplier),
    .scalar_multiplier_data_out (data_out_scalar_float_multiplier),

    // SCALAR DIVIDER
    // CONTROL
    .scalar_divider_start(start_scalar_float_divider),
    .scalar_divider_ready(ready_scalar_float_divider),

    // DATA
    .scalar_divider_data_a_in(data_a_in_scalar_float_divider),
    .scalar_divider_data_b_in(data_b_in_scalar_float_divider),
    .scalar_divider_data_out (data_out_scalar_float_divider),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS VECTOR
    //////////////////////////////////////////////////////////////////////////////

    // VECTOR ADDER
    // CONTROL
    .vector_adder_start(start_vector_float_adder),
    .vector_adder_ready(ready_vector_float_adder),

    .vector_adder_operation(operation_vector_float_adder),

    .vector_adder_data_a_in_enable(data_a_in_enable_vector_float_adder),
    .vector_adder_data_b_in_enable(data_b_in_enable_vector_float_adder),
    .vector_adder_data_out_enable (data_out_enable_vector_float_adder),

    // DATA
    .vector_adder_size_in  (size_in_vector_float_adder),
    .vector_adder_data_a_in(data_a_in_vector_float_adder),
    .vector_adder_data_b_in(data_b_in_vector_float_adder),
    .vector_adder_data_out (data_out_vector_float_adder),

    // VECTOR MULTIPLIER
    // CONTROL
    .vector_multiplier_start(start_vector_float_multiplier),
    .vector_multiplier_ready(ready_vector_float_multiplier),

    .vector_multiplier_data_a_in_enable(data_a_in_enable_vector_float_multiplier),
    .vector_multiplier_data_b_in_enable(data_b_in_enable_vector_float_multiplier),
    .vector_multiplier_data_out_enable (data_out_enable_vector_float_multiplier),

    // DATA
    .vector_multiplier_size_in  (size_in_vector_float_multiplier),
    .vector_multiplier_data_a_in(data_a_in_vector_float_multiplier),
    .vector_multiplier_data_b_in(data_b_in_vector_float_multiplier),
    .vector_multiplier_data_out (data_out_vector_float_multiplier),

    // VECTOR DIVIDER
    // CONTROL
    .vector_divider_start(start_vector_float_divider),
    .vector_divider_ready(ready_vector_float_divider),

    .vector_divider_data_a_in_enable(data_a_in_enable_vector_float_divider),
    .vector_divider_data_b_in_enable(data_b_in_enable_vector_float_divider),
    .vector_divider_data_out_enable (data_out_enable_vector_float_divider),

    // DATA
    .vector_divider_size_in  (size_in_vector_float_divider),
    .vector_divider_data_a_in(data_a_in_vector_float_divider),
    .vector_divider_data_b_in(data_b_in_vector_float_divider),
    .vector_divider_data_out (data_out_vector_float_divider),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS MATRIX
    //////////////////////////////////////////////////////////////////////////////

    // MATRIX ADDER
    // CONTROL
    .matrix_adder_start(start_matrix_float_adder),
    .matrix_adder_ready(ready_matrix_float_adder),

    .matrix_adder_operation(operation_matrix_float_adder),

    .matrix_adder_data_a_in_i_enable(data_a_in_i_enable_matrix_float_adder),
    .matrix_adder_data_a_in_j_enable(data_a_in_j_enable_matrix_float_adder),
    .matrix_adder_data_b_in_i_enable(data_b_in_i_enable_matrix_float_adder),
    .matrix_adder_data_b_in_j_enable(data_b_in_j_enable_matrix_float_adder),
    .matrix_adder_data_out_i_enable (data_out_i_enable_matrix_float_adder),
    .matrix_adder_data_out_j_enable (data_out_j_enable_matrix_float_adder),

    // DATA
    .matrix_adder_size_i_in(size_i_in_matrix_float_adder),
    .matrix_adder_size_j_in(size_j_in_matrix_float_adder),
    .matrix_adder_data_a_in(data_a_in_matrix_float_adder),
    .matrix_adder_data_b_in(data_b_in_matrix_float_adder),
    .matrix_adder_data_out (data_out_matrix_float_adder),

    // MATRIX MULTIPLIER
    // CONTROL
    .matrix_multiplier_start(start_matrix_float_multiplier),
    .matrix_multiplier_ready(ready_matrix_float_multiplier),

    .matrix_multiplier_data_a_in_i_enable(data_a_in_i_enable_matrix_float_multiplier),
    .matrix_multiplier_data_a_in_j_enable(data_a_in_j_enable_matrix_float_multiplier),
    .matrix_multiplier_data_b_in_i_enable(data_b_in_i_enable_matrix_float_multiplier),
    .matrix_multiplier_data_b_in_j_enable(data_b_in_j_enable_matrix_float_multiplier),
    .matrix_multiplier_data_out_i_enable (data_out_i_enable_matrix_float_multiplier),
    .matrix_multiplier_data_out_j_enable (data_out_j_enable_matrix_float_multiplier),

    // DATA
    .matrix_multiplier_size_i_in(size_i_in_matrix_float_multiplier),
    .matrix_multiplier_size_j_in(size_j_in_matrix_float_multiplier),
    .matrix_multiplier_data_a_in(data_a_in_matrix_float_multiplier),
    .matrix_multiplier_data_b_in(data_b_in_matrix_float_multiplier),
    .matrix_multiplier_data_out (data_out_matrix_float_multiplier),

    // MATRIX DIVIDER
    // CONTROL
    .matrix_divider_start(start_matrix_float_divider),
    .matrix_divider_ready(ready_matrix_float_divider),

    .matrix_divider_data_a_in_i_enable(data_a_in_i_enable_matrix_float_divider),
    .matrix_divider_data_a_in_j_enable(data_a_in_j_enable_matrix_float_divider),
    .matrix_divider_data_b_in_i_enable(data_b_in_i_enable_matrix_float_divider),
    .matrix_divider_data_b_in_j_enable(data_b_in_j_enable_matrix_float_divider),
    .matrix_divider_data_out_i_enable (data_out_i_enable_matrix_float_divider),
    .matrix_divider_data_out_j_enable (data_out_j_enable_matrix_float_divider),

    // DATA
    .matrix_divider_size_i_in(size_i_in_matrix_float_divider),
    .matrix_divider_size_j_in(size_j_in_matrix_float_divider),
    .matrix_divider_data_a_in(data_a_in_matrix_float_divider),
    .matrix_divider_data_b_in(data_b_in_matrix_float_divider),
    .matrix_divider_data_out (data_out_matrix_float_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR ADDER
  accelerator_scalar_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_float_adder (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_scalar_float_adder),
    .READY(ready_scalar_float_adder),

    .OPERATION(operation_scalar_float_adder),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_adder),
    .DATA_B_IN(data_b_in_scalar_float_adder),
    .DATA_OUT (data_out_scalar_float_adder)
  );

  // SCALAR MULTIPLIER
  accelerator_scalar_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_float_multiplier (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_scalar_float_multiplier),
    .READY(ready_scalar_float_adder),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_multiplier),
    .DATA_B_IN(data_b_in_scalar_float_multiplier),
    .DATA_OUT (data_out_scalar_float_multiplier)
  );

  // SCALAR DIVIDER
  accelerator_scalar_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_float_divider (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_scalar_float_divider),
    .READY(ready_scalar_float_divider),

    // DATA
    .DATA_A_IN(data_a_in_scalar_float_divider),
    .DATA_B_IN(data_b_in_scalar_float_divider),
    .DATA_OUT (data_out_scalar_float_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR ADDER
  accelerator_vector_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_vector_float_adder (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_vector_float_adder),
    .READY(ready_vector_float_adder),

    .OPERATION(operation_vector_float_adder),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_float_adder),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_float_adder),
    .DATA_OUT_ENABLE (data_out_enable_vector_float_adder),

    // DATA
    .SIZE_IN  (size_in_vector_float_adder),
    .DATA_A_IN(data_a_in_vector_float_adder),
    .DATA_B_IN(data_b_in_vector_float_adder),
    .DATA_OUT (data_out_vector_float_adder)
  );

  // VECTOR MULTIPLIER
  accelerator_vector_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_vector_float_multiplier (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_vector_float_multiplier),
    .READY(ready_vector_float_multiplier),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_float_multiplier),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_float_multiplier),
    .DATA_OUT_ENABLE (data_out_enable_vector_float_multiplier),

    // DATA
    .SIZE_IN  (size_in_vector_float_multiplier),
    .DATA_A_IN(data_a_in_vector_float_multiplier),
    .DATA_B_IN(data_b_in_vector_float_multiplier),
    .DATA_OUT (data_out_vector_float_multiplier)
  );

  // VECTOR DIVIDER
  accelerator_vector_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_vector_float_divider (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_vector_float_divider),
    .READY(ready_vector_float_divider),

    .DATA_A_IN_ENABLE(data_a_in_enable_vector_float_divider),
    .DATA_B_IN_ENABLE(data_b_in_enable_vector_float_divider),
    .DATA_OUT_ENABLE (data_out_enable_vector_float_divider),

    // DATA
    .SIZE_IN  (size_in_vector_float_divider),
    .DATA_A_IN(data_a_in_vector_float_divider),
    .DATA_B_IN(data_b_in_vector_float_divider),
    .DATA_OUT (data_out_vector_float_divider)
  );

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX ADDER
  accelerator_matrix_float_adder #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_matrix_float_adder (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_matrix_float_adder),
    .READY(ready_matrix_float_adder),

    .OPERATION(operation_matrix_float_adder),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_matrix_float_adder),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_matrix_float_adder),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_matrix_float_adder),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_matrix_float_adder),
    .DATA_OUT_I_ENABLE (data_out_i_enable_matrix_float_adder),
    .DATA_OUT_J_ENABLE (data_out_j_enable_matrix_float_adder),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_float_adder),
    .SIZE_J_IN(size_j_in_matrix_float_adder),
    .DATA_A_IN(data_a_in_matrix_float_adder),
    .DATA_B_IN(data_b_in_matrix_float_adder),
    .DATA_OUT (data_out_matrix_float_adder)
  );

  // MATRIX MULTIPLIER
  accelerator_matrix_float_multiplier #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_matrix_float_multiplier (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_matrix_float_multiplier),
    .READY(ready_matrix_float_multiplier),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_matrix_float_multiplier),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_matrix_float_multiplier),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_matrix_float_multiplier),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_matrix_float_multiplier),
    .DATA_OUT_I_ENABLE (data_out_i_enable_matrix_float_multiplier),
    .DATA_OUT_J_ENABLE (data_out_j_enable_matrix_float_multiplier),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_float_multiplier),
    .SIZE_J_IN(size_j_in_matrix_float_multiplier),
    .DATA_A_IN(data_a_in_matrix_float_multiplier),
    .DATA_B_IN(data_b_in_matrix_float_multiplier),
    .DATA_OUT (data_out_matrix_float_multiplier)
  );

  // MATRIX DIVIDER
  accelerator_matrix_float_divider #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_matrix_float_divider (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_matrix_float_divider),
    .READY(ready_matrix_float_divider),

    .DATA_A_IN_I_ENABLE(data_a_in_i_enable_matrix_float_divider),
    .DATA_A_IN_J_ENABLE(data_a_in_j_enable_matrix_float_divider),
    .DATA_B_IN_I_ENABLE(data_b_in_i_enable_matrix_float_divider),
    .DATA_B_IN_J_ENABLE(data_b_in_j_enable_matrix_float_divider),
    .DATA_OUT_I_ENABLE (data_out_i_enable_matrix_float_divider),
    .DATA_OUT_J_ENABLE (data_out_j_enable_matrix_float_divider),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_float_divider),
    .SIZE_J_IN(size_j_in_matrix_float_divider),
    .DATA_A_IN(data_a_in_matrix_float_divider),
    .DATA_B_IN(data_b_in_matrix_float_divider),
    .DATA_OUT (data_out_matrix_float_divider)
  );

endmodule
