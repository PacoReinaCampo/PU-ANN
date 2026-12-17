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

package model_ann_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::DATA_SIZE;
  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Packed buffers hold up to CONTROL_SIZE columns, including concatenated heads.
  function automatic matrix_buffer attention_head (
    input int rows,
    input int keys,
    input int vals,
    input matrix_buffer matrix_query,
    input matrix_buffer matrix_key,
    input matrix_buffer matrix_value,
    input matrix_buffer matrix_mask
    );
    matrix_buffer matrix_result;
    vector_buffer vector_score;
    real score, peak, total, weight;
    matrix_result = '0;
    vector_score = '0;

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
        score = score / $sqrt(real'(keys)) + $bitstoreal(matrix_mask[matrix_index(i, j)]);
        vector_score[j] = $realtobits(score);
        if (score > peak) begin
          peak = score;
        end
      end

      // Subtract the row maximum before exponentiation.
      total = 0.0;
      for (int j = 0; j < rows; j++) begin
        weight = $exp($bitstoreal(vector_score[j]) - peak);
        vector_score[j] = $realtobits(weight);
        total = total + weight;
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

  function automatic matrix_buffer attention_heads (
    input int rows,
    input int keys,
    input int vals,
    input int features,
    input int heads,
    input tensor_buffer tensor_k,
    input tensor_buffer tensor_q,
    input tensor_buffer tensor_v,
    input matrix_buffer matrix_x,
    input matrix_buffer matrix_memory,
    input matrix_buffer matrix_mask
    );
    matrix_buffer matrix_key, matrix_query, matrix_value, matrix_head, matrix_result;
    real q_sum, k_sum, v_sum;
    matrix_key = '0;
    matrix_query = '0;
    matrix_value = '0;
    matrix_head = '0;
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
            k_sum = k_sum + $bitstoreal(matrix_memory[matrix_index(i, d)]) * $bitstoreal(tensor_k[tensor_index(h, d, k)]);
          end
          matrix_query[matrix_index(i, k)] = $realtobits(q_sum);
          matrix_key[matrix_index(i, k)] = $realtobits(k_sum);
        end
        for (int v = 0; v < vals; v++) begin
          v_sum = 0.0;
          for (int d = 0; d < features; d++) begin
            v_sum = v_sum + $bitstoreal(matrix_memory[matrix_index(i, d)]) * $bitstoreal(tensor_v[tensor_index(h, d, v)]);
          end
          matrix_value[matrix_index(i, v)] = $realtobits(v_sum);
        end
      end
      matrix_head = attention_head(rows, keys, vals, matrix_query, matrix_key, matrix_value, matrix_mask);
      for (int i = 0; i < rows; i++) begin
        for (int v = 0; v < vals; v++) begin
          matrix_result[matrix_index(i, h * vals + v)] = matrix_head[matrix_index(i, v)];
        end
      end
    end
    return matrix_result;
  endfunction

  function automatic matrix_buffer function_model_masked_multi_head_attention(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN,
                                                                              input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input, input tensor_buffer tensor_v_input,
                                                                              input matrix_buffer matrix_m_input, input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_x_input);
    matrix_buffer matrix_heads;
    int width;
    matrix_heads = '0;

    width = int'(SIZE_H_IN) * int'(SIZE_V_IN);
    if (width > CONTROL_SIZE) begin
      return matrix_heads;
    end
    matrix_heads = attention_heads(int'(SIZE_N_IN), int'(SIZE_K_IN), int'(SIZE_V_IN),
      int'(SIZE_D_IN), int'(SIZE_H_IN), tensor_k_input, tensor_q_input, tensor_v_input,
      matrix_x_input, matrix_x_input, matrix_m_input);
    return function_matrix_product(SIZE_N_IN, CONTROL_SIZE'(width), CONTROL_SIZE'(width), SIZE_D_IN, matrix_heads, matrix_w_oh_input);
  endfunction

  function automatic matrix_buffer function_model_masked_scaled_dot_product_attention(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN,
                                                                                      input matrix_buffer matrix_k_input, input matrix_buffer matrix_q_input, input matrix_buffer matrix_v_input, input matrix_buffer matrix_m_input,
                                                                                      input matrix_buffer matrix_x_input);
    matrix_buffer matrix_key, matrix_query, matrix_value;
    matrix_key = '0;
    matrix_query = '0;
    matrix_value = '0;

    matrix_key = function_model_keys_vector(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, matrix_k_input, matrix_x_input);
    matrix_query = function_model_queries_vector(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, matrix_x_input, matrix_q_input);
    matrix_value = function_model_values_vector(SIZE_N_IN, SIZE_D_IN, SIZE_V_IN, matrix_x_input, matrix_v_input);
    return attention_head(int'(SIZE_N_IN), int'(SIZE_K_IN), int'(SIZE_V_IN),
      matrix_query, matrix_key, matrix_value, matrix_m_input);
  endfunction

  function automatic matrix_buffer function_model_multi_head_attention(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN,
                                                                       input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input, input tensor_buffer tensor_v_input,
                                                                       input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_x_input);
    matrix_buffer matrix_mask;
    matrix_mask = '0;

    return function_model_masked_multi_head_attention(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, SIZE_V_IN,
      SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_mask, matrix_w_oh_input, matrix_x_input);
  endfunction

  function automatic matrix_buffer function_model_scaled_dot_product_attention(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN,
                                                                               input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input, input tensor_buffer tensor_v_input,
                                                                               input matrix_buffer matrix_x_input);
    matrix_buffer matrix_mask;
    matrix_mask = '0;

    return attention_heads(int'(SIZE_N_IN), int'(SIZE_K_IN), int'(SIZE_V_IN),
      int'(SIZE_D_IN), int'(SIZE_H_IN), tensor_k_input, tensor_q_input, tensor_v_input,
      matrix_x_input, matrix_x_input, matrix_mask);
  endfunction

  function automatic tensor_buffer function_model_inputs_vector(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN,
                                                                input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN, input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN,
                                                                input logic [CONTROL_SIZE-1:0] SIZE_P_IN, input logic [CONTROL_SIZE-1:0] SIZE_S_IN, input matrix_buffer matrix_w_input, input tensor_buffer tensor_k_input, input matrix_buffer matrix_v_input,
                                                                input tensor_buffer tensor_d_input, input tensor_buffer tensor_x_input, input array4_buffer array4_r_input, input tensor_buffer tensor_xi_input, input array4_buffer array4_rho_input);
    tensor_buffer tensor_result;
    real accumulator;
    tensor_result = '0;

    for (int l = 0; l < int'(SIZE_L_IN); l++) begin
      for (int n = 0; n < int'(SIZE_N_IN); n++) begin
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          accumulator = 0.0;
          for (int x = 0; x < int'(SIZE_X_IN); x++) begin
            accumulator = accumulator + $bitstoreal(matrix_w_input[matrix_index(d, x)]) * $bitstoreal(tensor_x_input[tensor_index(l, n, x)]);
          end
          for (int i = 0; i < int'(SIZE_R_IN); i++) begin
            for (int k = 0; k < int'(SIZE_W_IN); k++) begin
              accumulator = accumulator + $bitstoreal(tensor_k_input[tensor_index(i, d, k)]) * $bitstoreal(array4_r_input[array4_index(l, n, i, k)]);
            end
            for (int p = 0; p < int'(SIZE_P_IN); p++) begin
              accumulator = accumulator + $bitstoreal(tensor_d_input[tensor_index(i, d, p)]) * $bitstoreal(array4_rho_input[array4_index(l, n, i, p)]);
            end
          end
          for (int j = 0; j < int'(SIZE_S_IN); j++) begin
            accumulator = accumulator + $bitstoreal(matrix_v_input[matrix_index(d, j)]) * $bitstoreal(tensor_xi_input[tensor_index(l, n, j)]);
          end
          tensor_result[tensor_index(l, n, d)] = $realtobits(accumulator);
        end
      end
    end
    return tensor_result;
  endfunction

  function automatic matrix_buffer function_model_keys_vector(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input matrix_buffer matrix_k_input,
                                                              input matrix_buffer matrix_x_input);
    matrix_buffer matrix_k_output;

    // K(n;k) = X(n;d)·K(d;k)
    matrix_k_output = function_matrix_product(SIZE_N_IN, SIZE_D_IN, SIZE_D_IN, SIZE_K_IN, matrix_x_input, matrix_k_input);

    return matrix_k_output;

  endfunction

  function automatic matrix_buffer function_model_queries_vector(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input matrix_buffer matrix_x_input,
                                                                 input matrix_buffer matrix_q_input);
    matrix_buffer matrix_q_output;

    // Q(n;k) = X(n;d)·Q(d;k)
    matrix_q_output = function_matrix_product(SIZE_N_IN, SIZE_D_IN, SIZE_D_IN, SIZE_K_IN, matrix_x_input, matrix_q_input);

    return matrix_q_output;

  endfunction

  function automatic matrix_buffer function_model_values_vector(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input matrix_buffer matrix_x_input,
                                                                input matrix_buffer matrix_v_input);
    matrix_buffer matrix_v_output;

    // V(n;v) = X(n;d)·V(d;v)
    matrix_v_output = function_matrix_product(SIZE_N_IN, SIZE_D_IN, SIZE_D_IN, SIZE_V_IN, matrix_x_input, matrix_v_input);

    return matrix_v_output;

  endfunction

  function automatic matrix_buffer function_model_layer_norm(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input matrix_buffer matrix_z_input, input matrix_buffer matrix_gamma_input,
                                                             input matrix_buffer matrix_beta_input);
    matrix_buffer matrix_result;
    int features;
    real mean, variance, delta_x, inverse_std;
    matrix_result = '0;

    features = int'(SIZE_D_IN);
    if (features == 0) begin
      return matrix_result;
    end
    for (int n = 0; n < int'(SIZE_N_IN); n++) begin
      mean = 0.0;
      for (int d = 0; d < features; d++) begin
        mean = mean + $bitstoreal(matrix_z_input[matrix_index(n, d)]);
      end
      mean = mean / real'(features);
      variance = 0.0;
      for (int d = 0; d < features; d++) begin
        delta_x = $bitstoreal(matrix_z_input[matrix_index(n, d)]) - mean;
        variance = variance + delta_x * delta_x;
      end
      inverse_std = 1.0 / $sqrt(variance / real'(features) + 1.0e-5);
      for (int d = 0; d < features; d++) begin
        delta_x = $bitstoreal(matrix_z_input[matrix_index(n, d)]) - mean;
        matrix_result[matrix_index(n, d)] = $realtobits(delta_x * inverse_std * $bitstoreal(matrix_gamma_input[matrix_index(n, d)]) + $bitstoreal(matrix_beta_input[matrix_index(n, d)]));
      end
    end
    return matrix_result;
  endfunction

  function automatic tensor_buffer function_model_positional_encoding(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input tensor_buffer tensor_x_input,
                                                                      input tensor_buffer tensor_pe_input);
    tensor_buffer tensor_result;
    real angle;
    tensor_result = '0;

    // Adjacent sine and cosine channels share the same frequency.
    for (int l = 0; l < int'(SIZE_L_IN); l++) begin
      for (int n = 0; n < int'(SIZE_N_IN); n++) begin
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          angle = $bitstoreal(tensor_pe_input[tensor_index(l, n, d)]) / 10000.0 ** (2.0 * real'(int'(d / 2)) / real'(int'(SIZE_D_IN)));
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

  function automatic vector_buffer function_model_fnn_convolutional_controller(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w1_input,
                                                                               input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input vector_buffer vector_x_input);
    vector_buffer vector_operation_int;
    vector_buffer vector_y_output;

    // y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    // W1(m;d)*x(n;d)
    vector_operation_int = function_matrix_vector_convolution(SIZE_M_IN, SIZE_D_IN, SIZE_D_IN, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, SIZE_M_IN, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(SIZE_M_IN, vector_operation_int);

    // W2(d;m)*sigmoid(.)
    vector_operation_int = function_matrix_vector_convolution(SIZE_D_IN, SIZE_M_IN, SIZE_M_IN, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output      = function_vector_float_adder(1'b0, SIZE_D_IN, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  function automatic vector_buffer function_model_fnn_standard_controller(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w1_input,
                                                                          input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input vector_buffer vector_x_input);
    vector_buffer vector_operation_int;
    vector_buffer vector_y_output;

    // y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    // W1(m;d)·x(n;d)
    vector_operation_int = function_matrix_vector_product(SIZE_M_IN, SIZE_D_IN, SIZE_D_IN, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, SIZE_M_IN, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(SIZE_M_IN, vector_operation_int);

    // W2(d;m)·sigmoid(.)
    vector_operation_int = function_matrix_vector_product(SIZE_D_IN, SIZE_M_IN, SIZE_M_IN, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output      = function_vector_float_adder(1'b0, SIZE_D_IN, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  function automatic vector_buffer function_model_lstm_convolutional_controller(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w1_input,
                                                                                input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input vector_buffer vector_x_input);
    vector_buffer vector_operation_int;
    vector_buffer vector_y_output;

    // y(n;d) = W2(d;m)*(sigmoid(W1(m;d)*x(n;d) + b1(m))) + b2(d)

    // W1(m;d)*x(n;d)
    vector_operation_int = function_matrix_vector_convolution(SIZE_M_IN, SIZE_D_IN, SIZE_D_IN, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, SIZE_M_IN, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(SIZE_M_IN, vector_operation_int);

    // W2(d;m)*sigmoid(.)
    vector_operation_int = function_matrix_vector_convolution(SIZE_D_IN, SIZE_M_IN, SIZE_M_IN, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output      = function_vector_float_adder(1'b0, SIZE_D_IN, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  function automatic vector_buffer function_model_lstm_standard_controller(input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN, input matrix_buffer matrix_w1_input,
                                                                           input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input vector_buffer vector_x_input);
    vector_buffer vector_operation_int;
    vector_buffer vector_y_output;

    // y(n;d) = W2(d;m)·(sigmoid(W1(m;d)·x(n;d) + b1(m))) + b2(d)

    // W1(m;d)·x(n;d)
    vector_operation_int = function_matrix_vector_product(SIZE_M_IN, SIZE_D_IN, SIZE_D_IN, matrix_w1_input, vector_x_input);

    // b1(m)
    vector_operation_int = function_vector_float_adder(1'b0, SIZE_M_IN, vector_operation_int, vector_b1_input);

    // sigmoid(.)
    vector_operation_int = function_vector_logistic(SIZE_M_IN, vector_operation_int);

    // W2(d;m)·sigmoid(.)
    vector_operation_int = function_matrix_vector_product(SIZE_D_IN, SIZE_M_IN, SIZE_M_IN, matrix_w2_input, vector_operation_int);

    // b2(d)
    vector_y_output      = function_vector_float_adder(1'b0, SIZE_D_IN, vector_operation_int, vector_b2_input);

    return vector_y_output;

  endfunction

  function automatic tensor_buffer function_model_decoder(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN,
                                                          input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input,
                                                          input tensor_buffer tensor_v_input, input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_w1_input, input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input,
                                                          input vector_buffer vector_b2_input, input tensor_buffer tensor_x_input, input tensor_buffer tensor_z_input);
    tensor_buffer tensor_result;
    matrix_buffer matrix_x, matrix_y, matrix_gamma, matrix_beta, matrix_mask;
    vector_buffer vector_x, vector_y;
    matrix_buffer matrix_memory, matrix_zero, matrix_heads;
    int width;
    tensor_result = '0;
    matrix_x = '0;
    matrix_y = '0;
    matrix_gamma = '0;
    matrix_beta = '0;
    matrix_mask = '0;
    vector_x = '0;
    vector_y = '0;
    matrix_memory = '0;
    matrix_zero = '0;
    matrix_heads = '0;

    for (int n = 0; n < int'(SIZE_N_IN); n++) begin
      for (int d = 0; d < int'(SIZE_D_IN); d++) begin
        matrix_gamma[matrix_index(n, d)] = ONE_DATA;
      end
    end
    // Causal self-attention, followed by attention to the encoder output.
    width = int'(SIZE_H_IN) * int'(SIZE_V_IN);
    if (width > CONTROL_SIZE) begin
      return tensor_result;
    end
    for (int i = 0; i < int'(SIZE_N_IN); i++) begin
      for (int j = 0; j < int'(SIZE_N_IN); j++) begin
        if (j > i) begin
          matrix_mask[matrix_index(i, j)] = $realtobits(-1.0e30);
        end
      end
    end

    for (int l = 0; l < int'(SIZE_L_IN); l++) begin
      for (int n = 0; n < int'(SIZE_N_IN); n++) begin
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          matrix_x[matrix_index(n, d)] = tensor_x_input[tensor_index(l, n, d)];
          matrix_memory[matrix_index(n, d)] = tensor_z_input[tensor_index(l, n, d)];
        end
      end
      matrix_y = function_model_masked_multi_head_attention(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, SIZE_V_IN,
        SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_mask, matrix_w_oh_input, matrix_x);
      matrix_y = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_y, matrix_gamma, matrix_beta);
      matrix_heads = attention_heads(int'(SIZE_N_IN), int'(SIZE_K_IN), int'(SIZE_V_IN),
        int'(SIZE_D_IN), int'(SIZE_H_IN), tensor_k_input, tensor_q_input, tensor_v_input,
        matrix_x, matrix_memory, matrix_zero);
      matrix_y = function_matrix_product(SIZE_N_IN, CONTROL_SIZE'(width), CONTROL_SIZE'(width), SIZE_D_IN,
        matrix_heads, matrix_w_oh_input);
      matrix_y = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_y, matrix_gamma, matrix_beta);

      // Apply the feed-forward layer independently to each token.
      for (int n = 0; n < int'(SIZE_N_IN); n++) begin
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          vector_x[d] = matrix_x[matrix_index(n, d)];
        end
        vector_y = function_model_fnn_standard_controller(SIZE_N_IN, SIZE_D_IN, SIZE_M_IN,
          matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, vector_x);
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          matrix_y[matrix_index(n, d)] = vector_y[d];
        end
      end
      matrix_y = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_y, matrix_gamma, matrix_beta);
      for (int n = 0; n < int'(SIZE_N_IN); n++) begin
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          tensor_result[tensor_index(l, n, d)] = matrix_x[matrix_index(n, d)];
        end
      end
    end
    return tensor_result;
  endfunction

  function automatic tensor_buffer function_model_encoder(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN,
                                                          input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input,
                                                          input tensor_buffer tensor_v_input, input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_w1_input, input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input,
                                                          input vector_buffer vector_b2_input, input tensor_buffer tensor_x_input);
    tensor_buffer tensor_result;
    matrix_buffer matrix_x, matrix_y, matrix_gamma, matrix_beta, matrix_mask;
    vector_buffer vector_x, vector_y;
    tensor_result = '0;
    matrix_x = '0;
    matrix_y = '0;
    matrix_gamma = '0;
    matrix_beta = '0;
    matrix_mask = '0;
    vector_x = '0;
    vector_y = '0;

    for (int n = 0; n < int'(SIZE_N_IN); n++) begin
      for (int d = 0; d < int'(SIZE_D_IN); d++) begin
        matrix_gamma[matrix_index(n, d)] = ONE_DATA;
      end
    end

    for (int l = 0; l < int'(SIZE_L_IN); l++) begin
      for (int n = 0; n < int'(SIZE_N_IN); n++) begin
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          matrix_x[matrix_index(n, d)] = tensor_x_input[tensor_index(l, n, d)];
        end
      end
      matrix_y = function_model_masked_multi_head_attention(SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, SIZE_V_IN,
        SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_mask, matrix_w_oh_input, matrix_x);
      matrix_y = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_y, matrix_gamma, matrix_beta);

      // Apply the feed-forward layer independently to each token.
      for (int n = 0; n < int'(SIZE_N_IN); n++) begin
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          vector_x[d] = matrix_x[matrix_index(n, d)];
        end
        vector_y = function_model_fnn_standard_controller(SIZE_N_IN, SIZE_D_IN, SIZE_M_IN,
          matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, vector_x);
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          matrix_y[matrix_index(n, d)] = vector_y[d];
        end
      end
      matrix_y = function_matrix_float_adder(1'b0, SIZE_N_IN, SIZE_D_IN, matrix_x, matrix_y);
      matrix_x = function_model_layer_norm(SIZE_N_IN, SIZE_D_IN, matrix_y, matrix_gamma, matrix_beta);
      for (int n = 0; n < int'(SIZE_N_IN); n++) begin
        for (int d = 0; d < int'(SIZE_D_IN); d++) begin
          tensor_result[tensor_index(l, n, d)] = matrix_x[matrix_index(n, d)];
        end
      end
    end
    return tensor_result;
  endfunction

  function automatic tensor_buffer function_model_controller(input logic [CONTROL_SIZE-1:0] SIZE_L_IN, input logic [CONTROL_SIZE-1:0] SIZE_N_IN, input logic [CONTROL_SIZE-1:0] SIZE_D_IN, input logic [CONTROL_SIZE-1:0] SIZE_M_IN,
                                                             input logic [CONTROL_SIZE-1:0] SIZE_K_IN, input logic [CONTROL_SIZE-1:0] SIZE_V_IN, input logic [CONTROL_SIZE-1:0] SIZE_H_IN, input logic [CONTROL_SIZE-1:0] SIZE_X_IN,
                                                             input logic [CONTROL_SIZE-1:0] SIZE_W_IN, input logic [CONTROL_SIZE-1:0] SIZE_R_IN, input logic [CONTROL_SIZE-1:0] SIZE_P_IN, input logic [CONTROL_SIZE-1:0] SIZE_S_IN,
                                                             input tensor_buffer tensor_k_input, input tensor_buffer tensor_q_input, input tensor_buffer tensor_v_input, input matrix_buffer matrix_w_oh_input, input matrix_buffer matrix_w1_input,
                                                             input vector_buffer vector_b1_input, input matrix_buffer matrix_w2_input, input vector_buffer vector_b2_input, input matrix_buffer matrix_w_i_input, input tensor_buffer tensor_k_i_input,
                                                             input matrix_buffer matrix_v_i_input, input tensor_buffer tensor_d_i_input, input tensor_buffer tensor_x_i_input, input array4_buffer array4_r_i_input, input tensor_buffer tensor_xi_i_input,
                                                             input array4_buffer array4_rho_i_input, input matrix_buffer matrix_w_o_input, input tensor_buffer tensor_k_o_input, input matrix_buffer matrix_v_o_input, input tensor_buffer tensor_d_o_input,
                                                             input tensor_buffer tensor_x_o_input, input array4_buffer array4_r_o_input, input tensor_buffer tensor_xi_o_input, input array4_buffer array4_rho_o_input, input tensor_buffer tensor_pe_input);
    tensor_buffer tensor_i, tensor_o, tensor_pe, tensor_z;
    tensor_i = '0;
    tensor_o = '0;
    tensor_pe = '0;
    tensor_z = '0;

    tensor_i = function_model_inputs_vector(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, SIZE_V_IN,
      SIZE_X_IN, SIZE_W_IN, SIZE_R_IN, SIZE_P_IN, SIZE_S_IN, matrix_w_i_input, tensor_k_i_input,
      matrix_v_i_input, tensor_d_i_input, tensor_x_i_input, array4_r_i_input, tensor_xi_i_input, array4_rho_i_input);
    tensor_pe = function_model_positional_encoding(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, tensor_i, tensor_pe_input);
    tensor_i = function_tensor_float_adder(1'b0, SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, tensor_i, tensor_pe);

    tensor_o = function_model_inputs_vector(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, SIZE_K_IN, SIZE_V_IN,
      SIZE_X_IN, SIZE_W_IN, SIZE_R_IN, SIZE_P_IN, SIZE_S_IN, matrix_w_o_input, tensor_k_o_input,
      matrix_v_o_input, tensor_d_o_input, tensor_x_o_input, array4_r_o_input, tensor_xi_o_input, array4_rho_o_input);
    tensor_pe = function_model_positional_encoding(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, tensor_o, tensor_pe_input);
    tensor_o = function_tensor_float_adder(1'b0, SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, tensor_o, tensor_pe);

    tensor_z = function_model_encoder(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, SIZE_M_IN, SIZE_K_IN, SIZE_V_IN,
      SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_w_oh_input,
      matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, tensor_i);
    return function_model_decoder(SIZE_L_IN, SIZE_N_IN, SIZE_D_IN, SIZE_M_IN, SIZE_K_IN, SIZE_V_IN,
      SIZE_H_IN, tensor_k_input, tensor_q_input, tensor_v_input, matrix_w_oh_input,
      matrix_w1_input, vector_b1_input, matrix_w2_input, vector_b2_input, tensor_o, tensor_z);
  endfunction

  // Each stream carries binary64 data. Use real values only inside the model.
  typedef logic [63:0] ann_word;

  function automatic logic fp_less(input ann_word a, b);
    return $bitstoreal(a) < $bitstoreal(b);
  endfunction

  function automatic ann_word fp_add(input ann_word a, b);
    return $realtobits($bitstoreal(a) + $bitstoreal(b));
  endfunction

  function automatic ann_word fp_sub(input ann_word a, b);
    return $realtobits($bitstoreal(a) - $bitstoreal(b));
  endfunction

  function automatic ann_word fp_mul(input ann_word a, b);
    return $realtobits($bitstoreal(a) * $bitstoreal(b));
  endfunction

  function automatic ann_word fp_div(input ann_word a, b);
    if (b[62:0] == 0) return ZERO_DATA;
    return $realtobits($bitstoreal(a) / $bitstoreal(b));
  endfunction

  function automatic ann_word fp_sqrt(input ann_word a);
    return $realtobits($sqrt($bitstoreal(a)));
  endfunction

  // Evaluate gates with a nonpositive exponent to avoid overflow.
  function automatic ann_word exp_negative(input ann_word a);
    real x;
    x = $bitstoreal(a);
    return $realtobits($exp(x > 0.0 ? -x : x));
  endfunction

  function automatic ann_word logistic(input ann_word a);
    return function_scalar_logistic(a);
  endfunction

  function automatic ann_word fp_tanh(input ann_word a);
    return function_scalar_tanh(a);
  endfunction
endpackage
