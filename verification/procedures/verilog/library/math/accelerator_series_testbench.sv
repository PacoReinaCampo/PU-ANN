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

// Connect the function stimulus to the selected test instances.
module accelerator_function_testbench;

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
  parameter STIMULUS_ACCELERATOR_SCALAR_COSH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_SINH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_TANH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_TEST = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_1 = 0;

  // VECTOR-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_VECTOR_COSH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_SINH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_TANH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_TEST = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_1 = 0;

  // MATRIX-FUNCTIONALITY
  parameter STIMULUS_ACCELERATOR_MATRIX_COSH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_SINH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TANH_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_TEST = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_0 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_1 = 0;
  parameter STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_1 = 0;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Clock and reset for the current test.
  wire clk;
  wire rst;

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL



  // DATA

  // CONTROL



  // DATA

  // CONTROL


  // DATA

  // CONTROL


  // DATA

  // SCALAR COSH
  // Start and completion handshake for the scalar cosh test.
  wire start_scalar_cosh;
  wire ready_scalar_cosh;

  // Operands and result words for the test transaction.
  wire [DATA_SIZE-1:0] data_in_scalar_cosh;
  wire [DATA_SIZE-1:0] data_out_scalar_cosh;

  // SCALAR SINH
  // Start and completion handshake for the scalar sinh test.
  wire start_scalar_sinh;
  wire ready_scalar_sinh;

  // Operands and result words for the test transaction.
  wire [DATA_SIZE-1:0] data_in_scalar_sinh;
  wire [DATA_SIZE-1:0] data_out_scalar_sinh;

  // SCALAR TANH
  // Start and completion handshake for the scalar tanh test.
  wire start_scalar_tanh;
  wire ready_scalar_tanh;

  // Operands and result words for the test transaction.
  wire [DATA_SIZE-1:0] data_in_scalar_tanh;
  wire [DATA_SIZE-1:0] data_out_scalar_tanh;

  // SCALAR EXPONENTIATOR
  // Start and completion handshake for the scalar exponentiator test.
  wire start_scalar_exponentiator;
  wire ready_scalar_exponentiator;

  // Operands and result words for the test transaction.
  wire [DATA_SIZE-1:0] data_in_scalar_exponentiator;
  wire [DATA_SIZE-1:0] data_out_scalar_exponentiator;

  // CONTROL


  // DATA

  // SCALAR LOGARITHM
  // Start and completion handshake for the scalar logarithm test.
  wire start_scalar_logarithm;
  wire ready_scalar_logarithm;

  // Operands and result words for the test transaction.
  wire [DATA_SIZE-1:0] data_in_scalar_logarithm;
  wire [DATA_SIZE-1:0] data_out_scalar_logarithm;

  // CONTROL


  // DATA

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // CONTROL


  // DATA

  // CONTROL


  // DATA

  // CONTROL


  // DATA

  // CONTROL


  // DATA

  // VECTOR COSH
  // Start and completion handshake for the vector cosh test.
  wire start_vector_cosh;
  wire ready_vector_cosh;

  // Qualify incoming samples on the sample stream.
  wire data_in_enable_vector_cosh;
  wire data_out_enable_vector_cosh;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_in_vector_cosh;
  wire [DATA_SIZE-1:0] data_in_vector_cosh;
  wire [DATA_SIZE-1:0] data_out_vector_cosh;

  // VECTOR SINH
  // Start and completion handshake for the vector sinh test.
  wire start_vector_sinh;
  wire ready_vector_sinh;

  // Qualify incoming samples on the sample stream.
  wire data_in_enable_vector_sinh;
  wire data_out_enable_vector_sinh;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_in_vector_sinh;
  wire [DATA_SIZE-1:0] data_in_vector_sinh;
  wire [DATA_SIZE-1:0] data_out_vector_sinh;

  // VECTOR TANH
  // Start and completion handshake for the vector tanh test.
  wire start_vector_tanh;
  wire ready_vector_tanh;

  // Qualify incoming samples on the sample stream.
  wire data_in_enable_vector_tanh;
  wire data_out_enable_vector_tanh;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_in_vector_tanh;
  wire [DATA_SIZE-1:0] data_in_vector_tanh;
  wire [DATA_SIZE-1:0] data_out_vector_tanh;

  // VECTOR EXPONENTIATOR
  // Start and completion handshake for the vector exponentiator test.
  wire start_vector_exponentiator;
  wire ready_vector_exponentiator;

  // Qualify incoming samples on the sample stream.
  wire data_in_enable_vector_exponentiator;
  wire data_out_enable_vector_exponentiator;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_in_vector_exponentiator;
  wire [DATA_SIZE-1:0] data_in_vector_exponentiator;
  wire [DATA_SIZE-1:0] data_out_vector_exponentiator;

  // CONTROL



  // DATA

  // VECTOR LOGARITHM
  // Start and completion handshake for the vector logarithm test.
  wire start_vector_logarithm;
  wire ready_vector_logarithm;

  // Qualify incoming samples on the sample stream.
  wire data_in_enable_vector_logarithm;
  wire data_out_enable_vector_logarithm;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_in_vector_logarithm;
  wire [DATA_SIZE-1:0] data_in_vector_logarithm;
  wire [DATA_SIZE-1:0] data_out_vector_logarithm;

  // CONTROL


  // DATA

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX COSH
  // Start and completion handshake for the matrix cosh test.
  wire start_matrix_cosh;
  wire ready_matrix_cosh;

  // Qualify incoming samples on the sample stream.
  wire data_in_i_enable_matrix_cosh;
  wire data_in_j_enable_matrix_cosh;
  wire data_out_i_enable_matrix_cosh;
  wire data_out_j_enable_matrix_cosh;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_i_in_matrix_cosh;
  wire [DATA_SIZE-1:0] size_j_in_matrix_cosh;
  wire [DATA_SIZE-1:0] data_in_matrix_cosh;
  wire [DATA_SIZE-1:0] data_out_matrix_cosh;

  // MATRIX SINH
  // Start and completion handshake for the matrix sinh test.
  wire start_matrix_sinh;
  wire ready_matrix_sinh;

  // Qualify incoming samples on the sample stream.
  wire data_in_i_enable_matrix_sinh;
  wire data_in_j_enable_matrix_sinh;
  wire data_out_i_enable_matrix_sinh;
  wire data_out_j_enable_matrix_sinh;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_i_in_matrix_sinh;
  wire [DATA_SIZE-1:0] size_j_in_matrix_sinh;
  wire [DATA_SIZE-1:0] data_in_matrix_sinh;
  wire [DATA_SIZE-1:0] data_out_matrix_sinh;

  // MATRIX TANH
  // Start and completion handshake for the matrix tanh test.
  wire start_matrix_tanh;
  wire ready_matrix_tanh;

  // Qualify incoming samples on the sample stream.
  wire data_in_i_enable_matrix_tanh;
  wire data_in_j_enable_matrix_tanh;
  wire data_out_i_enable_matrix_tanh;
  wire data_out_j_enable_matrix_tanh;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_i_in_matrix_tanh;
  wire [DATA_SIZE-1:0] size_j_in_matrix_tanh;
  wire [DATA_SIZE-1:0] data_in_matrix_tanh;
  wire [DATA_SIZE-1:0] data_out_matrix_tanh;

  // MATRIX EXPONENTIATOR
  // Start and completion handshake for the matrix exponentiator test.
  wire start_matrix_exponentiator;
  wire ready_matrix_exponentiator;

  // Qualify incoming samples on the sample stream.
  wire data_in_i_enable_matrix_exponentiator;
  wire data_in_j_enable_matrix_exponentiator;
  wire data_out_i_enable_matrix_exponentiator;
  wire data_out_j_enable_matrix_exponentiator;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_i_in_matrix_exponentiator;
  wire [DATA_SIZE-1:0] size_j_in_matrix_exponentiator;
  wire [DATA_SIZE-1:0] data_in_matrix_exponentiator;
  wire [DATA_SIZE-1:0] data_out_matrix_exponentiator;

  // CONTROL



  // DATA

  // MATRIX LOGARITHM
  // Start and completion handshake for the matrix logarithm test.
  wire start_matrix_logarithm;
  wire ready_matrix_logarithm;

  // Qualify incoming samples on the sample stream.
  wire data_in_i_enable_matrix_logarithm;
  wire data_in_j_enable_matrix_logarithm;
  wire data_out_i_enable_matrix_logarithm;
  wire data_out_j_enable_matrix_logarithm;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_i_in_matrix_logarithm;
  wire [DATA_SIZE-1:0] size_j_in_matrix_logarithm;
  wire [DATA_SIZE-1:0] data_in_matrix_logarithm;
  wire [DATA_SIZE-1:0] data_out_matrix_logarithm;

  // CONTROL


  // DATA

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////
  // Generate function test vectors and coordinate their transfer.
  accelerator_function_stimulus #(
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
    .STIMULUS_ACCELERATOR_SCALAR_COSH_TEST           (STIMULUS_ACCELERATOR_SCALAR_COSH_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_SINH_TEST           (STIMULUS_ACCELERATOR_SCALAR_SINH_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_TANH_TEST           (STIMULUS_ACCELERATOR_SCALAR_TANH_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST  (STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_TEST      (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_TEST),
    .STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_0         (STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_0         (STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_0         (STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_0(STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_0    (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_0),
    .STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_1         (STIMULUS_ACCELERATOR_SCALAR_COSH_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_1         (STIMULUS_ACCELERATOR_SCALAR_SINH_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_1         (STIMULUS_ACCELERATOR_SCALAR_TANH_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_1(STIMULUS_ACCELERATOR_SCALAR_EXPONENTIATOR_CASE_1),
    .STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_1    (STIMULUS_ACCELERATOR_SCALAR_LOGARITHM_CASE_1),

    // VECTOR-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_VECTOR_COSH_TEST           (STIMULUS_ACCELERATOR_VECTOR_COSH_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_SINH_TEST           (STIMULUS_ACCELERATOR_VECTOR_SINH_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_TANH_TEST           (STIMULUS_ACCELERATOR_VECTOR_TANH_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST  (STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_TEST      (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_TEST),
    .STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_0         (STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_0         (STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_0         (STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_0(STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_0    (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_0),
    .STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_1         (STIMULUS_ACCELERATOR_VECTOR_COSH_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_1         (STIMULUS_ACCELERATOR_VECTOR_SINH_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_1         (STIMULUS_ACCELERATOR_VECTOR_TANH_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_1(STIMULUS_ACCELERATOR_VECTOR_EXPONENTIATOR_CASE_1),
    .STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_1    (STIMULUS_ACCELERATOR_VECTOR_LOGARITHM_CASE_1),

    // MATRIX-FUNCTIONALITY
    .STIMULUS_ACCELERATOR_MATRIX_COSH_TEST           (STIMULUS_ACCELERATOR_MATRIX_COSH_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_SINH_TEST           (STIMULUS_ACCELERATOR_MATRIX_SINH_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_TANH_TEST           (STIMULUS_ACCELERATOR_MATRIX_TANH_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST  (STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_TEST      (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_TEST),
    .STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_0         (STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_0         (STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_0         (STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_0(STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_0    (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_0),
    .STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_1         (STIMULUS_ACCELERATOR_MATRIX_COSH_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_1         (STIMULUS_ACCELERATOR_MATRIX_SINH_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_1         (STIMULUS_ACCELERATOR_MATRIX_TANH_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_1(STIMULUS_ACCELERATOR_MATRIX_EXPONENTIATOR_CASE_1),
    .STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_1    (STIMULUS_ACCELERATOR_MATRIX_LOGARITHM_CASE_1)
  ) u_function_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS SCALAR
    //////////////////////////////////////////////////////////////////////////////

    // SCALAR COSH
    // CONTROL
    .scalar_cosh_start(start_scalar_cosh),
    .scalar_cosh_ready(ready_scalar_cosh),

    // DATA
    .scalar_cosh_data_in (data_in_scalar_cosh),
    .scalar_cosh_data_out(data_out_scalar_cosh),

    // SCALAR SINH
    // CONTROL
    .scalar_sinh_start(start_scalar_sinh),
    .scalar_sinh_ready(ready_scalar_sinh),

    // DATA
    .scalar_sinh_data_in (data_in_scalar_sinh),
    .scalar_sinh_data_out(data_out_scalar_sinh),

    // SCALAR TANH
    // CONTROL
    .scalar_tanh_start(start_scalar_tanh),
    .scalar_tanh_ready(ready_scalar_tanh),

    // DATA
    .scalar_tanh_data_in (data_in_scalar_tanh),
    .scalar_tanh_data_out(data_out_scalar_tanh),

    // SCALAR EXPONENTIATOR
    // CONTROL
    .scalar_exponentiator_start(start_scalar_exponentiator),
    .scalar_exponentiator_ready(ready_scalar_exponentiator),

    // DATA
    .scalar_exponentiator_data_in (data_in_scalar_exponentiator),
    .scalar_exponentiator_data_out(data_out_scalar_exponentiator),

    // SCALAR LOGARITHM
    // CONTROL
    .scalar_logarithm_start(start_scalar_logarithm),
    .scalar_logarithm_ready(ready_scalar_logarithm),

    // DATA
    .scalar_logarithm_data_in (data_in_scalar_logarithm),
    .scalar_logarithm_data_out(data_out_scalar_logarithm),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS VECTOR
    //////////////////////////////////////////////////////////////////////////////

    // VECTOR COSH
    // CONTROL
    .vector_cosh_start(start_vector_cosh),
    .vector_cosh_ready(ready_vector_cosh),

    .vector_cosh_data_in_enable (data_in_enable_vector_cosh),
    .vector_cosh_data_out_enable(data_out_enable_vector_cosh),

    // DATA
    .vector_cosh_size_in (size_in_vector_cosh),
    .vector_cosh_data_in (data_in_vector_cosh),
    .vector_cosh_data_out(data_out_vector_cosh),

    // VECTOR SINH
    // CONTROL
    .vector_sinh_start(start_vector_sinh),
    .vector_sinh_ready(ready_vector_sinh),

    .vector_sinh_data_in_enable (data_in_enable_vector_sinh),
    .vector_sinh_data_out_enable(data_out_enable_vector_sinh),

    // DATA
    .vector_sinh_size_in (size_in_vector_sinh),
    .vector_sinh_data_in (data_in_vector_sinh),
    .vector_sinh_data_out(data_out_vector_sinh),

    // VECTOR TANH
    // CONTROL
    .vector_tanh_start          (start_vector_tanh),
    .vector_tanh_ready          (ready_vector_tanh),
    .vector_tanh_data_in_enable (data_in_enable_vector_tanh),
    .vector_tanh_data_out_enable(data_out_enable_vector_tanh),

    // DATA
    .vector_tanh_size_in (size_in_vector_tanh),
    .vector_tanh_data_in (data_in_vector_tanh),
    .vector_tanh_data_out(data_out_vector_tanh),

    // VECTOR EXPONENTIATOR
    // CONTROL
    .vector_exponentiator_start(start_vector_exponentiator),
    .vector_exponentiator_ready(ready_vector_exponentiator),

    .vector_exponentiator_data_in_enable (data_in_enable_vector_exponentiator),
    .vector_exponentiator_data_out_enable(data_out_enable_vector_exponentiator),

    // DATA
    .vector_exponentiator_size_in (size_in_vector_exponentiator),
    .vector_exponentiator_data_in (data_in_vector_exponentiator),
    .vector_exponentiator_data_out(data_out_vector_exponentiator),

    // VECTOR LOGARITHM
    // CONTROL
    .vector_logarithm_start(start_vector_logarithm),
    .vector_logarithm_ready(ready_vector_logarithm),

    .vector_logarithm_data_in_enable (data_in_enable_vector_logarithm),
    .vector_logarithm_data_out_enable(data_out_enable_vector_logarithm),

    // DATA
    .vector_logarithm_size_in (size_in_vector_logarithm),
    .vector_logarithm_data_in (data_in_vector_logarithm),
    .vector_logarithm_data_out(data_out_vector_logarithm),

    //////////////////////////////////////////////////////////////////////////////
    // STIMULUS MATRIX
    //////////////////////////////////////////////////////////////////////////////

    // MATRIX COSH
    // CONTROL
    .matrix_cosh_start(start_matrix_cosh),
    .matrix_cosh_ready(ready_matrix_cosh),

    .matrix_cosh_data_in_i_enable (data_in_i_enable_matrix_cosh),
    .matrix_cosh_data_in_j_enable (data_in_j_enable_matrix_cosh),
    .matrix_cosh_data_out_i_enable(data_out_i_enable_matrix_cosh),
    .matrix_cosh_data_out_j_enable(data_out_j_enable_matrix_cosh),

    // DATA
    .matrix_cosh_size_i_in(size_i_in_matrix_cosh),
    .matrix_cosh_size_j_in(size_j_in_matrix_cosh),
    .matrix_cosh_data_in  (data_in_matrix_cosh),
    .matrix_cosh_data_out (data_out_matrix_cosh),

    // MATRIX SINH
    // CONTROL
    .matrix_sinh_start(start_matrix_sinh),
    .matrix_sinh_ready(ready_matrix_sinh),

    .matrix_sinh_data_in_i_enable (data_in_i_enable_matrix_sinh),
    .matrix_sinh_data_in_j_enable (data_in_j_enable_matrix_sinh),
    .matrix_sinh_data_out_i_enable(data_out_i_enable_matrix_sinh),
    .matrix_sinh_data_out_j_enable(data_out_j_enable_matrix_sinh),

    // DATA
    .matrix_sinh_size_i_in(size_i_in_matrix_sinh),
    .matrix_sinh_size_j_in(size_j_in_matrix_sinh),
    .matrix_sinh_data_in  (data_in_matrix_sinh),
    .matrix_sinh_data_out (data_out_matrix_sinh),

    // MATRIX TANH
    // CONTROL
    .matrix_tanh_start(start_matrix_tanh),
    .matrix_tanh_ready(ready_matrix_tanh),

    .matrix_tanh_data_in_i_enable (data_in_i_enable_matrix_tanh),
    .matrix_tanh_data_in_j_enable (data_in_j_enable_matrix_tanh),
    .matrix_tanh_data_out_i_enable(data_out_i_enable_matrix_tanh),
    .matrix_tanh_data_out_j_enable(data_out_j_enable_matrix_tanh),

    // DATA
    .matrix_tanh_size_i_in(size_i_in_matrix_tanh),
    .matrix_tanh_size_j_in(size_j_in_matrix_tanh),
    .matrix_tanh_data_in  (data_in_matrix_tanh),
    .matrix_tanh_data_out (data_out_matrix_tanh),

    // MATRIX EXPONENTIATOR
    // CONTROL
    .matrix_exponentiator_start(start_matrix_exponentiator),
    .matrix_exponentiator_ready(ready_matrix_exponentiator),

    .matrix_exponentiator_data_in_i_enable (data_in_i_enable_matrix_exponentiator),
    .matrix_exponentiator_data_in_j_enable (data_in_j_enable_matrix_exponentiator),
    .matrix_exponentiator_data_out_i_enable(data_out_i_enable_matrix_exponentiator),
    .matrix_exponentiator_data_out_j_enable(data_out_j_enable_matrix_exponentiator),

    // DATA
    .matrix_exponentiator_size_i_in(size_i_in_matrix_exponentiator),
    .matrix_exponentiator_size_j_in(size_j_in_matrix_exponentiator),
    .matrix_exponentiator_data_in  (data_in_matrix_exponentiator),
    .matrix_exponentiator_data_out (data_out_matrix_exponentiator),

    // MATRIX LOGARITHM
    // CONTROL
    .matrix_logarithm_start(start_matrix_logarithm),
    .matrix_logarithm_ready(ready_matrix_logarithm),

    .matrix_logarithm_data_in_i_enable (data_in_i_enable_matrix_logarithm),
    .matrix_logarithm_data_in_j_enable (data_in_j_enable_matrix_logarithm),
    .matrix_logarithm_data_out_i_enable(data_out_i_enable_matrix_logarithm),
    .matrix_logarithm_data_out_j_enable(data_out_j_enable_matrix_logarithm),

    // DATA
    .matrix_logarithm_size_i_in(size_i_in_matrix_logarithm),
    .matrix_logarithm_size_j_in(size_j_in_matrix_logarithm),
    .matrix_logarithm_data_in  (data_in_matrix_logarithm),
    .matrix_logarithm_data_out (data_out_matrix_logarithm)
  );

  //////////////////////////////////////////////////////////////////////////////
  // SCALAR
  //////////////////////////////////////////////////////////////////////////////

  // SCALAR COSH
  accelerator_scalar_cosh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_cosh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_scalar_cosh),
    .READY(ready_scalar_cosh),

    // DATA
    .DATA_IN (data_in_scalar_cosh),
    .DATA_OUT(data_out_scalar_cosh)
  );

  // SCALAR SINH
  accelerator_scalar_sinh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_sinh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_scalar_sinh),
    .READY(ready_scalar_sinh),

    // DATA
    .DATA_IN (data_in_scalar_sinh),
    .DATA_OUT(data_out_scalar_sinh)
  );

  // SCALAR TANH
  accelerator_scalar_tanh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_tanh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_scalar_tanh),
    .READY(ready_scalar_tanh),

    // DATA
    .DATA_IN (data_in_scalar_tanh),
    .DATA_OUT(data_out_scalar_tanh)
  );

  // SCALAR EXPONENTIATOR
  accelerator_scalar_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_exponentiator_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_scalar_exponentiator),
    .READY(ready_scalar_exponentiator),

    // DATA
    .DATA_IN (data_in_scalar_exponentiator),
    .DATA_OUT(data_out_scalar_exponentiator)
  );

  // SCALAR LOGARITHM
  accelerator_scalar_logarithm_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_scalar_logarithm_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_scalar_logarithm),
    .READY(ready_scalar_logarithm),

    // DATA
    .DATA_IN (data_in_scalar_logarithm),
    .DATA_OUT(data_out_scalar_logarithm)
  );

  //////////////////////////////////////////////////////////////////////////////
  // VECTOR
  //////////////////////////////////////////////////////////////////////////////

  // VECTOR COSH
  accelerator_vector_cosh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_vector_cosh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_vector_cosh),
    .READY(ready_vector_cosh),

    .DATA_IN_ENABLE (data_in_enable_vector_cosh),
    .DATA_OUT_ENABLE(data_out_enable_vector_cosh),

    // DATA
    .SIZE_IN (size_in_vector_cosh),
    .DATA_IN (data_in_vector_cosh),
    .DATA_OUT(data_out_vector_cosh)
  );

  // VECTOR SINH
  accelerator_vector_sinh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_vector_sinh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_vector_sinh),
    .READY(ready_vector_sinh),

    .DATA_IN_ENABLE (data_in_enable_vector_sinh),
    .DATA_OUT_ENABLE(data_out_enable_vector_sinh),

    // DATA
    .SIZE_IN (size_in_vector_sinh),
    .DATA_IN (data_in_vector_sinh),
    .DATA_OUT(data_out_vector_sinh)
  );

  // VECTOR TANH
  accelerator_vector_tanh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_vector_tanh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_vector_tanh),
    .READY(ready_vector_tanh),

    .DATA_IN_ENABLE (data_in_enable_vector_tanh),
    .DATA_OUT_ENABLE(data_out_enable_vector_tanh),

    // DATA
    .SIZE_IN (size_in_vector_tanh),
    .DATA_IN (data_in_vector_tanh),
    .DATA_OUT(data_out_vector_tanh)
  );

  // VECTOR EXPONENTIATOR
  accelerator_vector_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_vector_exponentiator_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_vector_exponentiator),
    .READY(ready_vector_exponentiator),

    .DATA_IN_ENABLE (data_in_enable_vector_exponentiator),
    .DATA_OUT_ENABLE(data_out_enable_vector_exponentiator),

    // DATA
    .SIZE_IN (size_in_vector_exponentiator),
    .DATA_IN (data_in_vector_exponentiator),
    .DATA_OUT(data_out_vector_exponentiator)
  );

  // VECTOR LOGARITHM
  accelerator_vector_logarithm_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_vector_logarithm_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_vector_logarithm),
    .READY(ready_vector_logarithm),

    .DATA_IN_ENABLE (data_in_enable_vector_logarithm),
    .DATA_OUT_ENABLE(data_out_enable_vector_logarithm),

    // DATA
    .SIZE_IN (size_in_vector_logarithm),
    .DATA_IN (data_in_vector_logarithm),
    .DATA_OUT(data_out_vector_logarithm)
  );

  //////////////////////////////////////////////////////////////////////////////
  // MATRIX
  //////////////////////////////////////////////////////////////////////////////

  // MATRIX COSH
  accelerator_matrix_cosh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_matrix_cosh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_matrix_cosh),
    .READY(ready_matrix_cosh),

    .DATA_IN_I_ENABLE (data_in_i_enable_matrix_cosh),
    .DATA_IN_J_ENABLE (data_in_j_enable_matrix_cosh),
    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_cosh),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_cosh),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_cosh),
    .SIZE_J_IN(size_j_in_matrix_cosh),
    .DATA_IN  (data_in_matrix_cosh),
    .DATA_OUT (data_out_matrix_cosh)
  );

  // MATRIX SINH
  accelerator_matrix_sinh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_matrix_sinh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_matrix_sinh),
    .READY(ready_matrix_sinh),

    .DATA_IN_I_ENABLE (data_in_i_enable_matrix_sinh),
    .DATA_IN_J_ENABLE (data_in_j_enable_matrix_sinh),
    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_sinh),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_sinh),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_sinh),
    .SIZE_J_IN(size_j_in_matrix_sinh),
    .DATA_IN  (data_in_matrix_sinh),
    .DATA_OUT (data_out_matrix_sinh)
  );

  // MATRIX TANH
  accelerator_matrix_tanh_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_matrix_tanh_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_matrix_tanh),
    .READY(ready_matrix_tanh),

    .DATA_IN_I_ENABLE (data_in_i_enable_matrix_tanh),
    .DATA_IN_J_ENABLE (data_in_j_enable_matrix_tanh),
    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_tanh),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_tanh),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_tanh),
    .SIZE_J_IN(size_j_in_matrix_tanh),
    .DATA_IN  (data_in_matrix_tanh),
    .DATA_OUT (data_out_matrix_tanh)
  );

  // MATRIX EXPONENTIATOR
  accelerator_matrix_exponentiator_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_matrix_exponentiator_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_matrix_exponentiator),
    .READY(ready_matrix_exponentiator),

    .DATA_IN_I_ENABLE (data_in_i_enable_matrix_exponentiator),
    .DATA_IN_J_ENABLE (data_in_j_enable_matrix_exponentiator),
    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_exponentiator),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_exponentiator),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_exponentiator),
    .SIZE_J_IN(size_j_in_matrix_exponentiator),
    .DATA_IN  (data_in_matrix_exponentiator),
    .DATA_OUT (data_out_matrix_exponentiator)
  );

  // MATRIX LOGARITHM
  accelerator_matrix_logarithm_function #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_matrix_logarithm_function (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_matrix_logarithm),
    .READY(ready_matrix_logarithm),

    .DATA_IN_I_ENABLE (data_in_i_enable_matrix_logarithm),
    .DATA_IN_J_ENABLE (data_in_j_enable_matrix_logarithm),
    .DATA_OUT_I_ENABLE(data_out_i_enable_matrix_logarithm),
    .DATA_OUT_J_ENABLE(data_out_j_enable_matrix_logarithm),

    // DATA
    .SIZE_I_IN(size_i_in_matrix_logarithm),
    .SIZE_J_IN(size_j_in_matrix_logarithm),
    .DATA_IN  (data_in_matrix_logarithm),
    .DATA_OUT (data_out_matrix_logarithm)
  );

endmodule
