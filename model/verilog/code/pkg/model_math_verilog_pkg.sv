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

// Collect the mathematical interfaces used by scalar and multidimensional operators.
package model_math_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Reserve space for both halves of an augmented row.
  typedef logic [2*CONTROL_SIZE-1:0][DATA_SIZE-1:0] augmented_vector_buffer_t;
  // Store the input and identity matrices side by side for elimination.
  typedef logic [2*CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] augmented_matrix_buffer_t;

  function automatic int augmented_index(input int i,  // Outermost packed index.
                                         input int j);
    return 2 * CONTROL_SIZE * i + j;
  endfunction

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Reduce the innermost sample axis by addition.
  function automatic logic [DATA_SIZE-1:0] function_scalar_summation(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input vector_buffer_t scalar_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int t = 0; t < length_in; t++) begin
      scalar_output = function_scalar_float_adder(1'b0, scalar_output, scalar_input[t]);
    end

    return scalar_output;

  endfunction

  // Return a running dot product for each prefix of the two operands.
  function automatic vector_buffer_t function_dot_product(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < length_in; i++) begin
      scalar_operation_int = function_scalar_float_multiplier(vector_a_input[i], vector_b_input[i]);

      vector_output[i] =
        function_scalar_float_adder(1'b0, scalar_operation_int, i == 0 ? ZERO_DATA : vector_output[i-1]);
    end

    return vector_output;

  endfunction

  // Accumulate products at complementary indices for each output position.
  function automatic vector_buffer_t function_vector_convolution(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < length_in; i++) begin
      vector_output[i] = ZERO_DATA;  // Start a new convolution sum.

      for (int m = 0; m <= i; m++) begin
        scalar_operation_int = function_scalar_float_multiplier(vector_a_input[m], vector_b_input[i-m]);

        vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
      end
    end

    return vector_output;

  endfunction

  // Normalize each prefix dot product using the corresponding operand norms.
  function automatic vector_buffer_t function_vector_cosine_similarity(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Running dot product and squared norms of the vector prefixes.
    logic           [DATA_SIZE-1:0] dot;
    logic           [DATA_SIZE-1:0] norm_a;
    logic           [DATA_SIZE-1:0] norm_b;
    logic           [DATA_SIZE-1:0] denominator;
    vector_buffer_t                 vector_output;

    // Prefix results support streaming. Empty memory rows have zero similarity.
    dot           = ZERO_DATA;
    norm_a        = ZERO_DATA;
    norm_b        = ZERO_DATA;
    vector_output = '0;
    for (int i = 0; i < length_in; i++) begin
      dot =
        function_scalar_float_adder(1'b0, dot, function_scalar_float_multiplier(vector_a_input[i], vector_b_input[i]));
      norm_a = function_scalar_float_adder(1'b0, norm_a,
                                           function_scalar_float_multiplier(vector_a_input[i], vector_a_input[i]));
      norm_b = function_scalar_float_adder(1'b0, norm_b,
                                           function_scalar_float_multiplier(vector_b_input[i], vector_b_input[i]));
      if (norm_a == norm_b) begin
        denominator = norm_a;
      end else begin
        denominator = function_scalar_float_multiplier(function_scalar_sqrt(norm_a), function_scalar_sqrt(norm_b));
      end
      if (denominator != ZERO_DATA) begin
        vector_output[i] = function_scalar_float_divider(dot, denominator);  // Nonzero norm product.
      end
    end

    return vector_output;
  endfunction

  // Recover each component magnitude from its squared value.
  function automatic vector_buffer_t function_vector_module(
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input vector_buffer_t vector_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < length_in; i++) begin
      scalar_operation_int = function_scalar_float_multiplier(vector_input[i], vector_input[i]);

      vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
    end

    for (int i = 0; i < length_in; i++) begin
      vector_output[i] = function_scalar_sqrt(  /* Squared sample. */ vector_output[i]);  // Component magnitude.
    end

    return vector_output;

  endfunction

  // Reduce the innermost sample axis by multiplication.
  function automatic vector_buffer_t function_vector_multiplication(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input matrix_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = ONE_DATA;  // Multiplicative identity.
    end

    for (int i = 0; i < size_in; i++) begin
      for (int t = 0; t < length_in; t++) begin
        vector_output[i] =  // Product across samples.
          function_scalar_float_multiplier(vector_output[i], vector_input[matrix_index(i, t)]);
      end
    end

    return vector_output;

  endfunction

  // Reduce the innermost sample axis by addition.
  function automatic vector_buffer_t function_vector_summation(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input matrix_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < size_in; i++) begin
      for (int t = 0; t < length_in; t++) begin
        vector_output[i] =  // Reduce across samples.
          function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, t)]);
      end
    end

    return vector_output;
  endfunction

  // Accumulate products at complementary indices for each output position.
  function automatic matrix_buffer_t function_matrix_convolution(
    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Active extent of I for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Active extent of J for operand A.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Active extent of I for operand B.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Active extent of J for operand B.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;  // Start a new convolution sum.

        for (int m = 0; m <= i; m++) begin
          for (int n = 0; n <= j; n++) begin
            scalar_operation_int = function_scalar_float_multiplier(matrix_a_input[matrix_index(m, n)],
                                                                    matrix_b_input[matrix_index(i-m, j-n)]);

            matrix_output[matrix_index(i, j)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  // Convolve a matrix with the active vector samples.
  function automatic vector_buffer_t function_matrix_vector_convolution(
    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Active extent of I for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Active extent of J for operand A.
    input logic [CONTROL_SIZE-1:0] size_b_in,  // Active extent of B.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      vector_output[i] = ZERO_DATA;  // Start a new convolution sum.

      for (int j = 0; j < size_a_j_in; j++) begin
        for (int m = 0; m <= i; m++) begin
          for (int n = 0; n <= j; n++) begin
            scalar_operation_int =
              function_scalar_float_multiplier(matrix_a_input[matrix_index(m, n)], vector_b_input[j-n]);

            vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
          end
        end
      end
    end

    return vector_output;

  endfunction

  // Apply elimination to obtain the inverse of each active square matrix.
  function automatic matrix_buffer_t function_matrix_inverse(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Pivot search and row exchange workspace.
    integer                                   n;
    matrix_buffer_t                           matrix_output;
    augmented_vector_buffer_t                 vector_in_int;
    augmented_matrix_buffer_t                 matrix_in_int;
    logic                     [DATA_SIZE-1:0] scalar_ratio_int;
    logic                     [DATA_SIZE-1:0] scalar_sum_int;

    if (size_i_in != size_j_in) return 'x;

    // Augmenting Identity Matrix of Order SIZE_IN
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_in_int[augmented_index(i, j)] = matrix_input[matrix_index(i, j)];

        if (i == j) begin
          matrix_in_int[augmented_index(i, j+int'(size_j_in))] = ONE_DATA;  // Identity diagonal.
        end else begin
          matrix_in_int[augmented_index(i, j+int'(size_j_in))] = ZERO_DATA;  // Off-diagonal term.
        end
      end
    end

    for (int i = 0; i < size_i_in; i++) begin
      // Search the reduced matrix. A singular matrix has no inverse.
      n = i;
      while (n < size_i_in && (matrix_in_int[augmented_index(
        n, i
      )] << 1) == ZERO_DATA) begin
        n = n + 1;
      end
      if (n == int'(size_i_in)) return 'x;
      if (n != i) begin
        for (int j = 0; j < 2 * size_j_in; j++) begin
          vector_in_int[j]                     = matrix_in_int[augmented_index(i, j)];
          matrix_in_int[augmented_index(i, j)] = matrix_in_int[augmented_index(n, j)];
          matrix_in_int[augmented_index(n, j)] = vector_in_int[j];
        end
      end

      // Applying Gauss Jordan Elimination
      for (int j = 0; j < size_j_in; j++) begin
        if (i != j) begin
          scalar_ratio_int =
            function_scalar_float_divider(matrix_in_int[augmented_index(j, i)], matrix_in_int[augmented_index(i, i)]);

          for (int m = 0; m < 2 * size_j_in; m++) begin
            scalar_sum_int = function_scalar_float_multiplier(scalar_ratio_int, matrix_in_int[augmented_index(i, m)]);

            matrix_in_int[augmented_index(j, m)] =
              function_scalar_float_adder(1'b1, matrix_in_int[augmented_index(j, m)], scalar_sum_int);
          end
        end
      end
    end

    // Row Operation to Make Principal Diagonal to 1
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = int'(size_j_in); j < 2 * size_j_in; j++) begin
        matrix_in_int[augmented_index(i, j)] =  // Scale the inverse half of each row by the diagonal pivot.
          function_scalar_float_divider(matrix_in_int[augmented_index(i, j)], matrix_in_int[augmented_index(i, i)]);
      end
    end

    // Output
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = matrix_in_int[augmented_index(i, j+int'(size_j_in))];
      end
    end

    return matrix_output;

  endfunction

  // Reduce the innermost sample axis by multiplication.
  function automatic matrix_buffer_t function_matrix_multiplication(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input tensor_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = ONE_DATA;  // Multiplicative identity.
      end
    end

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int t = 0; t < length_in; t++) begin
          matrix_output[matrix_index(i, j)] =  // Accumulate the product across the innermost dimension.
            function_scalar_float_multiplier(matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, t)]);
        end
      end
    end

    return matrix_output;

  endfunction

  // Accumulate products over the shared operand dimension.
  function automatic matrix_buffer_t function_matrix_product(
    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Active extent of I for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Active extent of J for operand A.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Active extent of I for operand B.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Active extent of J for operand B.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;  // Initialize the inner product.

        for (int m = 0; m < size_a_j_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(matrix_a_input[matrix_index(i, m)], matrix_b_input[matrix_index(m, j)]);

          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
        end
      end
    end

    return matrix_output;

  endfunction

  // Accumulate the product of each matrix row and the input vector.
  function automatic vector_buffer_t function_matrix_vector_product(
    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Active extent of I for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Active extent of J for operand A.
    input logic [CONTROL_SIZE-1:0] size_b_in,  // Active extent of B.
    input matrix_buffer_t matrix_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      vector_output[i] = ZERO_DATA;  // Initialize the inner product.

      for (int m = 0; m < size_a_j_in; m++) begin
        scalar_operation_int = function_scalar_float_multiplier(matrix_a_input[matrix_index(i, m)], vector_b_input[m]);

        vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
      end
    end

    return vector_output;

  endfunction

  // Form a matrix from pairwise products of vector components.
  function automatic matrix_buffer_t function_transpose_vector_product(
    input logic [CONTROL_SIZE-1:0] size_a_in,  // Active extent of A.
    input logic [CONTROL_SIZE-1:0] size_b_in,  // Active extent of B.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Outer product, one multiplication per output element.
    for (int i = 0; i < size_a_in; i++) begin
      for (int j = 0; j < size_b_in; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_multiplier(vector_a_input[i], vector_b_input[j]);
      end
    end

    return matrix_output;
  endfunction

  // Reduce the innermost sample axis by addition.
  function automatic matrix_buffer_t function_matrix_summation(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] length_in,  // Number of active samples.
    input tensor_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int t = 0; t < length_in; t++) begin
          matrix_output[matrix_index(i, j)] =  // Accumulate the contribution of the current time step to the bias.
            function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, t)]);
        end
      end
    end

    return matrix_output;

  endfunction

  // Exchange the selected indices while preserving each sample word.
  function automatic matrix_buffer_t function_matrix_transpose(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = matrix_input[matrix_index(j, i)];
      end
    end

    return matrix_output;

  endfunction

  // Accumulate products at complementary indices for each output position.
  function automatic tensor_buffer_t function_tensor_convolution(
    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Active extent of I for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Active extent of J for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_k_in,  // Active extent of K for operand A.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Active extent of I for operand B.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Active extent of J for operand B.
    input logic [CONTROL_SIZE-1:0] size_b_k_in,  // Active extent of K for operand B.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        for (int k = 0; k < size_b_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;  // Start a new convolution sum.

          for (int m = 0; m <= i; m++) begin
            for (int n = 0; n <= j; n++) begin
              for (int p = 0; p <= k; p++) begin
                scalar_operation_int = function_scalar_float_multiplier(tensor_a_input[tensor_index(m, n, p)],
                                                                        tensor_b_input[tensor_index(i-m, j-n, k-p)]);

                tensor_output[tensor_index(i, j, k)] =
                  function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
              end
            end
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Convolve the tensor slices with the supplied matrix.
  function automatic matrix_buffer_t function_tensor_matrix_convolution(
    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Active extent of I for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Active extent of J for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_k_in,  // Active extent of K for operand A.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Active extent of I for operand B.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Active extent of J for operand B.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;  // Start a new convolution sum.

        for (int k = 0; k < size_a_k_in; k++) begin
          for (int m = 0; m <= i; m++) begin
            for (int n = 0; n <= j; n++) begin
              for (int p = 0; p <= k; p++) begin
                scalar_operation_int = function_scalar_float_multiplier(tensor_a_input[tensor_index(m, n, p)],
                                                                        matrix_b_input[matrix_index(i-m, j-n)]);

                matrix_output[matrix_index(i, j)] =
                  function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
              end
            end
          end
        end
      end
    end

    return matrix_output;

  endfunction

  // Apply elimination to obtain the inverse of each active square matrix.
  function automatic tensor_buffer_t function_tensor_inverse(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t                 tensor_output;
    tensor_buffer_t                 tensor_in_int;
    vector_buffer_t                 data_interchange_in_int;
    vector_buffer_t                 data_interchange_out_int;
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    logic           [DATA_SIZE-1:0] data_quotient_int;

    // Data Inputs
    tensor_in_int = tensor_input;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          if (i == j && j == k) begin
            tensor_output[tensor_index(i, j, k)] = ONE_DATA;  // Identity diagonal.
          end else begin
            tensor_output[tensor_index(i, j, k)] = ZERO_DATA;  // Off-diagonal term.
          end
        end
      end
    end

    for (int m = 0; m < size_i_in; m++) begin
      if (tensor_in_int[tensor_index(m, m, m)] == ZERO_DATA) begin
        for (int i = 0; i < size_i_in; i++) begin
          if (tensor_in_int[tensor_index(i, m, m)] != ZERO_DATA) begin
            for (int j = 0; j < size_j_in; j++) begin
              if (tensor_in_int[tensor_index(i, j, m)] != ZERO_DATA) begin
                for (int k = 0; k < size_k_in; k++) begin
                  data_interchange_in_int[k]  = tensor_in_int[tensor_index(m, m, k)];
                  data_interchange_out_int[k] = tensor_output[tensor_index(m, m, k)];

                  tensor_in_int[tensor_index(m, m, k)] = tensor_in_int[tensor_index(i, j, k)];
                  tensor_output[tensor_index(m, m, k)] = tensor_output[tensor_index(i, j, k)];

                  tensor_in_int[tensor_index(i, j, k)] = data_interchange_in_int[k];
                  tensor_output[tensor_index(i, j, k)] = data_interchange_out_int[k];
                end
              end
            end
          end
        end
      end

      for (int i = m + 1; i < size_i_in; i++) begin
        data_quotient_int =
          function_scalar_float_divider(tensor_in_int[tensor_index(i, m, m)], tensor_in_int[tensor_index(m, m, m)]);

        for (int j = 0; j < size_j_in; j++) begin
          for (int k = 0; k < size_k_in; k++) begin
            scalar_operation_int =
              function_scalar_float_multiplier(data_quotient_int, tensor_in_int[tensor_index(m, j, k)]);

            tensor_in_int[tensor_index(i, j, k)] =
              function_scalar_float_adder(1'b1, tensor_in_int[tensor_index(i, j, k)], scalar_operation_int);

            scalar_operation_int =
              function_scalar_float_multiplier(data_quotient_int, tensor_output[tensor_index(m, j, k)]);

            tensor_output[tensor_index(i, j, k)] =
              function_scalar_float_adder(1'b1, tensor_output[tensor_index(i, j, k)], scalar_operation_int);
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Accumulate products over the shared operand dimension.
  function automatic tensor_buffer_t function_tensor_product(
    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Active extent of I for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Active extent of J for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_k_in,  // Active extent of K for operand A.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Active extent of I for operand B.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Active extent of J for operand B.
    input logic [CONTROL_SIZE-1:0] size_b_k_in,  // Active extent of K for operand B.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input tensor_buffer_t tensor_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_b_j_in; j++) begin
        for (int k = 0; k < size_b_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;  // Initialize the inner product.

          for (int m = 0; m < size_a_j_in; m++) begin
            scalar_operation_int = function_scalar_float_multiplier(tensor_a_input[tensor_index(i, j, m)],
                                                                    tensor_b_input[tensor_index(i, m, k)]);

            tensor_output[tensor_index(i, j, k)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Accumulate products of tensor elements and matrix entries.
  function automatic matrix_buffer_t function_tensor_matrix_product(
    input logic [CONTROL_SIZE-1:0] size_a_i_in,  // Active extent of I for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_j_in,  // Active extent of J for operand A.
    input logic [CONTROL_SIZE-1:0] size_a_k_in,  // Active extent of K for operand A.
    input logic [CONTROL_SIZE-1:0] size_b_i_in,  // Active extent of I for operand B.
    input logic [CONTROL_SIZE-1:0] size_b_j_in,  // Active extent of J for operand B.
    input tensor_buffer_t tensor_a_input,  // Left operand in packed order.
    input matrix_buffer_t matrix_b_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_a_i_in; i++) begin
      for (int j = 0; j < size_a_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;  // Initialize the inner product.

        for (int m = 0; m < size_a_k_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(tensor_a_input[tensor_index(i, j, m)], matrix_b_input[matrix_index(i, m)]);

          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
        end
      end
    end

    return matrix_output;
  endfunction

  // Exchange the selected indices while preserving each sample word.
  function automatic tensor_buffer_t function_tensor_transpose(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = tensor_input[tensor_index(i, j, k)];
        end
      end
    end

    return tensor_output;

  endfunction

  // Evaluate the sigmoid independently for each sample.
  function automatic logic [DATA_SIZE-1:0] function_scalar_logistic(
    input logic [DATA_SIZE-1:0] scalar_input  /* Packed operand. */);
    // Decode the input before choosing the sign of the exponential argument.
    real x;
    real decay;
    // Keep the exponent nonpositive for either sign of the input.
    x     = float_to_real(scalar_input);
    decay = $exp(x > 0.0 ? -x : x);
    if (x < 0.0) return $realtobits(decay / (1.0 + decay));
    return $realtobits(1.0 / (1.0 + decay));
  endfunction

  // Apply the shifted softplus operation element by element.
  function automatic logic [DATA_SIZE-1:0] function_scalar_oneplus(
    input logic [DATA_SIZE-1:0] scalar_input  /* Packed operand. */);
    // Decode the input before choosing the sign of the exponential argument.
    real x;
    real base;
    x    = float_to_real(scalar_input);
    base = 1.0;
    if (x > 0.0) base = base + x;
    return $realtobits(base + $ln(1.0 + $exp(x > 0.0 ? -x : x)));
  endfunction

  // Evaluate the logistic sigmoid for each active vector element.
  function automatic vector_buffer_t function_vector_logistic(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = function_scalar_logistic(  /* Input word. */ vector_input[i]);  // Elementwise sigmoid.
    end
    return vector_output;
  endfunction

  // Evaluate the shifted softplus for each active vector element.
  function automatic vector_buffer_t function_vector_oneplus(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = function_scalar_oneplus(  /* Input word. */ vector_input[i]);  // Shifted softplus.
    end
    return vector_output;
  endfunction

  // Evaluate the logistic sigmoid for each active matrix element.
  function automatic matrix_buffer_t function_matrix_logistic(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_logistic(matrix_input[matrix_index(i, j)]);
      end
    end
    return matrix_output;
  endfunction

  // Evaluate the shifted softplus for each active matrix element.
  function automatic matrix_buffer_t function_matrix_oneplus(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_oneplus(matrix_input[matrix_index(i, j)]);
      end
    end
    return matrix_output;
  endfunction

  // Evaluate finite differences along the selected dimension.
  function automatic vector_buffer_t function_vector_differentiation(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input logic [DATA_SIZE-1:0] length_in,  // Spacing for successive differences.
    input vector_buffer_t vector_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      if (i == 0) begin
        vector_output[i] = ZERO_DATA;  // No preceding sample at this boundary.
      end else begin
        scalar_operation_int = function_scalar_float_adder(1'b1, vector_input[i], vector_input[i-1]);

        vector_output[i] = function_scalar_float_divider(scalar_operation_int, length_in);
      end
    end

    return vector_output;

  endfunction

  // Accumulate scaled samples along the active dimension.
  function automatic vector_buffer_t function_vector_integration(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input logic [DATA_SIZE-1:0] length_in,  // Integration step.
    input vector_buffer_t vector_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = ZERO_DATA;  // Reset the integral for this element.

      scalar_operation_int = function_scalar_float_multiplier(vector_input[i], length_in);

      vector_output[i] = function_scalar_float_adder(1'b0, scalar_operation_int, vector_output[i]);
    end

    return vector_output;

  endfunction

  // Normalize exponentials over the active samples.
  function automatic vector_buffer_t function_vector_softmax(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;
    real            values        [0:CONTROL_SIZE-1];
    real            maximum;
    real            total;

    // Subtract the maximum before exponentiation. Normalize the complete vector.
    vector_output = '0;
    maximum       = 0.0;
    total         = 0.0;
    for (int i = 0; i < size_in; i++) begin
      values[i] = float_to_real(  /* Input word. */ vector_input[i]);  // Decode before normalization.
      if (i == 0 || values[i] > maximum) maximum = values[i];
    end
    for (int i = 0; i < size_in; i++) begin
      values[i] = $exp(values[i] - maximum);
      total += values[i];
    end
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits(values[i] / total);
    end
    return vector_output;
  endfunction

  // Evaluate finite differences along the selected dimension.
  function automatic matrix_buffer_t function_matrix_differentiation(
    input logic derivative_axis,  // Axis used for backward differences.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [DATA_SIZE-1:0] length_i_in,  // Sample spacing along I.
    input logic [DATA_SIZE-1:0] length_j_in,  // Sample spacing along J.
    input matrix_buffer_t matrix_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        if (derivative_axis == 1'b0) begin
          if (i == 0) begin
            matrix_output[matrix_index(i, j)] = ZERO_DATA;  // No preceding sample at this boundary.
          end else begin
            scalar_operation_int =
              function_scalar_float_adder(1'b1, matrix_input[matrix_index(i, j)], matrix_input[matrix_index(i-1, j)]);

            matrix_output[matrix_index(i, j)] = function_scalar_float_divider(scalar_operation_int, length_i_in);
          end
        end else if (derivative_axis == 1'b1) begin
          if (j == 0) begin
            matrix_output[matrix_index(i, j)] = ZERO_DATA;  // No preceding sample at this boundary.
          end else begin
            scalar_operation_int =
              function_scalar_float_adder(1'b1, matrix_input[matrix_index(i, j)], matrix_input[matrix_index(i, j-1)]);

            matrix_output[matrix_index(i, j)] = function_scalar_float_divider(scalar_operation_int, length_j_in);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  // Accumulate scaled samples along the active dimension.
  function automatic matrix_buffer_t function_matrix_integration(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [DATA_SIZE-1:0] length_in,  // Integration step.
    input matrix_buffer_t matrix_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = ZERO_DATA;  // Reset the integral for this element.

        scalar_operation_int = function_scalar_float_multiplier(matrix_input[matrix_index(i, j)], length_in);

        matrix_output[matrix_index(i, j)] =
          function_scalar_float_adder(1'b0, scalar_operation_int, matrix_output[matrix_index(i, j)]);
      end
    end

    return matrix_output;

  endfunction

  // Normalize exponentials over the active samples.
  function automatic matrix_buffer_t function_matrix_softmax(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;
    vector_buffer_t row;

    // Normalize each slice along the last axis.
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        row[j] = matrix_input[matrix_index(i, j)];
      end
      row = function_vector_softmax(size_j_in, row);
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = row[j];
      end
    end
    return matrix_output;
  endfunction

  // Evaluate finite differences along the selected dimension.
  function automatic tensor_buffer_t function_tensor_differentiation(
    input logic [1:0] derivative_axis,  // Axis used for backward differences.
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [DATA_SIZE-1:0] length_i_in,  // Sample spacing along I.
    input logic [DATA_SIZE-1:0] length_j_in,  // Sample spacing along J.
    input logic [DATA_SIZE-1:0] length_k_in,  // Sample spacing along K.
    input tensor_buffer_t tensor_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          if (derivative_axis == 2'b01) begin
            if (i == 0) begin
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;  // No preceding sample at this boundary.
            end else begin
              scalar_operation_int = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)],
                                                                 tensor_input[tensor_index(i-1, j, k)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, length_i_in);
            end
          end else if (derivative_axis == 2'b10) begin
            if (j == 0) begin
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;  // No preceding sample at this boundary.
            end else begin
              scalar_operation_int = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)],
                                                                 tensor_input[tensor_index(i, j-1, k)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, length_j_in);
            end
          end else if (derivative_axis == 2'b11) begin
            if (k == 0) begin
              tensor_output[tensor_index(i, j, k)] = ZERO_DATA;  // No preceding sample at this boundary.
            end else begin
              scalar_operation_int = function_scalar_float_adder(1'b1, tensor_input[tensor_index(i, j, k)],
                                                                 tensor_input[tensor_index(i, j, k-1)]);

              tensor_output[tensor_index(i, j, k)] = function_scalar_float_divider(scalar_operation_int, length_k_in);
            end
          end
        end
      end
    end

    return tensor_output;

  endfunction

  // Accumulate scaled samples along the active dimension.
  function automatic tensor_buffer_t function_tensor_integration(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [DATA_SIZE-1:0] length_in,  // Integration step.
    input tensor_buffer_t tensor_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 tensor_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = ZERO_DATA;  // Reset the integral for this element.

          scalar_operation_int = function_scalar_float_multiplier(tensor_input[tensor_index(i, j, k)], length_in);

          tensor_output[tensor_index(i, j, k)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, tensor_output[tensor_index(i, j, k)]);
        end
      end
    end

    return tensor_output;

  endfunction

  // Normalize exponentials over the active samples.
  function automatic tensor_buffer_t function_tensor_softmax(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input tensor_buffer_t tensor_input);
    // Retain the tensor result in the packed data representation.
    tensor_buffer_t tensor_output;
    vector_buffer_t row;

    // Normalize each slice along the last axis.
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int k = 0; k < size_k_in; k++) begin
          row[k] = tensor_input[tensor_index(i, j, k)];
        end
        row = function_vector_softmax(size_k_in, row);
        for (int k = 0; k < size_k_in; k++) begin
          tensor_output[tensor_index(i, j, k)] = row[k];
        end
      end
    end
    return tensor_output;
  endfunction

  // Evaluate the hyperbolic cosine for one binary64 sample.
  function automatic logic [DATA_SIZE-1:0] function_scalar_cosh(
    input logic [DATA_SIZE-1:0] scalar_input  /* Packed operand. */);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($cosh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Evaluate the exponential for one binary64 sample.
  function automatic logic [DATA_SIZE-1:0] function_scalar_exponentiator(
    input logic [DATA_SIZE-1:0] scalar_input  /* Packed operand. */);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($exp(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Recover the magnitude of the current sample from its square.
  function automatic logic [DATA_SIZE-1:0] function_scalar_sqrt(
    input logic [DATA_SIZE-1:0] scalar_input  /* Packed operand. */);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($sqrt(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Evaluate the power function for one binary64 sample.
  function automatic logic [DATA_SIZE-1:0] function_scalar_power(
    input logic [DATA_SIZE-1:0] scalar_a_input,  // Left operand.
    input logic [DATA_SIZE-1:0] scalar_b_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits(float_to_real(scalar_a_input) ** float_to_real(scalar_b_input));

    return scalar_output;

  endfunction

  // Evaluate the logarithm for one binary64 sample.
  function automatic logic [DATA_SIZE-1:0] function_scalar_logarithm(
    input logic [DATA_SIZE-1:0] scalar_input  /* Packed operand. */);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($ln(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Evaluate the hyperbolic sine for one binary64 sample.
  function automatic logic [DATA_SIZE-1:0] function_scalar_sinh(
    input logic [DATA_SIZE-1:0] scalar_input  /* Packed operand. */);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($sinh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Evaluate the hyperbolic tangent for one binary64 sample.
  function automatic logic [DATA_SIZE-1:0] function_scalar_tanh(
    input logic [DATA_SIZE-1:0] scalar_input  /* Packed operand. */);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = $realtobits($tanh(float_to_real(scalar_input)));

    return scalar_output;

  endfunction

  // Evaluate the hyperbolic cosine for each active vector element.
  function automatic vector_buffer_t function_vector_cosh(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($cosh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Evaluate the exponential for each active vector element.
  function automatic vector_buffer_t function_vector_exponentiator(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($exp(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Evaluate the square root for each active vector element.
  function automatic vector_buffer_t function_vector_sqrt(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($sqrt(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Evaluate the power function for each active vector element.
  function automatic vector_buffer_t function_vector_power(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_a_input,  // Left operand in packed order.
    input vector_buffer_t vector_b_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits(float_to_real(vector_a_input[i]) ** float_to_real(vector_b_input[i]));
    end

    return vector_output;

  endfunction

  // Evaluate the logarithm for each active vector element.
  function automatic vector_buffer_t function_vector_logarithm(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($ln(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Evaluate the hyperbolic sine for each active vector element.
  function automatic vector_buffer_t function_vector_sinh(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($sinh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Evaluate the hyperbolic tangent for each active vector element.
  function automatic vector_buffer_t function_vector_tanh(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input vector_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    for (int i = 0; i < size_in; i++) begin
      vector_output[i] = $realtobits($tanh(float_to_real(vector_input[i])));
    end

    return vector_output;

  endfunction

  // Evaluate the hyperbolic cosine for each active matrix element.
  function automatic matrix_buffer_t function_matrix_cosh(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($cosh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Evaluate the exponential for each active matrix element.
  function automatic matrix_buffer_t function_matrix_exponentiator(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($exp(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Evaluate the square root for each active matrix element.
  function automatic matrix_buffer_t function_matrix_sqrt(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($sqrt(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Evaluate the power function for each active matrix element.
  function automatic matrix_buffer_t function_matrix_power(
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
          float_to_real(matrix_a_input[matrix_index(i, j)]) ** float_to_real(matrix_b_input[matrix_index(i, j)]));
      end
    end

    return matrix_output;

  endfunction

  // Evaluate the logarithm for each active matrix element.
  function automatic matrix_buffer_t function_matrix_logarithm(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($ln(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Evaluate the hyperbolic sine for each active matrix element.
  function automatic matrix_buffer_t function_matrix_sinh(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($sinh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Evaluate the hyperbolic tangent for each active matrix element.
  function automatic matrix_buffer_t function_matrix_tanh(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input matrix_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = $realtobits($tanh(float_to_real(matrix_input[matrix_index(i, j)])));
      end
    end

    return matrix_output;

  endfunction

  // Divide the sum along the sample dimension by its length.
  function automatic logic [DATA_SIZE-1:0] function_model_scalar_mean(
    input logic [DATA_SIZE-1:0] length_in,  // Number of active samples.
    input vector_buffer_t scalar_input);
    // Retain the scalar result in the packed data representation.
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int m = 0; m < int'(length_in); m++) begin
      scalar_output = function_scalar_float_adder(1'b0, scalar_output, scalar_input[m]);
    end

    scalar_output = function_scalar_float_divider(scalar_output, length_in);

    return scalar_output;

  endfunction

  // Combine deviations from the supplied mean over the sample dimension.
  function automatic logic [DATA_SIZE-1:0] function_model_scalar_deviation(
    input logic [DATA_SIZE-1:0] length_in,  // Number of active samples.
    input vector_buffer_t scalar_input,  // Input sample sequence.
    input logic [DATA_SIZE-1:0] scalar_mean);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic [DATA_SIZE-1:0] scalar_operation_int;
    logic [DATA_SIZE-1:0] scalar_output;

    // Data Inputs
    scalar_output = ZERO_DATA;

    for (int m = 0; m < int'(length_in); m++) begin
      scalar_output = function_scalar_float_adder(1'b0, scalar_output, scalar_input[m]);

      scalar_operation_int = function_scalar_power(scalar_mean, TWO_DATA);

      scalar_output = function_scalar_float_adder(1'b1, scalar_output, scalar_operation_int);
    end

    scalar_output = function_scalar_float_divider(scalar_output, length_in);

    scalar_output = function_scalar_sqrt(scalar_output);

    return scalar_output;

  endfunction

  // Divide the sum along the sample dimension by its length.
  function automatic vector_buffer_t function_model_vector_mean(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input logic [DATA_SIZE-1:0] length_in,  // Number of active samples.
    input matrix_buffer_t vector_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < size_in; i++) begin
      for (int m = 0; m < int'(length_in); m++) begin
        vector_output[i] =  // Reduce across samples.
          function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, m)]);
      end
    end

    for (int i = 0; i < size_in; i++) begin
      vector_output[i] =  // Normalize by the sample count.
        function_scalar_float_divider(vector_output[i], length_in);
    end

    return vector_output;

  endfunction

  // Combine deviations from the supplied mean over the sample dimension.
  function automatic vector_buffer_t function_model_vector_deviation(
    input logic [CONTROL_SIZE-1:0] size_in,  // Active element count.
    input logic [DATA_SIZE-1:0] length_in,  // Number of active samples.
    input matrix_buffer_t vector_input,  // Samples in packed index order.
    input vector_buffer_t vector_mean);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    vector_buffer_t                 vector_output;

    // Data Inputs
    vector_output = '0;

    for (int i = 0; i < size_in; i++) begin
      for (int m = 0; m < int'(length_in); m++) begin
        vector_output[i] =  // Reduce across samples.
          function_scalar_float_adder(1'b0, vector_output[i], vector_input[matrix_index(i, m)]);

        scalar_operation_int = function_scalar_power(vector_mean[i], TWO_DATA);

        vector_output[i] = function_scalar_float_adder(1'b1, vector_output[i], scalar_operation_int);
      end
    end

    for (int i = 0; i < size_in; i++) begin
      vector_output[i] =  // Normalize by the sample count.
        function_scalar_float_divider(vector_output[i], length_in);
    end

    vector_output = function_vector_sqrt(size_in, vector_output);

    return vector_output;

  endfunction

  // Divide the sum along the sample dimension by its length.
  function automatic matrix_buffer_t function_model_matrix_mean(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [DATA_SIZE-1:0] length_in,  // Number of active samples.
    input tensor_buffer_t matrix_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int m = 0; m < int'(length_in); m++) begin
          matrix_output[matrix_index(i, j)] =  // Accumulate the contribution of the current time step to the bias.
            function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, m)]);
        end
      end
    end

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(matrix_output[matrix_index(i, j)],
                                                                          length_in);  // Normalize by the sample count.
      end
    end

    return matrix_output;

  endfunction

  // Combine deviations from the supplied mean over the sample dimension.
  function automatic matrix_buffer_t function_model_matrix_deviation(
    input logic [CONTROL_SIZE-1:0] size_i_in,  // Active extent of I.
    input logic [CONTROL_SIZE-1:0] size_j_in,  // Active extent of J.
    input logic [DATA_SIZE-1:0] length_in,  // Number of active samples.
    input tensor_buffer_t matrix_input,  // Samples in packed index order.
    input matrix_buffer_t matrix_mean);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 matrix_output;

    // Data Inputs
    matrix_output = '0;

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        for (int m = 0; m < int'(length_in); m++) begin
          matrix_output[matrix_index(i, j)] =  // Accumulate the contribution of the current time step to the bias.
            function_scalar_float_adder(1'b0, matrix_output[matrix_index(i, j)], matrix_input[tensor_index(i, j, m)]);

          scalar_operation_int = function_scalar_power(matrix_mean[matrix_index(i, j)], TWO_DATA);

          matrix_output[matrix_index(i, j)] =
            function_scalar_float_adder(1'b1, matrix_output[matrix_index(i, j)], scalar_operation_int);
        end
      end
    end

    for (int i = 0; i < size_i_in; i++) begin
      for (int j = 0; j < size_j_in; j++) begin
        matrix_output[matrix_index(i, j)] = function_scalar_float_divider(matrix_output[matrix_index(i, j)],
                                                                          length_in);  // Normalize by the sample count.
      end
    end

    matrix_output = function_matrix_sqrt(size_i_in, size_j_in, matrix_output);

    return matrix_output;

  endfunction

endpackage : model_math_verilog_pkg
