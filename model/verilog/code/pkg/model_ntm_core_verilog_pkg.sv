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

// Group the Neural Turing Machine memory and controller definitions.
package model_ntm_core_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_fnn_controller_verilog_pkg::*;

  // Only the interface axes exceed the base buffer capacity.
  localparam MAX_S = 2 * CONTROL_SIZE;
  localparam MAX_M = 2 * CONTROL_SIZE + 3;
  // Reserve MAX_S interface values per hidden coordinate.
  typedef logic [CONTROL_SIZE*MAX_S-1:0][DATA_SIZE-1:0] ntm_v_buffer_t;
  // Reserve MAX_M interface values per head and hidden coordinate.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE*MAX_M-1:0][DATA_SIZE-1:0] ntm_d_buffer_t;

  function automatic int ntm_v_index(input int l,  // Hidden coordinate.
                                     input int s);
    return l * MAX_S + s;
  endfunction

  function automatic int ntm_d_index(input int i,  // Outermost packed index.
                                     input int l,  // Hidden coordinate.
                                     input int m);
    return (i * CONTROL_SIZE + l) * MAX_M + m;
  endfunction

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Combine memory rows according to the weights for each read head.
  function automatic matrix_buffer_t function_model_reading(
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input matrix_buffer_t matrix_w_input,  // Packed W matrix.
    input matrix_buffer_t matrix_m_input);
    // Sum weighted contributions across the selected memory rows.
    vector_buffer_t vector_summation_int;
    matrix_buffer_t matrix_operation_int;
    matrix_buffer_t matrix_r_output;

    // r(t;i;k) = summation(w(t;i;j)·M(t;j;k))[j in 1 to N]

    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        for (int k = 0; k < size_w_in; k++) begin
          matrix_operation_int[matrix_index(j, k)] = matrix_w_input[matrix_index(i, j)];
        end
      end

      matrix_operation_int =
        function_matrix_float_multiplier(size_n_in, size_w_in, matrix_operation_int, matrix_m_input);

      vector_summation_int = function_vector_summation(size_n_in, size_w_in, matrix_operation_int);

      for (int k = 0; k < size_w_in; k++) begin
        matrix_r_output[matrix_index(i, k)] = vector_summation_int[k];
      end
    end

    return matrix_r_output;

  endfunction

  // Apply the weighted write contribution to the memory matrix.
  function automatic matrix_buffer_t function_model_writing(
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input matrix_buffer_t matrix_m_input,  // Packed M matrix.
    input vector_buffer_t vector_a_input,  // Add vector for the memory update.
    input matrix_buffer_t matrix_w_input);
    // Intermediate matrices for the memory update.
    matrix_buffer_t matrix_first_operation_int;
    matrix_buffer_t matrix_second_operation_int;
    vector_buffer_t vector_w_int;
    matrix_buffer_t matrix_m_output;

    // M(t;j;k) = M(t;j;k) + w(t;i;j)·a(t;k)
    matrix_first_operation_int = '0;

    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        vector_w_int[j] = matrix_w_input[matrix_index(i, j)];
      end

      matrix_second_operation_int =
        function_transpose_vector_product(size_n_in, size_w_in, vector_w_int, vector_a_input);

      matrix_first_operation_int = function_matrix_float_adder(1'b0, size_n_in, size_w_in, matrix_first_operation_int,
                                                               matrix_second_operation_int);
    end

    matrix_m_output =
      function_matrix_float_adder(1'b0, size_n_in, size_w_in, matrix_m_input, matrix_first_operation_int);

    return matrix_m_output;

  endfunction

  // Attenuate stored values using the erase vector and head weights.
  function automatic matrix_buffer_t function_model_erasing(
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input matrix_buffer_t matrix_m_input,  // Packed M matrix.
    input vector_buffer_t vector_e_input,  // Packed E vector.
    input matrix_buffer_t matrix_w_input);
    // Intermediate matrices for the memory update.
    matrix_buffer_t matrix_first_operation_int;
    matrix_buffer_t matrix_second_operation_int;
    vector_buffer_t vector_w_int;
    matrix_buffer_t matrix_m_output;

    // M(t;j;k) = M(t;j;k)·(1 - w(t;i;j)·e(t;k))
    matrix_first_operation_int = {(CONTROL_SIZE * CONTROL_SIZE) {ONE_DATA}};

    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        vector_w_int[j] = matrix_w_input[matrix_index(i, j)];
      end

      matrix_second_operation_int =
        function_transpose_vector_product(size_n_in, size_w_in, vector_w_int, vector_e_input);

      matrix_first_operation_int = function_matrix_float_adder(1'b1, size_n_in, size_w_in, matrix_first_operation_int,
                                                               matrix_second_operation_int);
    end

    matrix_m_output =
      function_matrix_float_multiplier(size_n_in, size_w_in, matrix_m_input, matrix_first_operation_int);

    return matrix_m_output;

  endfunction

  // Normalize similarity scores for a single search key.
  function automatic vector_buffer_t function_model_vector_content_based_addressing(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input vector_buffer_t vector_k_input,  // Packed K vector.
    input logic [DATA_SIZE-1:0] scalar_beta_input,  // Packed BETA samples.
    input matrix_buffer_t matrix_m_input);
    // Temporary vector for the current addressing operation.
    vector_buffer_t vector_j_operation_int;
    vector_buffer_t vector_k_operation_int;
    vector_buffer_t vector_beta_int;
    vector_buffer_t vector_c_output;

    // C(M[j,·],k,beta)[j] = softmax(cosine_similarity(k,M[j,·])·beta)[j]

    for (int j = 0; j < size_n_in; j++) begin
      vector_beta_int[j] = scalar_beta_input;  // Shared key strength.

      for (int k = 0; k < size_w_in; k++) begin
        vector_k_operation_int[k] = matrix_m_input[matrix_index(j, k)];
      end

      vector_k_operation_int = function_vector_cosine_similarity(size_w_in, vector_k_input, vector_k_operation_int);

      vector_j_operation_int[j] = vector_k_operation_int[int'(size_w_in)-1];
    end

    vector_j_operation_int = function_vector_float_multiplier(size_n_in, vector_j_operation_int, vector_beta_int);

    vector_c_output = function_vector_softmax(size_n_in, vector_j_operation_int);

    return vector_c_output;

  endfunction

  // Compute content weights for each key and memory location.
  function automatic matrix_buffer_t function_model_matrix_content_based_addressing(
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input matrix_buffer_t matrix_k_input,  // Packed K matrix.
    input vector_buffer_t vector_beta_input,  // Packed BETA vector.
    input matrix_buffer_t matrix_m_input);
    // Key samples for comparing the head against each memory row.
    vector_buffer_t vector_k_input;
    matrix_buffer_t matrix_j_operation_int;
    vector_buffer_t vector_k_operation_int;
    matrix_buffer_t matrix_beta_int;
    matrix_buffer_t matrix_c_output;

    // C(M[j,·],k,beta)[j] = softmax(cosine_similarity(k,M[j,·])·beta)[j]

    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        matrix_beta_int[matrix_index(i, j)] = vector_beta_input[i];

        for (int k = 0; k < size_w_in; k++) begin
          vector_k_operation_int[k] = matrix_m_input[matrix_index(j, k)];

          vector_k_input[k] = matrix_k_input[matrix_index(i, k)];
        end

        vector_k_operation_int = function_vector_cosine_similarity(size_w_in, vector_k_input, vector_k_operation_int);

        matrix_j_operation_int[matrix_index(i, j)] = vector_k_operation_int[int'(size_w_in)-1];
      end
    end

    matrix_j_operation_int =
      function_matrix_float_multiplier(size_r_in, size_n_in, matrix_j_operation_int, matrix_beta_int);

    matrix_c_output = function_matrix_softmax(size_r_in, size_n_in, matrix_j_operation_int);

    return matrix_c_output;

  endfunction

  // Interpolate content weights with prior weights, then shift and sharpen them.
  function automatic matrix_buffer_t function_model_addressing(
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input matrix_buffer_t matrix_k_input,  // Packed K matrix.
    input vector_buffer_t vector_beta_input,  // Packed BETA vector.
    input vector_buffer_t vector_g_input,  // Packed G vector.
    input matrix_buffer_t matrix_s_input,  // Packed S matrix.
    input vector_buffer_t vector_gamma_input,  // Packed GAMMA vector.
    input matrix_buffer_t matrix_m_input,  // Packed M matrix.
    input matrix_buffer_t matrix_w_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t                 matrix_wc_output;
    vector_buffer_t                 vector_wg_output;
    matrix_buffer_t                 matrix_wg_output;
    logic           [DATA_SIZE-1:0] total;
    vector_buffer_t                 vector_s_input;
    vector_buffer_t                 vector_w_output;
    matrix_buffer_t                 matrix_w_output;

    // wc(t;i;j) = C(M(t;j;k),k(t;i;k),beta(t;i))
    matrix_wc_output = function_model_matrix_content_based_addressing(size_r_in, size_n_in, size_w_in, matrix_k_input,
                                                                      vector_beta_input, matrix_m_input);

    // Interpolate each head with its previous weights.
    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        matrix_wg_output[matrix_index(
          i, j
        )] = function_scalar_float_adder(
          1'b0,
          function_scalar_float_multiplier(
            vector_g_input[i], matrix_wc_output[matrix_index(i, j)]
          ),
          // Weight the prior distribution by the complement of the interpolation gate.
          function_scalar_float_multiplier(
            function_scalar_float_adder(1'b1, ONE_DATA, vector_g_input[i]), matrix_w_input[matrix_index(i, j)])
        );
      end
    end

    // w(t;i;j) = wg(t;i;j)*s(t;i;j)
    for (int i = 0; i < size_r_in; i++) begin
      for (int j = 0; j < size_n_in; j++) begin
        vector_wg_output[j] = matrix_wg_output[matrix_index(i, j)];
        vector_s_input[j]   = matrix_s_input[matrix_index(i, j)];
      end

      vector_w_output = function_vector_convolution(size_n_in, vector_wg_output, vector_s_input);

      for (int j = 0; j < size_n_in; j++) begin
        matrix_w_output[matrix_index(i, j)] = vector_w_output[j];
      end
    end

    // Normalize each head. A zero exponent gives equal weights at reset.
    for (int i = 0; i < size_r_in; i++) begin
      total = ZERO_DATA;
      for (int j = 0; j < size_n_in; j++) begin
        if (vector_gamma_input[i] == ZERO_DATA) begin
          matrix_w_output[matrix_index(i, j)] = ONE_DATA;  // Uniform initial weight.
        end else begin
          matrix_w_output[matrix_index(i, j)] =  // Apply the sharpening exponent for the current head.
            function_scalar_power(matrix_w_output[matrix_index(i, j)], vector_gamma_input[i]);
        end
        total = function_scalar_float_adder(1'b0, total, matrix_w_output[matrix_index(i, j)]);
      end
      if (total != ZERO_DATA) begin
        for (int j = 0; j < size_n_in; j++) begin
          matrix_w_output[matrix_index(i, j)] =  // Normalize each head by the sum of its sharpened weights.
            function_scalar_float_divider(matrix_w_output[matrix_index(i, j)], total);
        end
      end
    end

    return matrix_w_output;

  endfunction

  // Project the hidden vector into the memory interface.
  function automatic vector_buffer_t function_model_interface_vector(
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Active extent of S.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input matrix_buffer_t matrix_u_input,  // Packed U matrix.
    input vector_buffer_t vector_h_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_xi_output;

    // xi(t;s) = U(s;l)·h(t;l)

    vector_xi_output = function_matrix_vector_product(size_s_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    return vector_xi_output;

  endfunction

  // Form per-head interface values from the hidden state.
  function automatic matrix_buffer_t function_model_interface_matrix(
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input tensor_buffer_t tensor_u_input,  // Packed U tensor.
    input vector_buffer_t vector_h_input);
    // Buffer the hidden samples for the interface transformation.
    matrix_buffer_t matrix_h_int;
    matrix_buffer_t matrix_rho_output;

    // rho(t;i;m) = U(i;m;l)·h(t;i;l)

    for (int i = 0; i < size_r_in; i++) begin
      for (int l = 0; l < size_l_in; l++) begin
        matrix_h_int[matrix_index(i, l)] = vector_h_input[l];
      end
    end

    matrix_rho_output = function_tensor_matrix_product(size_r_in, size_m_in, size_l_in, size_r_in, size_l_in,
                                                       tensor_u_input, matrix_h_int);

    return matrix_rho_output;

  endfunction

  // Combine read and hidden contributions to the output.
  function automatic vector_buffer_t function_model_output_vector(
    input logic [CONTROL_SIZE-1:0] size_y_in,  // Active extent of Y.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input tensor_buffer_t tensor_p_input,  // Packed P tensor.
    input matrix_buffer_t matrix_r_input,  // Packed R matrix.
    input matrix_buffer_t matrix_q_input,  // Packed Q matrix.
    input vector_buffer_t vector_h_input);
    // Retain the vector result in the packed data representation.
    vector_buffer_t vector_y_output;

    // y(t;y) = summation(P(i;y;k)·r(t;i;k)) + Q(y;l)·h(t;l)
    vector_y_output = function_matrix_vector_product(size_y_in, size_l_in, size_l_in, matrix_q_input, vector_h_input);
    for (int y = 0; y < size_y_in; y++) begin
      for (int i = 0; i < size_r_in; i++) begin
        for (int k = 0; k < size_w_in; k++) begin
          vector_y_output[y] =  // Add the weighted read contribution.
          function_scalar_float_adder(
            1'b0,
            vector_y_output[y],
            function_scalar_float_multiplier(
              tensor_p_input[tensor_index(i, y, k)], matrix_r_input[matrix_index(i, k)])
          );
        end
      end
    end

    return vector_y_output;
  endfunction

  // Evaluate the memory-augmented controller and its output projection.
  function automatic vector_buffer_t function_model_top(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Active extent of X.
    input logic [CONTROL_SIZE-1:0] size_y_in,  // Active extent of Y.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input matrix_buffer_t matrix_w_input,  // Packed W matrix.
    input tensor_buffer_t tensor_k_input,  // Packed K tensor.
    input matrix_buffer_t matrix_u_input,  // Packed U matrix.
    input ntm_v_buffer_t matrix_v_input,  // Packed V matrix.
    input ntm_d_buffer_t tensor_d_input,  // Packed D tensor.
    input vector_buffer_t vector_b_input,  // Bias by hidden unit.
    input vector_buffer_t vector_x_input,  // Packed X vector.
    input tensor_buffer_t tensor_p_input,  // Packed P tensor.
    input matrix_buffer_t matrix_q_input);
    // Memory contents and controller workspace.
    matrix_buffer_t                                         matrix_m_int;
    matrix_buffer_t                                         matrix_w_int;
    matrix_buffer_t                                         matrix_r_int;
    matrix_buffer_t                                         matrix_k_int;
    matrix_buffer_t                                         matrix_s_int;
    vector_buffer_t                                         vector_h_int;
    vector_buffer_t                                         vector_a_int;
    vector_buffer_t                                         vector_e_int;
    vector_buffer_t                                         vector_next_int;
    vector_buffer_t                                         vector_beta_int;
    vector_buffer_t                                         vector_g_int;
    vector_buffer_t                                         vector_gamma_int;
    logic           [             MAX_S-1:0][DATA_SIZE-1:0] vector_xi_int;
    logic           [CONTROL_SIZE*MAX_M-1:0][DATA_SIZE-1:0] matrix_rho_int;
    logic           [      CONTROL_SIZE-1:0]                size_s_in;
    logic           [      CONTROL_SIZE-1:0]                size_m_in;
    logic           [         DATA_SIZE-1:0]                total;

    matrix_m_int = '0;
    matrix_r_int = '0;
    matrix_w_int = '0;
    vector_h_int = '0;
    size_s_in    = size_w_in << 1;
    size_m_in    = size_n_in + size_w_in + THREE_CONTROL;

    // t = 0 initializes the state. Advance all heads before returning the final Y.
    for (int t = 1; t < size_t_in; t++) begin
      // V and D arrive as [L,S] and [R,L,M]. Project over the hidden dimension.
      for (int s = 0; s < size_s_in; s++) begin
        total = ZERO_DATA;
        for (int l = 0; l < size_l_in; l++) begin
          total = function_scalar_float_adder(
            1'b0, total, function_scalar_float_multiplier(matrix_v_input[ntm_v_index(l, s)], vector_h_int[l]));
        end
        vector_xi_int[s] = total;
      end
      for (int k = 0; k < size_w_in; k++) begin
        vector_a_int[k] = vector_xi_int[k];
        vector_e_int[k] = vector_xi_int[int'(size_w_in)+k];
      end

      for (int i = 0; i < size_r_in; i++) begin
        for (int m = 0; m < size_m_in; m++) begin
          total = ZERO_DATA;
          for (int l = 0; l < size_l_in; l++) begin
            total = function_scalar_float_adder(
              1'b0, total, function_scalar_float_multiplier(tensor_d_input[ntm_d_index(i, l, m)], vector_h_int[l]));
          end
          matrix_rho_int[i*MAX_M+m] = total;
        end
        vector_gamma_int[i] = matrix_rho_int[i*MAX_M+0];
        for (int j = 0; j < size_n_in; j++) begin
          matrix_s_int[matrix_index(i, j)] = matrix_rho_int[i*MAX_M+j+1];
        end
        vector_g_int[i]    = matrix_rho_int[i*MAX_M+int'(size_n_in)+1];
        vector_beta_int[i] = matrix_rho_int[i*MAX_M+int'(size_n_in)+2];
        for (int k = 0; k < size_w_in; k++) begin
          matrix_k_int[matrix_index(i, k)] = matrix_rho_int[i*MAX_M+int'(size_n_in)+3+k];
        end
      end

      // Memory update and read heads
      matrix_m_int = function_model_erasing(size_r_in, size_n_in, size_w_in, matrix_m_int, vector_e_int, matrix_w_int);
      matrix_m_int = function_model_writing(size_r_in, size_n_in, size_w_in, matrix_m_int, vector_a_int, matrix_w_int);
      matrix_r_int = function_model_reading(size_r_in, size_n_in, size_w_in, matrix_w_int, matrix_m_int);

      // The next weights are consumed on the following time step.
      if (t + 1 < size_t_in) begin
        matrix_w_int = function_model_addressing(
          size_r_in,
          size_n_in,
          size_w_in,
          matrix_k_int,
          vector_beta_int,
          vector_g_int,
          matrix_s_int,
          vector_gamma_int,
          matrix_m_int,
          matrix_w_int
        );
      end

      // FNN standard controller. All rows use the same previous hidden vector.
      for (int l = 0; l < size_l_in; l++) begin
        total = vector_b_input[l];
        for (int x = 0; x < size_x_in; x++) begin
          total = function_scalar_float_adder(
            1'b0, total, function_scalar_float_multiplier(matrix_w_input[matrix_index(l, x)], vector_x_input[x]));
        end
        for (int i = 0; i < size_r_in; i++) begin
          for (int k = 0; k < size_w_in; k++) begin
            total = function_scalar_float_adder(
              1'b0,
              total,
              function_scalar_float_multiplier(
                tensor_k_input[tensor_index(i, l, k)], matrix_r_int[matrix_index(i, k)])
            );
          end
          for (int m = 0; m < size_m_in; m++) begin
            total = function_scalar_float_adder(
              1'b0,
              total,
              function_scalar_float_multiplier(
                tensor_d_input[ntm_d_index(i, l, m)], matrix_rho_int[i*MAX_M+m])
            );
          end
        end
        for (int s = 0; s < size_s_in; s++) begin
          total = function_scalar_float_adder(
            1'b0, total, function_scalar_float_multiplier(matrix_v_input[ntm_v_index(l, s)], vector_xi_int[s]));
        end
        for (int p = 0; p < size_l_in; p++) begin
          total = function_scalar_float_adder(
            1'b0, total, function_scalar_float_multiplier(matrix_u_input[matrix_index(l, p)], vector_h_int[p]));
        end
        vector_next_int[l] = function_scalar_logistic(total);
      end
      vector_h_int = vector_next_int;
    end

    return function_model_output_vector(
      size_y_in, size_l_in, size_w_in, size_r_in, tensor_p_input, matrix_r_int, matrix_q_input, vector_h_int
    );
  endfunction

endpackage : model_ntm_core_verilog_pkg
