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

// Share numeric constants, operand types and arithmetic operations across the datapath.
package model_arithmetic_verilog_pkg;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Sample and dimension widths in bits.
  parameter DATA_SIZE = 64;
  parameter CONTROL_SIZE = 4;

  // Small integers at the dimension counter width.
  localparam logic [CONTROL_SIZE-1:0] ZERO_CONTROL = 0;
  localparam logic [CONTROL_SIZE-1:0] ONE_CONTROL = 1;
  localparam logic [CONTROL_SIZE-1:0] TWO_CONTROL = 2;
  localparam logic [CONTROL_SIZE-1:0] THREE_CONTROL = 3;
  localparam logic [CONTROL_SIZE-1:0] FOUR_CONTROL = 4;
  localparam logic [CONTROL_SIZE-1:0] FIVE_CONTROL = 5;

  // Unsigned operand encodings from zero through five.
  localparam logic [DATA_SIZE-1:0] ZERO_UDATA = 0;
  localparam logic [DATA_SIZE-1:0] ONE_UDATA = 1;
  localparam logic [DATA_SIZE-1:0] TWO_UDATA = 2;
  localparam logic [DATA_SIZE-1:0] THREE_UDATA = 3;
  localparam logic [DATA_SIZE-1:0] FOUR_UDATA = 4;
  localparam logic [DATA_SIZE-1:0] FIVE_UDATA = 5;

  // Word patterns for nonnegative signed operands.
  localparam logic [DATA_SIZE-1:0] ZERO_SDATA = 0;
  localparam logic [DATA_SIZE-1:0] ONE_SDATA = 1;
  localparam logic [DATA_SIZE-1:0] TWO_SDATA = 2;
  localparam logic [DATA_SIZE-1:0] THREE_SDATA = 3;
  localparam logic [DATA_SIZE-1:0] FOUR_SDATA = 4;
  localparam logic [DATA_SIZE-1:0] FIVE_SDATA = 5;

  // Real-valued counterparts of the encoded operands.
  localparam real ZERO_REAL = 0.0;
  localparam real ONE_REAL = 1.0;
  localparam real TWO_REAL = 2.0;
  localparam real THREE_REAL = 3.0;
  localparam real FOUR_REAL = 4.0;
  localparam real FIVE_REAL = 5.0;

  // Binary64 encodings of the small integer constants.
  localparam logic [DATA_SIZE-1:0] ZERO_DATA = 64'h0000000000000000;
  localparam logic [DATA_SIZE-1:0] ONE_DATA = 64'h3ff0000000000000;
  localparam logic [DATA_SIZE-1:0] TWO_DATA = 64'h4000000000000000;
  localparam logic [DATA_SIZE-1:0] THREE_DATA = 64'h4008000000000000;
  localparam logic [DATA_SIZE-1:0] FOUR_DATA = 64'h4010000000000000;
  localparam logic [DATA_SIZE-1:0] FIVE_DATA = 64'h4014000000000000;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Store one data word at each packed vector position.
  typedef logic [CONTROL_SIZE-1:0][DATA_SIZE-1:0] vector_buffer_t;
  // Pack the column index into the fastest varying position.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] matrix_buffer_t;
  // Pack the innermost tensor axis contiguously.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] tensor_buffer_t;
  // Flatten four indices with the last coordinate varying fastest.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE*CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] array4_buffer_t;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Packed buffers store the last index contiguously.
  function automatic int matrix_index(input int i,  // Outermost packed index.
                                      input int j);
    return i * CONTROL_SIZE + j;
  endfunction

  function automatic int tensor_index(input int i,  // Outermost packed index.
                                      input int j,  // Second packed index.
                                      input int k);
    return matrix_index(i, j) * CONTROL_SIZE + k;
  endfunction

  function automatic int array4_index(input int i,  // Outermost packed index.
                                      input int j,  // Second packed index.
                                      input int k,  // Third packed index.
                                      input int l);
    return tensor_index(i, j, k) * CONTROL_SIZE + l;
  endfunction

  // NUMERIC_STD.RESIZE preserves the sign bit when narrowing a signed word.
  function automatic logic signed [DATA_SIZE/2-1:0] signed_half(
    input logic [DATA_SIZE-1:0] value  /* Source operand. */);
    return {value[DATA_SIZE-1], value[DATA_SIZE/2-2:0]};
  endfunction

  // Convert the signed high word and unsigned low word separately. Integer
  // conversions of real values are limited to 32 bits on some simulators.
  function automatic real fixed_to_real(input logic [63:0] value  /* Source operand. */);
    // Separate the signed high half from the unsigned low half.
    real high_word;
    real low_word;
    high_word = $itor($signed(value[63:32]));
    low_word  = $itor({1'b0, value[31:1]}) * 2.0 + $itor({31'b0, value[0]});
    return high_word * 4294967296.0 + low_word;
  endfunction

  // IEEE fixed_pkg rounds ties to even and saturates on overflow.
  function automatic logic [DATA_SIZE-1:0] fixed_result(input real value  /* Source operand. */);
    // Split the rounded value into high and low words for conversion.
    real    base_value;
    real    high_word;
    real    low_word;
    longint rounded;
    if (value >= 2.0 ** (DATA_SIZE - 1)) return {1'b0, {(DATA_SIZE - 1) {1'b1}}};
    if (value <= -(2.0 ** (DATA_SIZE - 1))) return {1'b1, {(DATA_SIZE - 1) {1'b0}}};
    base_value     = $floor(value);
    high_word      = $floor(base_value / 4294967296.0);
    low_word       = base_value - high_word * 4294967296.0;
    rounded[63:32] = $rtoi(high_word);
    rounded[31:0]  = ($rtoi(low_word / 2.0) << 1) | $rtoi(low_word - 2.0 * $floor(low_word / 2.0));
    if (value - base_value > 0.5 || (value - base_value == 0.5 && rounded[0])) rounded++;
    return rounded;
  endfunction

  // Match IEEE float_pkg.to_real for metavalues, zeros and special values.
  function automatic real float_to_real(input logic [63:0] value  /* Source operand. */);
    if (^value === 1'bx || value[62:0] == 0) return 0.0;
    if (&value[62:52]) begin
      if (|value[51:0]) return 0.0;
      return $bitstoreal({value[63], 63'h7fefffffffffffff});
    end
    return $bitstoreal(value);
  endfunction

  // IEEE math_real.UNIFORM, with both seeds carried between samples.
  function automatic logic [64:0] uniform_sample(input integer seed1,  // First random stream state.
                                                 input integer seed2);
    // Update each random stream before combining the seeds.
    integer k;
    integer z;
    k     = seed1 / 53668;
    seed1 = 40014 * (seed1 - k * 53668) - k * 12211;
    if (seed1 < 0) seed1 += 2147483563;
    k     = seed2 / 52774;
    seed2 = 40692 * (seed2 - k * 52774) - k * 3791;
    if (seed2 < 0) seed2 += 2147483399;
    z = seed1 - seed2;
    if (z < 1) z += 2147483562;
    return {seed1, seed2, z * 4.656613e-10 > 0.5};
  endfunction

  // Add or subtract integer operands.
  function automatic logic [DATA_SIZE-1:0] function_scalar_integer_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    if (operation == 1'b1) begin
      scalar_output = $signed(scalar_a_input) - $signed(scalar_b_input);
    end else begin
      scalar_output = $signed(scalar_a_input) + $signed(scalar_b_input);
    end

    return scalar_output;

  endfunction

  // Multiply integer operands.
  function automatic logic [DATA_SIZE-1:0] function_scalar_integer_multiplier(
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = signed_half(scalar_a_input) * signed_half(scalar_b_input);

    return scalar_output;

  endfunction

  // Divide integer operands.
  function automatic logic [DATA_SIZE-1:0] function_scalar_integer_divider(
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $signed(scalar_a_input) / $signed(scalar_b_input);

    return scalar_output;

  endfunction

  // Add or subtract integer vector operands element by element.
  function automatic vector_buffer_t function_vector_integer_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      if (operation == 1'b1) begin
        vector_output[i] = $signed(vector_a_input[i]) - $signed(vector_b_input[i]);
      end else begin
        vector_output[i] = $signed(vector_a_input[i]) + $signed(vector_b_input[i]);
      end
    end

    return vector_output;

  endfunction

  // Multiply integer vector operands element by element.
  function automatic vector_buffer_t function_vector_integer_multiplier(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] =  // Match sign-preserving truncation before multiplying.
        signed_half(vector_a_input[i]) * signed_half(vector_b_input[i]);
    end

    return vector_output;

  endfunction

  // Divide integer vector operands element by element.
  function automatic vector_buffer_t function_vector_integer_divider(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $signed(vector_a_input[i]) / $signed(vector_b_input[i]);
    end

    return vector_output;

  endfunction

  // Add or subtract integer matrix operands element by element.
  function automatic matrix_buffer_t function_matrix_integer_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        if (operation == 1'b1) begin
          matrix_output[matrix_index(i, j)] = $signed(matrix_a_input[matrix_index(i, j)]) -
            $signed(matrix_b_input[matrix_index(i, j)]);
        end else begin
          matrix_output[matrix_index(i, j)] = $signed(matrix_a_input[matrix_index(i, j)]) +
            $signed(matrix_b_input[matrix_index(i, j)]);
        end
      end
    end

    return matrix_output;

  endfunction

  // Multiply integer matrix operands element by element.
  function automatic matrix_buffer_t function_matrix_integer_multiplier(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = signed_half(matrix_a_input[matrix_index(i, j)]) *
          // Narrow both factors to half width before multiplication.
          signed_half(matrix_b_input[matrix_index(i, j)]);
      end
    end

    return matrix_output;

  endfunction

  // Divide integer matrix operands element by element.
  function automatic matrix_buffer_t function_matrix_integer_divider(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $signed(matrix_a_input[matrix_index(i, j)]) /
          $signed(matrix_b_input[matrix_index(i, j)]);
      end
    end

    return matrix_output;

  endfunction

  // Add or subtract integer tensor operands element by element.
  function automatic tensor_buffer_t function_tensor_integer_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          if (operation == 1'b1) begin
            tensor_output[tensor_index(i, j, k)] = $signed(tensor_a_input[tensor_index(i, j, k)]) -
              $signed(tensor_b_input[tensor_index(i, j, k)]);
          end else begin
            tensor_output[tensor_index(i, j, k)] = $signed(tensor_a_input[tensor_index(i, j, k)]) +
              $signed(tensor_b_input[tensor_index(i, j, k)]);
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Multiply integer tensor operands element by element.
  function automatic tensor_buffer_t function_tensor_integer_multiplier(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = signed_half(tensor_a_input[tensor_index(i, j, k)]) *
            // Narrow both factors to half width before multiplication.
            signed_half(tensor_b_input[tensor_index(i, j, k)]);
        end
      end
    end

    return tensor_output;

  endfunction

  // Divide integer tensor operands element by element.
  function automatic tensor_buffer_t function_tensor_integer_divider(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = $signed(tensor_a_input[tensor_index(i, j, k)]) /
            $signed(tensor_b_input[tensor_index(i, j, k)]);
        end
      end
    end

    return tensor_output;

  endfunction

  // Accumulate the contribution of the current time step to the bias.
  function automatic logic [DATA_SIZE-1:0] function_scalar_float_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    if (operation == 1'b1) begin
      scalar_output = $realtobits(float_to_real(scalar_a_input) - float_to_real(scalar_b_input));
    end else begin
      scalar_output = $realtobits(float_to_real(scalar_a_input) + float_to_real(scalar_b_input));
    end

    return scalar_output;

  endfunction

  // Multiply floating-point operands.
  function automatic logic [DATA_SIZE-1:0] function_scalar_float_multiplier(
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits(float_to_real(scalar_a_input) * float_to_real(scalar_b_input));

    return scalar_output;

  endfunction

  // Divide floating-point operands.
  function automatic logic [DATA_SIZE-1:0] function_scalar_float_divider(
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits(float_to_real(scalar_a_input) / float_to_real(scalar_b_input));

    return scalar_output;

  endfunction

  // Add or subtract floating-point vector operands element by element.
  function automatic vector_buffer_t function_vector_float_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      if (operation == 1'b1) begin
        vector_output[i] = $realtobits(float_to_real(vector_a_input[i]) - float_to_real(vector_b_input[i]));
      end else begin
        vector_output[i] = $realtobits(float_to_real(vector_a_input[i]) + float_to_real(vector_b_input[i]));
      end
    end

    return vector_output;

  endfunction

  // Multiply floating-point vector operands element by element.
  function automatic vector_buffer_t function_vector_float_multiplier(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits(float_to_real(vector_a_input[i]) * float_to_real(vector_b_input[i]));
    end

    return vector_output;

  endfunction

  // Divide floating-point vector operands element by element.
  function automatic vector_buffer_t function_vector_float_divider(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits(float_to_real(vector_a_input[i]) / float_to_real(vector_b_input[i]));
    end

    return vector_output;

  endfunction

  // Add or subtract floating-point matrix operands element by element.
  function automatic matrix_buffer_t function_matrix_float_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        if (operation == 1'b1) begin
          matrix_output[matrix_index(i, j)] = $realtobits(
            float_to_real(matrix_a_input[matrix_index(i, j)]) - float_to_real(matrix_b_input[matrix_index(i, j)]));
        end else begin
          matrix_output[matrix_index(i, j)] = $realtobits(
            float_to_real(matrix_a_input[matrix_index(i, j)]) + float_to_real(matrix_b_input[matrix_index(i, j)]));
        end
      end
    end

    return matrix_output;

  endfunction

  // Multiply floating-point matrix operands element by element.
  function automatic matrix_buffer_t function_matrix_float_multiplier(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits(
          float_to_real(matrix_a_input[matrix_index(i, j)]) * float_to_real(matrix_b_input[matrix_index(i, j)]));
      end
    end

    return matrix_output;

  endfunction

  // Divide floating-point matrix operands element by element.
  function automatic matrix_buffer_t function_matrix_float_divider(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits(
          float_to_real(matrix_a_input[matrix_index(i, j)]) / float_to_real(matrix_b_input[matrix_index(i, j)]));
      end
    end

    return matrix_output;

  endfunction

  // Add or subtract floating-point tensor operands element by element.
  function automatic tensor_buffer_t function_tensor_float_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          if (operation == 1'b1) begin
            tensor_output[tensor_index(
              i, j, k
            )] = $realtobits(
              float_to_real(
                tensor_a_input[tensor_index(i, j, k)]
              ) - float_to_real(
                tensor_b_input[tensor_index(i, j, k)]
              )
            );
          end else begin
            tensor_output[tensor_index(
              i, j, k
            )] = $realtobits(
              float_to_real(
                tensor_a_input[tensor_index(i, j, k)]
              ) + float_to_real(
                tensor_b_input[tensor_index(i, j, k)]
              )
            );
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Multiply floating-point tensor operands element by element.
  function automatic tensor_buffer_t function_tensor_float_multiplier(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = $realtobits(float_to_real(tensor_a_input[tensor_index(i, j, k)]) *
                                                             float_to_real(tensor_b_input[tensor_index(i, j, k)]));
        end
      end
    end

    return tensor_output;

  endfunction

  // Divide floating-point tensor operands element by element.
  function automatic tensor_buffer_t function_tensor_float_divider(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = $realtobits(float_to_real(tensor_a_input[tensor_index(i, j, k)]) /
                                                             float_to_real(tensor_b_input[tensor_index(i, j, k)]));
        end
      end
    end

    return tensor_output;

  endfunction

  // Add or subtract fixed-point operands.
  function automatic logic [DATA_SIZE-1:0] function_scalar_fixed_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    if (operation == 1'b1) begin
      scalar_output = fixed_result(fixed_to_real(scalar_a_input) - fixed_to_real(scalar_b_input));
    end else begin
      scalar_output = fixed_result(fixed_to_real(scalar_a_input) + fixed_to_real(scalar_b_input));
    end

    return scalar_output;

  endfunction

  // Multiply fixed-point operands.
  function automatic logic [DATA_SIZE-1:0] function_scalar_fixed_multiplier(
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = fixed_result(fixed_to_real(scalar_a_input) * fixed_to_real(scalar_b_input));

    return scalar_output;

  endfunction

  // Divide fixed-point operands.
  function automatic logic [DATA_SIZE-1:0] function_scalar_fixed_divider(
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = fixed_result(fixed_to_real(scalar_a_input) / fixed_to_real(scalar_b_input));

    return scalar_output;

  endfunction

  function automatic vector_buffer_t function_vector_fixed_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      if (operation == 1'b1) begin
        vector_output[i] = fixed_result(fixed_to_real(vector_a_input[i]) - fixed_to_real(vector_b_input[i]));
      end else begin
        vector_output[i] = fixed_result(fixed_to_real(vector_a_input[i]) + fixed_to_real(vector_b_input[i]));
      end
    end

    return vector_output;

  endfunction

  function automatic vector_buffer_t function_vector_fixed_multiplier(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = fixed_result(fixed_to_real(vector_a_input[i]) * fixed_to_real(vector_b_input[i]));
    end

    return vector_output;

  endfunction

  function automatic vector_buffer_t function_vector_fixed_divider(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = fixed_result(fixed_to_real(vector_a_input[i]) / fixed_to_real(vector_b_input[i]));
    end

    return vector_output;

  endfunction

  function automatic matrix_buffer_t function_matrix_fixed_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        if (operation == 1'b1) begin
          matrix_output[matrix_index(i, j)] = fixed_result(
            fixed_to_real(matrix_a_input[matrix_index(i, j)]) - fixed_to_real(matrix_b_input[matrix_index(i, j)]));
        end else begin
          matrix_output[matrix_index(i, j)] = fixed_result(
            fixed_to_real(matrix_a_input[matrix_index(i, j)]) + fixed_to_real(matrix_b_input[matrix_index(i, j)]));
        end
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer_t function_matrix_fixed_multiplier(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = fixed_result(
          fixed_to_real(matrix_a_input[matrix_index(i, j)]) * fixed_to_real(matrix_b_input[matrix_index(i, j)]));
      end
    end

    return matrix_output;

  endfunction

  function automatic matrix_buffer_t function_matrix_fixed_divider(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = fixed_result(
          fixed_to_real(matrix_a_input[matrix_index(i, j)]) / fixed_to_real(matrix_b_input[matrix_index(i, j)]));
      end
    end

    return matrix_output;

  endfunction

  function automatic tensor_buffer_t function_tensor_fixed_adder(
    input logic operation,  // Select addition or subtraction.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          if (operation == 1'b1) begin
            tensor_output[tensor_index(
              i, j, k
            )] = fixed_result(
              fixed_to_real(
                tensor_a_input[tensor_index(i, j, k)]
              ) - fixed_to_real(
                tensor_b_input[tensor_index(i, j, k)])
            );
          end else begin
            tensor_output[tensor_index(
              i, j, k
            )] = fixed_result(
              fixed_to_real(
                tensor_a_input[tensor_index(i, j, k)]
              ) + fixed_to_real(
                tensor_b_input[tensor_index(i, j, k)])
            );
          end
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic tensor_buffer_t function_tensor_fixed_multiplier(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = fixed_result(fixed_to_real(tensor_a_input[tensor_index(i, j, k)]) *
                                                              fixed_to_real(tensor_b_input[tensor_index(i, j, k)]));
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic tensor_buffer_t function_tensor_fixed_divider(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = fixed_result(fixed_to_real(tensor_a_input[tensor_index(i, j, k)]) /
                                                              fixed_to_real(tensor_b_input[tensor_index(i, j, k)]));
        end
      end
    end

    return tensor_output;

  endfunction

  function automatic logic [DATA_SIZE-1:0] scalar_randomness_generation(
    input integer seed1_in,  // First random stream state.
    input integer seed2_in);
    integer                 seed1;
    integer                 seed2;
    logic                   r;
    logic   [DATA_SIZE-1:0] random_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int m = 0; m < DATA_SIZE; m++) begin
      {seed1, seed2, r} = uniform_sample(seed1, seed2);

      random_sample[m] = r;
    end

    return random_sample;

  endfunction

  function automatic vector_buffer_t vector_randomness_generation(
    input integer data_l_in,  // Random sample count along L.
    input integer seed1_in,  // First random stream state.
    input integer seed2_in);
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    vector_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int l = 0; l < data_l_in; l++) begin
      for (int m = 0; m < DATA_SIZE; m++) begin
        {seed1, seed2, r} = uniform_sample(seed1, seed2);

        word_sample[m] = r;
      end
      random_sample[l] = word_sample;
    end

    return random_sample;

  endfunction

  function automatic matrix_buffer_t matrix_randomness_generation(
    input integer data_i_in,  // Random sample count along I.
    input integer data_j_in,  // Random sample count along J.
    input integer seed1_in,  // First random stream state.
    input integer seed2_in);
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    matrix_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int i = 0; i < data_i_in; i++) begin
      for (int j = 0; j < data_j_in; j++) begin
        for (int m = 0; m < DATA_SIZE; m++) begin
          {seed1, seed2, r} = uniform_sample(seed1, seed2);

          word_sample[m] = r;
        end
        random_sample[matrix_index(i, j)] = word_sample;
      end
    end

    return random_sample;

  endfunction

  function automatic tensor_buffer_t tensor_randomness_generation(
    input integer data_i_in,  // Random sample count along I.
    input integer data_j_in,  // Random sample count along J.
    input integer data_k_in,  // Random sample count along K.
    input integer seed1_in,  // First random stream state.
    input integer seed2_in);
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    tensor_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int i = 0; i < data_i_in; i++) begin
      for (int j = 0; j < data_j_in; j++) begin
        for (int k = 0; k < data_k_in; k++) begin
          for (int m = 0; m < DATA_SIZE; m++) begin
            {seed1, seed2, r} = uniform_sample(seed1, seed2);

            word_sample[m] = r;
          end
          random_sample[tensor_index(i, j, k)] = word_sample;
        end
      end
    end

    return random_sample;

  endfunction

endpackage : model_arithmetic_verilog_pkg
