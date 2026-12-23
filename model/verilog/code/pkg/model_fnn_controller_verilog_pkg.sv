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

// Group the FNN controller interface declarations for use by dependent design units.
package model_fnn_controller_verilog_pkg;

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Return the related parameter updates as a single packed result.
  typedef struct packed {
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t matrix_w_output;
    tensor_buffer_t tensor_k_output;
    matrix_buffer_t matrix_v_output;
    tensor_buffer_t tensor_d_output;
    matrix_buffer_t matrix_u_output;
    vector_buffer_t vector_b_output;
  } trainer_output_t;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Difference successive vector samples along the time axis.
  function automatic matrix_buffer_t function_trainer_vector_differentiation(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [DATA_SIZE-1:0] length_in,  // Spacing for successive differences.
    input matrix_buffer_t vector_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_output;

    // Data Inputs
    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        if (t == 0) begin
          vector_output[matrix_index(t, l)] = ZERO_DATA;  // No preceding sample at this boundary.
        end else begin
          scalar_operation_int =
            function_scalar_float_adder(1'b1, vector_input[matrix_index(t, l)], vector_input[matrix_index(t-1, l)]);

          vector_output[matrix_index(t, l)] = function_scalar_float_multiplier(scalar_operation_int, length_in);
        end
      end
    end

    return vector_output;

  endfunction

  // Difference successive matrix samples along the time axis.
  function automatic tensor_buffer_t function_trainer_matrix_differentiation(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [DATA_SIZE-1:0] length_in,  // Spacing for successive differences.
    input tensor_buffer_t matrix_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    tensor_buffer_t                 matrix_output;

    // Data Inputs
    for (int t = 0; t < size_t_in; t++) begin
      for (int i = 0; i < size_r_in; i++) begin
        for (int l = 0; l < size_l_in; l++) begin
          if (t == 0) begin
            matrix_output[tensor_index(t, i, l)] = ZERO_DATA;  // No preceding sample at this boundary.
          end else begin
            scalar_operation_int = function_scalar_float_adder(1'b1, matrix_input[tensor_index(t, i, l)],
                                                               matrix_input[tensor_index(t-1, i, l)]);

            matrix_output[tensor_index(t, i, l)] = function_scalar_float_multiplier(scalar_operation_int, length_in);
          end
        end
      end
    end

    return matrix_output;

  endfunction

  // Evaluate the FNN controller using convolutions.
  function automatic vector_buffer_t function_model_fnn_convolutional_controller(
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Active extent of X.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Active extent of S.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input matrix_buffer_t matrix_w_input,  // Input weights in packed order.
    input tensor_buffer_t tensor_k_input,  // Read weights in packed order.
    input matrix_buffer_t matrix_u_input,  // Recurrent weights in packed order.
    input matrix_buffer_t matrix_v_input,  // Auxiliary weights in packed order.
    input tensor_buffer_t tensor_d_input,  // Read feature weights in packed order.
    input vector_buffer_t vector_b_input,  // Bias by hidden unit.
    input vector_buffer_t vector_x_input,  // Input samples in packed order.
    input matrix_buffer_t matrix_r_input,  // Read vectors in packed order.
    input vector_buffer_t vector_xi_input,  // Auxiliary samples in packed order.
    input matrix_buffer_t matrix_rho_input,  // Read features in packed order.
    input vector_buffer_t vector_h_input);
    // Packed partial results of the matrix operations.
    matrix_buffer_t matrix_operation_int;
    vector_buffer_t vector_one_operation_int;
    vector_buffer_t vector_two_operation_int;
    vector_buffer_t vector_h_output;

    // h(t;l) = sigmoid(W(l;x)*x(t;x) + K(i;l;k)*r(t;i;k) + D(i;l;m)*rho(t;i;m) + V(l;s)*xi(t;s) + U(l;l)*h(t-1;l) + b(l))

    // K(i;l;k)*r(t;i;k)
    matrix_operation_int = function_tensor_matrix_convolution(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                              tensor_k_input, matrix_r_input);

    vector_one_operation_int = function_vector_summation(size_l_in, size_r_in, matrix_operation_int);

    // W(l;x)*x(t;x)
    vector_two_operation_int =
      function_matrix_vector_convolution(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_one_operation_int =
      function_vector_float_adder(1'b0, size_l_in, vector_one_operation_int, vector_two_operation_int);

    // V(l;s)*xi(t;s)
    vector_two_operation_int =
      function_matrix_vector_convolution(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_one_operation_int =
      function_vector_float_adder(1'b0, size_l_in, vector_one_operation_int, vector_two_operation_int);

    // D(i;l;m)*rho(t;i;m)
    matrix_operation_int = function_tensor_matrix_convolution(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                              tensor_d_input, matrix_rho_input);

    vector_two_operation_int = function_vector_summation(size_l_in, size_r_in, matrix_operation_int);

    // b(l)
    vector_one_operation_int = function_vector_float_adder(1'b0, size_l_in, vector_b_input, vector_two_operation_int);

    // U(l;l)*h(t-1;l)
    vector_two_operation_int =
      function_matrix_vector_convolution(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_one_operation_int =
      function_vector_float_adder(1'b0, size_l_in, vector_one_operation_int, vector_two_operation_int);

    // logistic(h(t;l))
    vector_h_output = function_vector_logistic(size_l_in, vector_one_operation_int);

    return vector_h_output;

  endfunction

  // Evaluate the FNN controller using matrix products.
  function automatic vector_buffer_t function_model_fnn_standard_controller(
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Active extent of X.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Active extent of S.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input matrix_buffer_t matrix_w_input,  // Input weights in packed order.
    input tensor_buffer_t tensor_k_input,  // Read weights in packed order.
    input matrix_buffer_t matrix_u_input,  // Recurrent weights in packed order.
    input matrix_buffer_t matrix_v_input,  // Auxiliary weights in packed order.
    input tensor_buffer_t tensor_d_input,  // Read feature weights in packed order.
    input vector_buffer_t vector_b_input,  // Bias by hidden unit.
    input vector_buffer_t vector_x_input,  // Input samples in packed order.
    input matrix_buffer_t matrix_r_input,  // Read vectors in packed order.
    input vector_buffer_t vector_xi_input,  // Auxiliary samples in packed order.
    input matrix_buffer_t matrix_rho_input,  // Read features in packed order.
    input vector_buffer_t vector_h_input);
    // Packed partial results of the matrix operations.
    matrix_buffer_t matrix_operation_int;
    vector_buffer_t vector_one_operation_int;
    vector_buffer_t vector_two_operation_int;
    vector_buffer_t vector_h_output;

    // h(t;l) = sigmoid(W(l;x)·x(t;x) + K(i;l;k)·r(t;i;k) + D(i;l;m)·rho(t;i;m) + V(l;s)·xi(t;s) + U(l;l)·h(t-1;l) + b(l))

    // K(i;l;k)·r(t;i;k)
    matrix_operation_int = function_tensor_matrix_product(size_r_in, size_l_in, size_w_in, size_r_in, size_w_in,
                                                          tensor_k_input, matrix_r_input);

    vector_one_operation_int = function_vector_summation(size_l_in, size_r_in, matrix_operation_int);

    // W(l;x)·x(t;x)
    vector_two_operation_int =
      function_matrix_vector_product(size_l_in, size_x_in, size_x_in, matrix_w_input, vector_x_input);

    vector_one_operation_int =
      function_vector_float_adder(1'b0, size_l_in, vector_one_operation_int, vector_two_operation_int);

    // V(l;s)·xi(t;s)
    vector_two_operation_int =
      function_matrix_vector_product(size_l_in, size_s_in, size_s_in, matrix_v_input, vector_xi_input);

    vector_one_operation_int =
      function_vector_float_adder(1'b0, size_l_in, vector_one_operation_int, vector_two_operation_int);

    // D(i;l;m)·rho(t;i;m)
    matrix_operation_int = function_tensor_matrix_product(size_r_in, size_l_in, size_m_in, size_r_in, size_m_in,
                                                          tensor_d_input, matrix_rho_input);

    vector_two_operation_int = function_vector_summation(size_l_in, size_r_in, matrix_operation_int);

    // b(l)
    vector_one_operation_int = function_vector_float_adder(1'b0, size_l_in, vector_b_input, vector_two_operation_int);

    // U(l;l)·h(t-1;l)
    vector_two_operation_int =
      function_matrix_vector_product(size_l_in, size_l_in, size_l_in, matrix_u_input, vector_h_input);

    vector_one_operation_int =
      function_vector_float_adder(1'b0, size_l_in, vector_one_operation_int, vector_two_operation_int);

    // logistic(h(t;l))
    vector_h_output = function_vector_logistic(size_l_in, vector_one_operation_int);

    return vector_h_output;

  endfunction

  // Compute the W update for the FNN controller.
  function automatic matrix_buffer_t function_model_fnn_w_trainer(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Active extent of X.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input matrix_buffer_t vector_x_input,  // Input samples in packed order.
    input matrix_buffer_t vector_h_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 matrix_w_output;

    // dW(l;x) = summation(d*(t;l) · x(t;x))[t in 0 to T]

    matrix_w_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int x = 0; x < size_x_in; x++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], vector_x_input[matrix_index(t, x)]);

          matrix_w_output[matrix_index(l, x)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_w_output[matrix_index(l, x)]);
        end
      end
    end

    return matrix_w_output;

  endfunction

  // Compute the K update for the FNN controller.
  function automatic tensor_buffer_t function_model_fnn_k_trainer(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input tensor_buffer_t matrix_r_input,  // Read vectors in packed order.
    input matrix_buffer_t vector_h_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_dh_int;
    tensor_buffer_t                 tensor_k_output;

    // dK(l;i;k) = summation(d*(t;l) · r(t;i;k))[t in 0 to T-1]

    tensor_k_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int k = 0; k < size_w_in; k++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)],
                                                                    matrix_r_input[tensor_index(t, i, k)]);

            tensor_k_output[tensor_index(l, i, k)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_k_output[tensor_index(l, i, k)]);
          end
        end
      end
    end

    return tensor_k_output;

  endfunction

  // Compute the U update for the FNN controller.
  function automatic matrix_buffer_t function_model_fnn_u_trainer(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input matrix_buffer_t vector_h_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 matrix_u_output;

    // dU(l;m) = summation(d*(t+1;l) · h(t;l))[t in 0 to T-1]

    matrix_u_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int m = 0; m < size_l_in; m++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], vector_h_input[matrix_index(t, m)]);

          matrix_u_output[matrix_index(l, m)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_u_output[matrix_index(l, m)]);
        end
      end
    end

    return matrix_u_output;

  endfunction

  // Compute the V update for the FNN controller.
  function automatic matrix_buffer_t function_model_fnn_v_trainer(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Active extent of S.
    input matrix_buffer_t vector_xi_input,  // Auxiliary samples in packed order.
    input matrix_buffer_t vector_h_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_dh_int;
    matrix_buffer_t                 matrix_v_output;

    // dV(l;s) = summation(d*(t;l) · xi(t;s))[t in 0 to T-1]

    matrix_v_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int s = 0; s < size_s_in; s++) begin
          scalar_operation_int =
            function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)], vector_xi_input[matrix_index(t, s)]);

          matrix_v_output[matrix_index(l, s)] =
            function_scalar_float_adder(1'b0, scalar_operation_int, matrix_v_output[matrix_index(l, s)]);
        end
      end
    end

    return matrix_v_output;

  endfunction

  // Compute the D update for the FNN controller.
  function automatic tensor_buffer_t function_model_fnn_d_trainer(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input tensor_buffer_t matrix_rho_input,  // Read features in packed order.
    input matrix_buffer_t vector_h_input);
    // Scratch space for intermediate arithmetic and accumulated outputs.
    logic           [DATA_SIZE-1:0] scalar_operation_int;
    matrix_buffer_t                 vector_dh_int;
    tensor_buffer_t                 tensor_d_output;

    // dD(l;i;m) = summation(d*(t;l) · rho(t;i;m))[t in 0 to T-1]

    tensor_d_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        for (int i = 0; i < size_r_in; i++) begin
          for (int m = 0; m < size_m_in; m++) begin
            scalar_operation_int = function_scalar_float_multiplier(vector_dh_int[matrix_index(t, l)],
                                                                    matrix_rho_input[tensor_index(t, i, m)]);

            tensor_d_output[tensor_index(l, i, m)] =
              function_scalar_float_adder(1'b0, scalar_operation_int, tensor_d_output[tensor_index(l, i, m)]);
          end
        end
      end
    end

    return tensor_d_output;

  endfunction

  // Compute the B update for the FNN controller.
  function automatic vector_buffer_t function_model_fnn_b_trainer(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input matrix_buffer_t vector_h_input);
    // Hidden output differences indexed by time and feature.
    matrix_buffer_t vector_dh_int;
    vector_buffer_t vector_b_output;

    // db(l) = summation(d*(t+1;l))[t in 0 to T]

    vector_b_output = '0;

    vector_dh_int = function_trainer_vector_differentiation(size_t_in, size_l_in, ONE_DATA, vector_h_input);

    for (int t = 0; t < size_t_in; t++) begin
      for (int l = 0; l < size_l_in; l++) begin
        vector_b_output[l] =  // Accumulate the bias over time.
          function_scalar_float_adder(1'b0, vector_dh_int[matrix_index(t, l)], vector_b_output[l]);
      end
    end

    return vector_b_output;

  endfunction

  // Compute the parameter updates for the FNN controller.
  function automatic trainer_output_t function_model_fnn_trainer(
    input logic [CONTROL_SIZE-1:0] size_t_in,  // Active extent of T.
    input logic [CONTROL_SIZE-1:0] size_x_in,  // Active extent of X.
    input logic [CONTROL_SIZE-1:0] size_y_in,  // Active extent of Y.
    input logic [CONTROL_SIZE-1:0] size_n_in,  // Active extent of N.
    input logic [CONTROL_SIZE-1:0] size_w_in,  // Active extent of W.
    input logic [CONTROL_SIZE-1:0] size_l_in,  // Active extent of L.
    input logic [CONTROL_SIZE-1:0] size_r_in,  // Active extent of R.
    input logic [CONTROL_SIZE-1:0] size_s_in,  // Active extent of S.
    input logic [CONTROL_SIZE-1:0] size_m_in,  // Active extent of M.
    input matrix_buffer_t vector_w_x_input,  // Packed W X vector.
    input tensor_buffer_t matrix_w_r_input,  // Packed W R matrix.
    input matrix_buffer_t vector_w_xi_input,  // Packed W XI vector.
    input tensor_buffer_t matrix_w_rho_input,  // Packed W RHO matrix.
    input matrix_buffer_t vector_w_h_input,  // Packed W H vector.
    input matrix_buffer_t vector_k_x_input,  // Packed K X vector.
    input tensor_buffer_t matrix_k_r_input,  // Packed K R matrix.
    input matrix_buffer_t vector_k_xi_input,  // Packed K XI vector.
    input tensor_buffer_t matrix_k_rho_input,  // Packed K RHO matrix.
    input matrix_buffer_t vector_k_h_input,  // Packed K H vector.
    input matrix_buffer_t vector_v_x_input,  // Packed V X vector.
    input tensor_buffer_t matrix_v_r_input,  // Packed V R matrix.
    input matrix_buffer_t vector_v_xi_input,  // Packed V XI vector.
    input tensor_buffer_t matrix_v_rho_input,  // Packed V RHO matrix.
    input matrix_buffer_t vector_v_h_input,  // Packed V H vector.
    input matrix_buffer_t vector_d_x_input,  // Packed D X vector.
    input tensor_buffer_t matrix_d_r_input,  // Packed D R matrix.
    input matrix_buffer_t vector_d_xi_input,  // Packed D XI vector.
    input tensor_buffer_t matrix_d_rho_input,  // Packed D RHO matrix.
    input matrix_buffer_t vector_d_h_input,  // Packed D H vector.
    input matrix_buffer_t vector_u_x_input,  // Packed U X vector.
    input tensor_buffer_t matrix_u_r_input,  // Packed U R matrix.
    input matrix_buffer_t vector_u_xi_input,  // Packed U XI vector.
    input tensor_buffer_t matrix_u_rho_input,  // Packed U RHO matrix.
    input matrix_buffer_t vector_u_h_input,  // Packed U H vector.
    input matrix_buffer_t vector_b_x_input,  // Packed B X vector.
    input tensor_buffer_t matrix_b_r_input,  // Packed B R matrix.
    input matrix_buffer_t vector_b_xi_input,  // Packed B XI vector.
    input tensor_buffer_t matrix_b_rho_input,  // Packed B RHO matrix.
    input matrix_buffer_t vector_b_h_input);
    // Retain the matrix result in the packed data representation.
    matrix_buffer_t  matrix_w_output;
    tensor_buffer_t  tensor_k_output;
    matrix_buffer_t  matrix_v_output;
    tensor_buffer_t  tensor_d_output;
    matrix_buffer_t  matrix_u_output;
    vector_buffer_t  vector_b_output;
    trainer_output_t trainer_fnn_output;

    // TRAINER_STATE

    matrix_w_output = function_model_fnn_w_trainer(size_t_in, size_x_in, size_l_in, vector_w_x_input, vector_w_h_input);

    tensor_k_output =
      function_model_fnn_k_trainer(size_t_in, size_w_in, size_l_in, size_r_in, matrix_k_r_input, vector_k_h_input);

    matrix_u_output = function_model_fnn_u_trainer(size_t_in, size_l_in, vector_u_h_input);

    tensor_d_output =
      function_model_fnn_d_trainer(size_t_in, size_l_in, size_r_in, size_m_in, matrix_d_rho_input, vector_d_h_input);

    matrix_v_output =
      function_model_fnn_v_trainer(size_t_in, size_l_in, size_s_in, vector_v_xi_input, vector_v_h_input);

    vector_b_output = function_model_fnn_b_trainer(size_t_in, size_l_in, vector_b_h_input);

    trainer_fnn_output.matrix_w_output = matrix_w_output;
    trainer_fnn_output.tensor_k_output = tensor_k_output;
    trainer_fnn_output.matrix_v_output = matrix_v_output;
    trainer_fnn_output.tensor_d_output = tensor_d_output;
    trainer_fnn_output.matrix_u_output = matrix_u_output;
    trainer_fnn_output.vector_b_output = vector_b_output;

    return trainer_fnn_output;

  endfunction

endpackage : model_fnn_controller_verilog_pkg
