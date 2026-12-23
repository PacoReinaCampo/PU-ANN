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
//              Peripheral-ANN for MPSoC                                      //
//              Artificial Neural Network for MPSoC                           //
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

// Group the ANN controller interface declarations for use by dependent design units.
package model_ann_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::DATA_SIZE;
  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  // Each stream carries binary64 data. Use real values only inside the model.
  typedef logic [63:0] ann_word_t;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Packed buffers hold up to CONTROL_SIZE columns, including concatenated heads.
  function automatic matrix_buffer_t attention_head(input int rows,  // Number of query rows.
                                                    input int keys,  // Key projection width.
                                                    input int vals,  // Value projection width.
                                                    input matrix_buffer_t matrix_query,  // Query projection.
                                                    input matrix_buffer_t matrix_key,  // Key projection.
                                                    input matrix_buffer_t matrix_value,  // Value projection.
                                                    input matrix_buffer_t matrix_mask);
    // Projected attention scores and weighted value samples.
    matrix_buffer_t matrix_result;
    vector_buffer_t vector_score;
    real            score;
    real            peak;
    real            total;
    real            weight;
    matrix_result = '0;
    vector_score  = '0;

    // The mask is additive. Negative infinity excludes a key from the row.
    if (keys == 0) begin
      return matrix_result;
    end
    for (int i = 0; i < rows; i++) begin
      peak = -1.0e300;
      for (int j = 0; j < rows; j++) begin
        score = 0.0;
        for (int k = 0; k < keys; k++) begin
          score = score + $bitstoreal(matrix_query[matrix_index(i, k)]) * $bitstoreal(matrix_key[matrix_index(j, k)]);
        end
        score           = score / $sqrt(real'(keys)) + $bitstoreal(matrix_mask[matrix_index(i, j)]);
        vector_score[j] = $realtobits(score);
        if (score > peak) begin
          peak = score;
        end
      end

      // Subtract the row maximum before exponentiation.
      total = 0.0;
      for (int j = 0; j < rows; j++) begin
        weight          = $exp($bitstoreal(vector_score[j]) - peak);
        vector_score[j] = $realtobits(weight);
        total           = total + weight;
      end
      if (total > 0.0) begin
        for (int v = 0; v < vals; v++) begin
          score = 0.0;
          for (int j = 0; j < rows; j++) begin
            score = score + $bitstoreal(vector_score[j]) * $bitstoreal(matrix_value[matrix_index(j, v)]);
          end
          matrix_result[matrix_index(i, v)] = $realtobits(score / total);
        end
      end
    end
    return matrix_result;
  endfunction

  function automatic matrix_buffer_t attention_heads(input int rows,  // Number of query rows.
                                                     input int keys,  // Key projection width.
                                                     input int vals,  // Value projection width.
                                                     input int features,  // Input feature width.
                                                     input int heads,  // Number of attention heads.
                                                     input tensor_buffer_t tensor_k,  // Packed K tensor.
                                                     input tensor_buffer_t tensor_q,  // Packed Q tensor.
                                                     input tensor_buffer_t tensor_v,  // Packed V tensor.
                                                     input matrix_buffer_t matrix_x,  // Packed X matrix.
                                                     input matrix_buffer_t matrix_memory,  // Packed MEMORY matrix.
                                                     input matrix_buffer_t matrix_mask);
    // Per-head projections and temporary attention results.
    matrix_buffer_t matrix_key;
    matrix_buffer_t matrix_query;
    matrix_buffer_t matrix_value;
    matrix_buffer_t matrix_head;
    matrix_buffer_t matrix_result;
    real            q_sum;
    real            k_sum;
    real            v_sum;
    matrix_key    = '0;
    matrix_query  = '0;
    matrix_value  = '0;
    matrix_head   = '0;
    matrix_result = '0;

    // Concatenate the projected heads along the last dimension.
    if (heads * vals > CONTROL_SIZE) begin
      return matrix_result;
    end
    for (int h = 0; h < heads; h++) begin
      for (int i = 0; i < rows; i++) begin
        for (int k = 0; k < keys; k++) begin
          q_sum = 0.0;
          k_sum = 0.0;
          for (int d = 0; d < features; d++) begin
            q_sum = q_sum + $bitstoreal(matrix_x[matrix_index(i, d)]) * $bitstoreal(tensor_q[tensor_index(h, d, k)]);
            k_sum = k_sum +
              $bitstoreal(matrix_memory[matrix_index(i, d)]) * $bitstoreal(tensor_k[tensor_index(h, d, k)]);
          end
          matrix_query[matrix_index(i, k)] = $realtobits(q_sum);
          matrix_key[matrix_index(i, k)]   = $realtobits(k_sum);
        end
        for (int v = 0; v < vals; v++) begin
          v_sum = 0.0;
          for (int d = 0; d < features; d++) begin
            v_sum = v_sum +
              $bitstoreal(matrix_memory[matrix_index(i, d)]) * $bitstoreal(tensor_v[tensor_index(h, d, v)]);
          end
          matrix_value[matrix_index(i, v)] = $realtobits(v_sum);
        end
      end
      matrix_head = attention_head(rows, keys, vals, matrix_query, matrix_key, matrix_value, matrix_mask);
      for (int i = 0; i < rows; i++) begin
        for (int v = 0; v < vals; v++) begin
          matrix_result[matrix_index(i, h*vals+v)] = matrix_head[matrix_index(i, v)];
        end
      end
    end
    return matrix_result;
  endfunction

  // Project and concatenate the attention heads while applying the supplied mask.
  function automatic matrix_buffer_t function_model_masked_multi_head_attention(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Active extent of H.
    input tensor_buffer_t tensor_k_input,  // Packed K tensor.
    input tensor_buffer_t tensor_q_input,  // Packed Q tensor.
    input tensor_buffer_t tensor_v_input,  // Packed V tensor.
    input matrix_buffer_t matrix_m_input,  // Packed M matrix.
    input matrix_buffer_t matrix_w_oh_input,  // Packed W OH matrix.
    input matrix_buffer_t matrix_x_input);
    // Packed output columns of the individual attention heads.
    matrix_buffer_t matrix_heads;
    int             width;
    matrix_heads = '0;

    width = int'(size_h_in) * int'(size_v_in);
    if (width > CONTROL_SIZE) begin
      return matrix_heads;
    end
    matrix_heads = attention_heads(
      int'(size_n_in),
      int'(size_k_in),
      int'(size_v_in),
      int'(size_d_in),
      int'(size_h_in),
      tensor_k_input,
      tensor_q_input,
      tensor_v_input,
      matrix_x_input,
      matrix_x_input,
      matrix_m_input
    );
    return function_matrix_product(
      size_n_in, CONTROL_SIZE'(width), CONTROL_SIZE'(width), size_d_in, matrix_heads, matrix_w_oh_input
    );
  endfunction

  // Apply the additive mask before normalizing the scaled query and key scores.
  function automatic matrix_buffer_t function_model_masked_scaled_dot_product_attention(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input matrix_buffer_t matrix_k_input,  // Packed K matrix.
    input matrix_buffer_t matrix_q_input,  // Packed Q matrix.
    input matrix_buffer_t matrix_v_input,  // Packed V matrix.
    input matrix_buffer_t matrix_m_input,  // Packed M matrix.
    input matrix_buffer_t matrix_x_input);
    // Per-head projections and temporary attention results.
    matrix_buffer_t matrix_key;
    matrix_buffer_t matrix_query;
    matrix_buffer_t matrix_value;
    matrix_key   = '0;
    matrix_query = '0;
    matrix_value = '0;

    matrix_key   = function_model_keys_vector(size_n_in, size_d_in, size_k_in, matrix_k_input, matrix_x_input);
    matrix_query = function_model_queries_vector(size_n_in, size_d_in, size_k_in, matrix_x_input, matrix_q_input);
    matrix_value = function_model_values_vector(size_n_in, size_d_in, size_v_in, matrix_x_input, matrix_v_input);
    return attention_head(
      int'(size_n_in), int'(size_k_in), int'(size_v_in), matrix_query, matrix_key, matrix_value, matrix_m_input
    );
  endfunction

  // Combine the projections from all attention heads without excluding any keys.
  function automatic matrix_buffer_t function_model_multi_head_attention(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Active extent of H.
    input tensor_buffer_t tensor_k_input,  // Packed K tensor.
    input tensor_buffer_t tensor_q_input,  // Packed Q tensor.
    input tensor_buffer_t tensor_v_input,  // Packed V tensor.
    input matrix_buffer_t matrix_w_oh_input,  // Packed W OH matrix.
    input matrix_buffer_t matrix_x_input);
    // Additive mask for the unmasked attention calculation.
    matrix_buffer_t matrix_mask;
    matrix_mask = '0;

    return function_model_masked_multi_head_attention(
      size_n_in,
      size_d_in,
      size_k_in,
      size_v_in,
      size_h_in,
      tensor_k_input,
      tensor_q_input,
      tensor_v_input,
      matrix_mask,
      matrix_w_oh_input,
      matrix_x_input
    );
  endfunction

  // Weight each value by its normalized query and key score.
  function automatic matrix_buffer_t function_model_scaled_dot_product_attention(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Active extent of H.
    input tensor_buffer_t tensor_k_input,  // Packed K tensor.
    input tensor_buffer_t tensor_q_input,  // Packed Q tensor.
    input tensor_buffer_t tensor_v_input,  // Packed V tensor.
    input matrix_buffer_t matrix_x_input);
    // Additive mask for the unmasked attention calculation.
    matrix_buffer_t matrix_mask;
    matrix_mask = '0;

    return attention_heads(
      int'(size_n_in),
      int'(size_k_in),
      int'(size_v_in),
      int'(size_d_in),
      int'(size_h_in),
      tensor_k_input,
      tensor_q_input,
      tensor_v_input,
      matrix_x_input,
      matrix_x_input,
      matrix_mask
    );
  endfunction

  // Assemble the sequence of projected input features.
  function automatic tensor_buffer_t function_model_inputs_vector(
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Active extent of X.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_p_in,  // Active extent of P.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Active extent of S.
    input matrix_buffer_t matrix_w_input,  // Packed W matrix.
    input tensor_buffer_t tensor_k_input,  // Packed K tensor.
    input matrix_buffer_t matrix_v_input,  // Packed V matrix.
    input tensor_buffer_t tensor_d_input,  // Packed D tensor.
    input tensor_buffer_t tensor_x_input,  // Packed X tensor.
    input array4_buffer_t array4_r_input,  // Packed R four-axis array.
    input tensor_buffer_t tensor_xi_input,  // Packed XI tensor.
    input array4_buffer_t array4_rho_input);
    // Packed results indexed by the active sequence and feature dimensions.
    tensor_buffer_t tensor_result;
    real            accumulator;
    tensor_result = '0;

    for (int l = 0; l < int'(size_l_in); l++) begin
      for (int n = 0; n < int'(size_n_in); n++) begin
        for (int d = 0; d < int'(size_d_in); d++) begin
          accumulator = 0.0;
          for (int x = 0; x < int'(size_x_in); x++) begin
            accumulator = accumulator +
              $bitstoreal(matrix_w_input[matrix_index(d, x)]) * $bitstoreal(tensor_x_input[tensor_index(l, n, x)]);
          end
          for (int i = 0; i < int'(size_r_in); i++) begin
            for (int k = 0; k < int'(size_w_in); k++) begin
              accumulator = accumulator + $bitstoreal(tensor_k_input[tensor_index(i, d, k)]) *
                $bitstoreal(array4_r_input[array4_index(l, n, i, k)]);
            end
            for (int p = 0; p < int'(size_p_in); p++) begin
              accumulator = accumulator + $bitstoreal(tensor_d_input[tensor_index(i, d, p)]) *
                $bitstoreal(array4_rho_input[array4_index(l, n, i, p)]);
            end
          end
          for (int j = 0; j < int'(size_s_in); j++) begin
            accumulator = accumulator +
              $bitstoreal(matrix_v_input[matrix_index(d, j)]) * $bitstoreal(tensor_xi_input[tensor_index(l, n, j)]);
          end
          tensor_result[tensor_index(l, n, d)] = $realtobits(accumulator);
        end
      end
    end
    return tensor_result;
  endfunction

  // Project the input sequence onto the key coordinates.
  function automatic matrix_buffer_t function_model_keys_vector(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input matrix_buffer_t matrix_k_input,  // Packed K matrix.
    input matrix_buffer_t matrix_x_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_k_output;

    // K(n;k) = X(n;d)·K(d;k)
    matrix_k_output =
      function_matrix_product(size_n_in, size_d_in, size_d_in, size_k_in, matrix_x_input, matrix_k_input);

    return matrix_k_output;

  endfunction

  // Project the input sequence onto the query coordinates.
  function automatic matrix_buffer_t function_model_queries_vector(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input matrix_buffer_t matrix_x_input,  // Packed X matrix.
    input matrix_buffer_t matrix_q_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_q_output;

    // Q(n;k) = X(n;d)·Q(d;k)
    matrix_q_output =
      function_matrix_product(size_n_in, size_d_in, size_d_in, size_k_in, matrix_x_input, matrix_q_input);

    return matrix_q_output;

  endfunction

  // Project the input sequence onto the value coordinates.
  function automatic matrix_buffer_t function_model_values_vector(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input matrix_buffer_t matrix_x_input,  // Packed X matrix.
    input matrix_buffer_t matrix_v_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_v_output;

    // V(n;v) = X(n;d)·V(d;v)
    matrix_v_output =
      function_matrix_product(size_n_in, size_d_in, size_d_in, size_v_in, matrix_x_input, matrix_v_input);

    return matrix_v_output;

  endfunction

  // Normalize features before applying the learned scale and offset.
  function automatic matrix_buffer_t function_model_layer_norm(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input matrix_buffer_t matrix_z_input,  // Packed Z matrix.
    input matrix_buffer_t matrix_gamma_input,  // Packed GAMMA matrix.
    input matrix_buffer_t matrix_beta_input);
    // Projected attention scores and weighted value samples.
    matrix_buffer_t matrix_result;
    int             features;
    real            mean;
    real            variance;
    real            delta_x;
    real            inverse_std;
    matrix_result = '0;

    features = int'(size_d_in);
    if (features == 0) begin
      return matrix_result;
    end
    for (int n = 0; n < int'(size_n_in); n++) begin
      mean = 0.0;
      for (int d = 0; d < features; d++) begin
        mean = mean + $bitstoreal(matrix_z_input[matrix_index(n, d)]);
      end
      mean     = mean / real'(features);
      variance = 0.0;
      for (int d = 0; d < features; d++) begin
        delta_x  = $bitstoreal(matrix_z_input[matrix_index(n, d)]) - mean;
        variance = variance + delta_x * delta_x;
      end
      inverse_std = 1.0 / $sqrt(variance / real'(features) + 1.0e-5);
      for (int d = 0; d < features; d++) begin
        delta_x = $bitstoreal(matrix_z_input[matrix_index(n, d)]) - mean;
        matrix_result[matrix_index(
          n, d
        )] = $realtobits(
          delta_x * inverse_std * $bitstoreal(
            matrix_gamma_input[matrix_index(n, d)]
          ) + $bitstoreal(
            matrix_beta_input[matrix_index(n, d)]
          )
        );
      end
    end
    return matrix_result;
  endfunction

  // Encode positions with alternating sine and cosine channels.
  function automatic tensor_buffer_t function_model_positional_encoding(
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input tensor_buffer_t tensor_x_input,  // Packed X tensor.
    input tensor_buffer_t tensor_pe_input);
    // Packed results indexed by the active sequence and feature dimensions.
    tensor_buffer_t tensor_result;
    real            angle;
    tensor_result = '0;

    // Adjacent sine and cosine channels share the same frequency.
    for (int l = 0; l < int'(size_l_in); l++) begin
      for (int n = 0; n < int'(size_n_in); n++) begin
        for (int d = 0; d < int'(size_d_in); d++) begin
          angle = $bitstoreal(tensor_pe_input[tensor_index(l, n, d)]) /
            10000.0 ** (2.0 * real'(int'(d / 2)) / real'(int'(size_d_in)));
          if (d % 2 == 0) begin
            tensor_result[tensor_index(l, n, d)] = $realtobits($sin(angle));
          end else begin
            tensor_result[tensor_index(l, n, d)] = $realtobits($cos(angle));
          end
        end
      end
    end
    return tensor_result;
  endfunction

  // Evaluate the FNN controller using convolutions.
  function automatic vector_buffer_t function_model_fnn_convolutional_controller(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input matrix_buffer_t matrix_w1_input,  // Packed W1 matrix.
    input vector_buffer_t vector_b1_input,  // Packed B1 vector.
    input matrix_buffer_t matrix_w2_input,  // Packed W2 matrix.
    input vector_buffer_t vector_b2_input,  // Packed B2 vector.
    input vector_buffer_t vector_x_input);
    // Partial vector results passed between arithmetic stages.
    vector_buffer_t vector_operation_int;
    vector_buffer_t vector_y_output;

    // y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    // W1(m;d)*x(n;d)
    vector_operation_int =
      function_matrix_vector_convolution(size_m_in, size_d_in, size_d_in, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, size_m_in, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(size_m_in, vector_operation_int);

    // W2(d;m)*sigmoid(.)
    vector_operation_int =
      function_matrix_vector_convolution(size_d_in, size_m_in, size_m_in, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output = function_vector_float_adder(1'b0, size_d_in, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  // Evaluate the FNN controller using matrix products.
  function automatic vector_buffer_t function_model_fnn_standard_controller(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input matrix_buffer_t matrix_w1_input,  // Packed W1 matrix.
    input vector_buffer_t vector_b1_input,  // Packed B1 vector.
    input matrix_buffer_t matrix_w2_input,  // Packed W2 matrix.
    input vector_buffer_t vector_b2_input,  // Packed B2 vector.
    input vector_buffer_t vector_x_input);
    // Partial vector results passed between arithmetic stages.
    vector_buffer_t vector_operation_int;
    vector_buffer_t vector_y_output;

    // y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    // W1(m;d)·x(n;d)
    vector_operation_int =
      function_matrix_vector_product(size_m_in, size_d_in, size_d_in, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, size_m_in, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(size_m_in, vector_operation_int);

    // W2(d;m)·sigmoid(.)
    vector_operation_int =
      function_matrix_vector_product(size_d_in, size_m_in, size_m_in, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output = function_vector_float_adder(1'b0, size_d_in, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  // Evaluate the LSTM controller using convolutions.
  function automatic vector_buffer_t function_model_lstm_convolutional_controller(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input matrix_buffer_t matrix_w1_input,  // Packed W1 matrix.
    input vector_buffer_t vector_b1_input,  // Packed B1 vector.
    input matrix_buffer_t matrix_w2_input,  // Packed W2 matrix.
    input vector_buffer_t vector_b2_input,  // Packed B2 vector.
    input vector_buffer_t vector_x_input);
    // Partial vector results passed between arithmetic stages.
    vector_buffer_t vector_operation_int;
    vector_buffer_t vector_y_output;

    // y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    // W1(m;d)*x(n;d)
    vector_operation_int =
      function_matrix_vector_convolution(size_m_in, size_d_in, size_d_in, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, size_m_in, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(size_m_in, vector_operation_int);

    // W2(d;m)*sigmoid(.)
    vector_operation_int =
      function_matrix_vector_convolution(size_d_in, size_m_in, size_m_in, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output = function_vector_float_adder(1'b0, size_d_in, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  // Evaluate the LSTM controller using matrix products.
  function automatic vector_buffer_t function_model_lstm_standard_controller(
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input matrix_buffer_t matrix_w1_input,  // Packed W1 matrix.
    input vector_buffer_t vector_b1_input,  // Packed B1 vector.
    input matrix_buffer_t matrix_w2_input,  // Packed W2 matrix.
    input vector_buffer_t vector_b2_input,  // Packed B2 vector.
    input vector_buffer_t vector_x_input);
    // Partial vector results passed between arithmetic stages.
    vector_buffer_t vector_operation_int;
    vector_buffer_t vector_y_output;

    // y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    // W1(m;d)·x(n;d)
    vector_operation_int =
      function_matrix_vector_product(size_m_in, size_d_in, size_d_in, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, size_m_in, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(size_m_in, vector_operation_int);

    // W2(d;m)·sigmoid(.)
    vector_operation_int =
      function_matrix_vector_product(size_d_in, size_m_in, size_m_in, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output = function_vector_float_adder(1'b0, size_d_in, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  // Combine masked attention with the sequence returned by the encoder.
  function automatic tensor_buffer_t function_model_decoder(
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Active extent of H.
    input tensor_buffer_t tensor_k_input,  // Packed K tensor.
    input tensor_buffer_t tensor_q_input,  // Packed Q tensor.
    input tensor_buffer_t tensor_v_input,  // Packed V tensor.
    input matrix_buffer_t matrix_w_oh_input,  // Packed W OH matrix.
    input matrix_buffer_t matrix_w1_input,  // Packed W1 matrix.
    input vector_buffer_t vector_b1_input,  // Packed B1 vector.
    input matrix_buffer_t matrix_w2_input,  // Packed W2 matrix.
    input vector_buffer_t vector_b2_input,  // Packed B2 vector.
    input tensor_buffer_t tensor_x_input,  // Packed X tensor.
    input tensor_buffer_t tensor_z_input);
    // Packed results indexed by the active sequence and feature dimensions.
    tensor_buffer_t tensor_result;
    matrix_buffer_t matrix_x;
    matrix_buffer_t matrix_y;
    matrix_buffer_t matrix_gamma;
    matrix_buffer_t matrix_beta;
    matrix_buffer_t matrix_mask;
    vector_buffer_t vector_x;
    vector_buffer_t vector_y;
    matrix_buffer_t matrix_memory;
    matrix_buffer_t matrix_zero;
    matrix_buffer_t matrix_heads;
    int             width;
    tensor_result = '0;
    matrix_x      = '0;
    matrix_y      = '0;
    matrix_gamma  = '0;
    matrix_beta   = '0;
    matrix_mask   = '0;
    vector_x      = '0;
    vector_y      = '0;
    matrix_memory = '0;
    matrix_zero   = '0;
    matrix_heads  = '0;

    for (int n = 0; n < int'(size_n_in); n++) begin
      for (int d = 0; d < int'(size_d_in); d++) begin
        matrix_gamma[matrix_index(n, d)] = ONE_DATA;  // Unit normalization gain.
      end
    end
    // Causal self-attention, followed by attention to the encoder output.
    width = int'(size_h_in) * int'(size_v_in);
    if (width > CONTROL_SIZE) begin
      return tensor_result;
    end
    for (int i = 0; i < int'(size_n_in); i++) begin
      for (int j = 0; j < int'(size_n_in); j++) begin
        if (j > i) begin
          matrix_mask[matrix_index(i, j)] = $realtobits(-1.0e30);
        end
      end
    end

    for (int l = 0; l < int'(size_l_in); l++) begin
      for (int n = 0; n < int'(size_n_in); n++) begin
        for (int d = 0; d < int'(size_d_in); d++) begin
          matrix_x[matrix_index(n, d)]      = tensor_x_input[tensor_index(l, n, d)];
          matrix_memory[matrix_index(n, d)] = tensor_z_input[tensor_index(l, n, d)];
        end
      end
      matrix_y = function_model_masked_multi_head_attention(
        size_n_in,
        size_d_in,
        size_k_in,
        size_v_in,
        size_h_in,
        tensor_k_input,
        tensor_q_input,
        tensor_v_input,
        matrix_mask,
        matrix_w_oh_input,
        matrix_x
      );
      matrix_y = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);
      matrix_heads = attention_heads(
        int'(size_n_in),
        int'(size_k_in),
        int'(size_v_in),
        int'(size_d_in),
        int'(size_h_in),
        tensor_k_input,
        tensor_q_input,
        tensor_v_input,
        matrix_x,
        matrix_memory,
        matrix_zero
      );
      matrix_y = function_matrix_product(size_n_in, CONTROL_SIZE'(width), CONTROL_SIZE'(width), size_d_in, matrix_heads,
                                         matrix_w_oh_input);
      matrix_y = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);

      // Apply the feed-forward layer independently to each token.
      for (int n = 0; n < int'(size_n_in); n++) begin
        for (int d = 0; d < int'(size_d_in); d++) begin
          vector_x[d] = matrix_x[matrix_index(n, d)];
        end
        vector_y = function_model_fnn_standard_controller(size_n_in, size_d_in, size_m_in, matrix_w1_input,
                                                          vector_b1_input, matrix_w2_input, vector_b2_input, vector_x);
        for (int d = 0; d < int'(size_d_in); d++) begin
          matrix_y[matrix_index(n, d)] = vector_y[d];
        end
      end
      matrix_y = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);
      for (int n = 0; n < int'(size_n_in); n++) begin
        for (int d = 0; d < int'(size_d_in); d++) begin
          tensor_result[tensor_index(l, n, d)] = matrix_x[matrix_index(n, d)];
        end
      end
    end
    return tensor_result;
  endfunction

  // Transform each embedded sequence using attention and feed-forward stages.
  function automatic tensor_buffer_t function_model_encoder(
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Active extent of H.
    input tensor_buffer_t tensor_k_input,  // Packed K tensor.
    input tensor_buffer_t tensor_q_input,  // Packed Q tensor.
    input tensor_buffer_t tensor_v_input,  // Packed V tensor.
    input matrix_buffer_t matrix_w_oh_input,  // Packed W OH matrix.
    input matrix_buffer_t matrix_w1_input,  // Packed W1 matrix.
    input vector_buffer_t vector_b1_input,  // Packed B1 vector.
    input matrix_buffer_t matrix_w2_input,  // Packed W2 matrix.
    input vector_buffer_t vector_b2_input,  // Packed B2 vector.
    input tensor_buffer_t tensor_x_input);
    // Packed results indexed by the active sequence and feature dimensions.
    tensor_buffer_t tensor_result;
    matrix_buffer_t matrix_x;
    matrix_buffer_t matrix_y;
    matrix_buffer_t matrix_gamma;
    matrix_buffer_t matrix_beta;
    matrix_buffer_t matrix_mask;
    vector_buffer_t vector_x;
    vector_buffer_t vector_y;
    tensor_result = '0;
    matrix_x      = '0;
    matrix_y      = '0;
    matrix_gamma  = '0;
    matrix_beta   = '0;
    matrix_mask   = '0;
    vector_x      = '0;
    vector_y      = '0;

    for (int n = 0; n < int'(size_n_in); n++) begin
      for (int d = 0; d < int'(size_d_in); d++) begin
        matrix_gamma[matrix_index(n, d)] = ONE_DATA;  // Unit normalization gain.
      end
    end

    for (int l = 0; l < int'(size_l_in); l++) begin
      for (int n = 0; n < int'(size_n_in); n++) begin
        for (int d = 0; d < int'(size_d_in); d++) begin
          matrix_x[matrix_index(n, d)] = tensor_x_input[tensor_index(l, n, d)];
        end
      end
      matrix_y = function_model_masked_multi_head_attention(
        size_n_in,
        size_d_in,
        size_k_in,
        size_v_in,
        size_h_in,
        tensor_k_input,
        tensor_q_input,
        tensor_v_input,
        matrix_mask,
        matrix_w_oh_input,
        matrix_x
      );
      matrix_y = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);

      // Apply the feed-forward layer independently to each token.
      for (int n = 0; n < int'(size_n_in); n++) begin
        for (int d = 0; d < int'(size_d_in); d++) begin
          vector_x[d] = matrix_x[matrix_index(n, d)];
        end
        vector_y = function_model_fnn_standard_controller(size_n_in, size_d_in, size_m_in, matrix_w1_input,
                                                          vector_b1_input, matrix_w2_input, vector_b2_input, vector_x);
        for (int d = 0; d < int'(size_d_in); d++) begin
          matrix_y[matrix_index(n, d)] = vector_y[d];
        end
      end
      matrix_y = function_matrix_float_adder(1'b0, size_n_in, size_d_in, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(size_n_in, size_d_in, matrix_y, matrix_gamma, matrix_beta);
      for (int n = 0; n < int'(size_n_in); n++) begin
        for (int d = 0; d < int'(size_d_in); d++) begin
          tensor_result[tensor_index(l, n, d)] = matrix_x[matrix_index(n, d)];
        end
      end
    end
    return tensor_result;
  endfunction

  // Connect the encoder and decoder sequences through the attention model.
  function automatic tensor_buffer_t function_model_controller(
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_d_in,  // Active extent of D.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input logic [CONTROL_SIZE-1:0] size_k_in,  // Active extent of K.
    input logic [CONTROL_SIZE-1:0] size_v_in,  // Active extent of V.
    input logic [CONTROL_SIZE-1:0] size_h_in,  // Active extent of H.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Active extent of X.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_p_in,  // Active extent of P.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Active extent of S.
    input tensor_buffer_t tensor_k_input,  // Read weights in packed order.
    input tensor_buffer_t tensor_q_input,  // Packed Q tensor.
    input tensor_buffer_t tensor_v_input,  // Auxiliary weights in packed order.
    input matrix_buffer_t matrix_w_oh_input,  // Packed W OH matrix.
    input matrix_buffer_t matrix_w1_input,  // Packed W1 matrix.
    input vector_buffer_t vector_b1_input,  // Packed B1 vector.
    input matrix_buffer_t matrix_w2_input,  // Packed W2 matrix.
    input vector_buffer_t vector_b2_input,  // Packed B2 vector.
    input matrix_buffer_t matrix_w_i_input,  // Packed W I matrix.
    input tensor_buffer_t tensor_k_i_input,  // Packed K I tensor.
    input matrix_buffer_t matrix_v_i_input,  // Packed V I matrix.
    input tensor_buffer_t tensor_d_i_input,  // Packed D I tensor.
    input tensor_buffer_t tensor_x_i_input,  // Packed X I tensor.
    input array4_buffer_t array4_r_i_input,  // Packed R I four-axis array.
    input tensor_buffer_t tensor_xi_i_input,  // Packed XI I tensor.
    input array4_buffer_t array4_rho_i_input,  // Packed RHO I four-axis array.
    input matrix_buffer_t matrix_w_o_input,  // Packed W O matrix.
    input tensor_buffer_t tensor_k_o_input,  // Packed K O tensor.
    input matrix_buffer_t matrix_v_o_input,  // Packed V O matrix.
    input tensor_buffer_t tensor_d_o_input,  // Packed D O tensor.
    input tensor_buffer_t tensor_x_o_input,  // Packed X O tensor.
    input array4_buffer_t array4_r_o_input,  // Packed R O four-axis array.
    input tensor_buffer_t tensor_xi_o_input,  // Packed XI O tensor.
    input array4_buffer_t array4_rho_o_input,  // Packed RHO O four-axis array.
    input tensor_buffer_t tensor_pe_input);
    // Input and intermediate sequences for the attention layers.
    tensor_buffer_t tensor_i;
    tensor_buffer_t tensor_o;
    tensor_buffer_t tensor_pe;
    tensor_buffer_t tensor_z;
    tensor_i  = '0;
    tensor_o  = '0;
    tensor_pe = '0;
    tensor_z  = '0;

    tensor_i = function_model_inputs_vector(
      size_l_in,
      size_n_in,
      size_d_in,
      size_k_in,
      size_v_in,
      size_x_in,
      size_w_in,
      size_r_in,
      size_p_in,
      size_s_in,
      matrix_w_i_input,
      tensor_k_i_input,
      matrix_v_i_input,
      tensor_d_i_input,
      tensor_x_i_input,
      array4_r_i_input,
      tensor_xi_i_input,
      array4_rho_i_input
    );
    tensor_pe = function_model_positional_encoding(size_l_in, size_n_in, size_d_in, tensor_i, tensor_pe_input);
    tensor_i = function_tensor_float_adder(1'b0, size_l_in, size_n_in, size_d_in, tensor_i, tensor_pe);

    tensor_o = function_model_inputs_vector(
      size_l_in,
      size_n_in,
      size_d_in,
      size_k_in,
      size_v_in,
      size_x_in,
      size_w_in,
      size_r_in,
      size_p_in,
      size_s_in,
      matrix_w_o_input,
      tensor_k_o_input,
      matrix_v_o_input,
      tensor_d_o_input,
      tensor_x_o_input,
      array4_r_o_input,
      tensor_xi_o_input,
      array4_rho_o_input
    );
    tensor_pe = function_model_positional_encoding(size_l_in, size_n_in, size_d_in, tensor_o, tensor_pe_input);
    tensor_o = function_tensor_float_adder(1'b0, size_l_in, size_n_in, size_d_in, tensor_o, tensor_pe);

    tensor_z = function_model_encoder(
      size_l_in,
      size_n_in,
      size_d_in,
      size_m_in,
      size_k_in,
      size_v_in,
      size_h_in,
      tensor_k_input,
      tensor_q_input,
      tensor_v_input,
      matrix_w_oh_input,
      matrix_w1_input,
      vector_b1_input,
      matrix_w2_input,
      vector_b2_input,
      tensor_i
    );
    return function_model_decoder(
      size_l_in,
      size_n_in,
      size_d_in,
      size_m_in,
      size_k_in,
      size_v_in,
      size_h_in,
      tensor_k_input,
      tensor_q_input,
      tensor_v_input,
      matrix_w_oh_input,
      matrix_w1_input,
      vector_b1_input,
      matrix_w2_input,
      vector_b2_input,
      tensor_o,
      tensor_z
    );
  endfunction

  function automatic logic fp_less(input ann_word_t a,  // Left floating-point operand.
                                   input ann_word_t b);
    return $bitstoreal(a) < $bitstoreal(b);
  endfunction

  function automatic ann_word_t fp_add(input ann_word_t a,  // Left floating-point operand.
                                       input ann_word_t b);
    return $realtobits($bitstoreal(a) + $bitstoreal(b));
  endfunction

  function automatic ann_word_t fp_sub(input ann_word_t a,  // Left floating-point operand.
                                       input ann_word_t b);
    return $realtobits($bitstoreal(a) - $bitstoreal(b));
  endfunction

  function automatic ann_word_t fp_mul(input ann_word_t a,  // Left floating-point operand.
                                       input ann_word_t b);
    return $realtobits($bitstoreal(a) * $bitstoreal(b));
  endfunction

  function automatic ann_word_t fp_div(input ann_word_t a,  // Left floating-point operand.
                                       input ann_word_t b);
    if (b[62:0] == 0) return ZERO_DATA;
    return $realtobits($bitstoreal(a) / $bitstoreal(b));
  endfunction

  // Evaluate the square root in real arithmetic and encode the result as binary64.
  function automatic ann_word_t fp_sqrt(input ann_word_t a  /* Binary64 operand. */);
    return $realtobits($sqrt($bitstoreal(a)));
  endfunction

  // Evaluate gates with a nonpositive exponent to avoid overflow.
  function automatic ann_word_t exp_negative(input ann_word_t a  /* Binary64 operand. */);
    // Decode the input before choosing the sign of the exponential argument.
    real x;
    x = $bitstoreal(a);
    return $realtobits($exp(x > 0.0 ? -x : x));
  endfunction

  // Apply the scalar sigmoid model to a binary64 word.
  function automatic ann_word_t logistic(input ann_word_t a  /* Binary64 operand. */);
    return function_scalar_logistic(a);
  endfunction

  // Apply the scalar hyperbolic tangent model to a binary64 word.
  function automatic ann_word_t fp_tanh(input ann_word_t a  /* Binary64 operand. */);
    return function_scalar_tanh(a);
  endfunction
endpackage : model_ann_controller_verilog_pkg
