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

// Coordinate the convolutional FNN streams for a controller update.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module model_controller #(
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

  // Qualify incoming samples on the W path.
  input W_IN_L_ENABLE,
  input W_IN_X_ENABLE,

  // Coordinate sample transfers on the W path.
  output reg W_OUT_L_ENABLE,
  output reg W_OUT_X_ENABLE,

  // Qualify incoming samples on the K path.
  input K_IN_I_ENABLE,
  input K_IN_L_ENABLE,
  input K_IN_K_ENABLE,

  // Coordinate sample transfers on the K path.
  output reg K_OUT_I_ENABLE,
  output reg K_OUT_L_ENABLE,
  output reg K_OUT_K_ENABLE,

  // Qualify incoming samples on the D path.
  input D_IN_I_ENABLE,
  input D_IN_L_ENABLE,
  input D_IN_M_ENABLE,

  // Coordinate sample transfers on the D path.
  output reg D_OUT_I_ENABLE,
  output reg D_OUT_L_ENABLE,
  output reg D_OUT_M_ENABLE,

  // Qualify incoming samples on the U path.
  input U_IN_L_ENABLE,
  input U_IN_P_ENABLE,

  // Coordinate sample transfers on the U path.
  output reg U_OUT_L_ENABLE,
  output reg U_OUT_P_ENABLE,

  // Qualify incoming samples on the V path.
  input V_IN_L_ENABLE,
  input V_IN_S_ENABLE,

  // Coordinate sample transfers on the V path.
  output reg V_OUT_L_ENABLE,
  output reg V_OUT_S_ENABLE,

  // Qualify incoming samples on the B path.
  input B_IN_ENABLE,

  // Coordinate sample transfers on the B path.
  output reg B_OUT_ENABLE,

  // Qualify incoming samples on the X path.
  input X_IN_ENABLE,

  // Coordinate sample transfers on the X path.
  output reg X_OUT_ENABLE,

  // Qualify incoming samples on the R path.
  input R_IN_I_ENABLE,
  input R_IN_K_ENABLE,

  // Coordinate sample transfers on the R path.
  output reg R_OUT_I_ENABLE,
  output reg R_OUT_K_ENABLE,

  // Qualify incoming samples on the RHO path.
  input RHO_IN_I_ENABLE,
  input RHO_IN_M_ENABLE,

  // Coordinate sample transfers on the RHO path.
  output reg RHO_OUT_I_ENABLE,
  output reg RHO_OUT_M_ENABLE,

  // Qualify incoming samples on the XI path.
  input XI_IN_ENABLE,

  // Coordinate sample transfers on the XI path.
  output reg XI_OUT_ENABLE,

  // Qualify incoming samples on the H path.
  input H_IN_ENABLE,

  // Coordinate sample transfers on the H path.
  output reg H_OUT_ENABLE,

  // Coordinate sample transfers on the H path.
  output reg H_ENABLE,

  // Extent of each active dimension.
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_S_IN,
  input [CONTROL_SIZE-1:0] SIZE_M_IN,

  // Input sample words for the W, D, K, U, V, B streams.
  input [DATA_SIZE-1:0] W_IN,
  input [DATA_SIZE-1:0] D_IN,
  input [DATA_SIZE-1:0] K_IN,
  input [DATA_SIZE-1:0] U_IN,
  input [DATA_SIZE-1:0] V_IN,
  input [DATA_SIZE-1:0] B_IN,

  // Input sample words for the X, R, RHO, XI, H streams.
  input [DATA_SIZE-1:0] X_IN,
  input [DATA_SIZE-1:0] R_IN,
  input [DATA_SIZE-1:0] RHO_IN,
  input [DATA_SIZE-1:0] XI_IN,
  input [DATA_SIZE-1:0] H_IN,

  // Output sample words for the H stream.
  output reg [DATA_SIZE-1:0] H_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_math_verilog_pkg::*;
  import model_fnn_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Inputs:
  // W_IN [L,X],   X_IN   [X]
  // K_IN [R,L,W], R_IN   [R,W]
  // D_IN [R,L,M], RHO_IN [R,M]
  // V_IN [L,S],   XI_IN  [S]
  // U_IN [L,L],   H_IN   [L]
  // B_IN [L]

  // Outputs:
  // H_OUT [L]

  // States:
  // INPUT_R_STATE, CLEAN_IN_R_STATE
  // INPUT_L_STATE, CLEAN_IN_L_STATE
  // INPUT_M_STATE, CLEAN_IN_M_STATE
  // INPUT_P_STATE, CLEAN_IN_P_STATE
  // INPUT_S_STATE, CLEAN_IN_S_STATE
  // INPUT_W_STATE, CLEAN_IN_W_STATE
  // INPUT_X_STATE, CLEAN_IN_X_STATE

  // OUTPUT_L_STATE, CLEAN_OUT_L_STATE

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  typedef enum logic [2:0] {
    STATE_STARTER_W_IN,
    STATE_INPUT_W_IN_L,
    STATE_INPUT_W_IN_X,
    STATE_CLEAN_W_IN_L,
    STATE_CLEAN_W_IN_X
  } controller_w_in_fsm_t;

  // States for the K stream handshake.
  typedef enum logic [2:0] {
    STATE_STARTER_K_IN,
    STATE_INPUT_K_IN_I,
    STATE_INPUT_K_IN_L,
    STATE_INPUT_K_IN_K,
    STATE_CLEAN_K_IN_I,
    STATE_CLEAN_K_IN_L,
    STATE_CLEAN_K_IN_K
  } controller_k_in_fsm_t;

  // States for the U stream handshake.
  typedef enum logic [2:0] {
    STATE_STARTER_U_IN,
    STATE_INPUT_U_IN_L,
    STATE_INPUT_U_IN_P,
    STATE_CLEAN_U_IN_L,
    STATE_CLEAN_U_IN_P
  } controller_u_in_fsm_t;

  // States for the V stream handshake.
  typedef enum logic [2:0] {
    STATE_STARTER_V_IN,
    STATE_INPUT_V_IN_L,
    STATE_INPUT_V_IN_S,
    STATE_CLEAN_V_IN_L,
    STATE_CLEAN_V_IN_S
  } controller_v_in_fsm_t;

  // States for the D stream handshake.
  typedef enum logic [2:0] {
    STATE_STARTER_D_IN,
    STATE_INPUT_D_IN_I,
    STATE_INPUT_D_IN_L,
    STATE_INPUT_D_IN_M,
    STATE_CLEAN_D_IN_I,
    STATE_CLEAN_D_IN_L,
    STATE_CLEAN_D_IN_M
  } controller_d_in_fsm_t;

  // States for the B stream handshake.
  typedef enum logic [1:0] {
    STATE_STARTER_B_IN,
    STATE_INPUT_B_IN_L,
    STATE_CLEAN_B_IN_L
  } controller_b_in_fsm_t;

  // States for the X stream handshake.
  typedef enum logic [1:0] {
    STATE_STARTER_X_IN,
    STATE_INPUT_X_IN_X,
    STATE_CLEAN_X_IN_X
  } controller_x_in_fsm_t;

  // States for the R stream handshake.
  typedef enum logic [2:0] {
    STATE_STARTER_R_IN,
    STATE_INPUT_R_IN_I,
    STATE_INPUT_R_IN_K,
    STATE_CLEAN_R_IN_I,
    STATE_CLEAN_R_IN_K
  } controller_r_in_fsm_t;

  // States for the RHO stream handshake.
  typedef enum logic [2:0] {
    STATE_STARTER_RHO_IN,
    STATE_INPUT_RHO_IN_I,
    STATE_INPUT_RHO_IN_M,
    STATE_CLEAN_RHO_IN_I,
    STATE_CLEAN_RHO_IN_M
  } controller_rho_in_fsm_t;

  // States for the XI stream handshake.
  typedef enum logic [1:0] {
    STATE_STARTER_XI_IN,
    STATE_INPUT_XI_IN_S,
    STATE_CLEAN_XI_IN_S
  } controller_xi_in_fsm_t;

  // States for the H stream handshake.
  typedef enum logic [1:0] {
    STATE_STARTER_H_IN,
    STATE_CLEAN_H_IN_L,
    STATE_INPUT_H_IN_L
  } controller_h_in_fsm_t;

  // States for the H stream handshake.
  typedef enum logic [1:0] {
    STATE_STARTER_H_OUT,
    STATE_CLEAN_H_OUT_L,
    STATE_OUTPUT_H_OUT_L
  } controller_h_out_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Finite State Machine
  controller_w_in_fsm_t controller_w_in_fsm_int = STATE_STARTER_W_IN;
  controller_k_in_fsm_t controller_k_in_fsm_int = STATE_STARTER_K_IN;
  controller_u_in_fsm_t controller_u_in_fsm_int = STATE_STARTER_U_IN;
  controller_v_in_fsm_t controller_v_in_fsm_int = STATE_STARTER_V_IN;
  controller_d_in_fsm_t controller_d_in_fsm_int = STATE_STARTER_D_IN;
  controller_b_in_fsm_t controller_b_in_fsm_int = STATE_STARTER_B_IN;

  // Current handshake states for the independent sample streams.
  controller_x_in_fsm_t   controller_x_in_fsm_int = STATE_STARTER_X_IN;
  controller_r_in_fsm_t   controller_r_in_fsm_int = STATE_STARTER_R_IN;
  controller_xi_in_fsm_t  controller_xi_in_fsm_int = STATE_STARTER_XI_IN;
  controller_rho_in_fsm_t controller_rho_in_fsm_int = STATE_STARTER_RHO_IN;
  controller_h_in_fsm_t   controller_h_in_fsm_int = STATE_STARTER_H_IN;

  // Current handshake states for the independent sample streams.
  controller_h_out_fsm_t controller_h_out_fsm_int = STATE_STARTER_H_OUT;

  // Buffer
  // Collect incoming samples in packed order for the model functions.
  matrix_buffer_t matrix_w_in_int;
  tensor_buffer_t tensor_k_in_int;
  matrix_buffer_t matrix_u_in_int;
  matrix_buffer_t matrix_v_in_int;
  tensor_buffer_t tensor_d_in_int;
  vector_buffer_t vector_b_in_int;

  // Collect incoming samples in packed order for the model functions.
  vector_buffer_t vector_x_in_int;
  matrix_buffer_t matrix_r_in_int;
  vector_buffer_t vector_xi_in_int;
  matrix_buffer_t matrix_rho_in_int;
  vector_buffer_t vector_h_in_int;

  // Hold packed results while transferring individual output samples.
  vector_buffer_t vector_h_out_int;

  // Control Internal
  reg [CONTROL_SIZE-1:0] index_l_w_in_loop;
  reg [CONTROL_SIZE-1:0] index_x_w_in_loop;

  // Track the active coordinates of the K stream.
  reg [CONTROL_SIZE-1:0] index_i_k_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_k_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_k_in_loop;

  // Track the active coordinates of the U stream.
  reg [CONTROL_SIZE-1:0] index_l_u_in_loop;
  reg [CONTROL_SIZE-1:0] index_p_u_in_loop;

  // Track the active coordinates of the V stream.
  reg [CONTROL_SIZE-1:0] index_l_v_in_loop;
  reg [CONTROL_SIZE-1:0] index_s_v_in_loop;

  // Track the active coordinates of the D stream.
  reg [CONTROL_SIZE-1:0] index_i_d_in_loop;
  reg [CONTROL_SIZE-1:0] index_l_d_in_loop;
  reg [CONTROL_SIZE-1:0] index_m_d_in_loop;

  // Track the active coordinates of the B stream.
  reg [CONTROL_SIZE-1:0] index_l_b_in_loop;

  // Track the active coordinates of the X stream.
  reg [CONTROL_SIZE-1:0] index_x_x_in_loop;

  // Track the active coordinates of the R stream.
  reg [CONTROL_SIZE-1:0] index_i_r_in_loop;
  reg [CONTROL_SIZE-1:0] index_k_r_in_loop;

  // Track the active coordinates of the RHO stream.
  reg [CONTROL_SIZE-1:0] index_i_rho_in_loop;
  reg [CONTROL_SIZE-1:0] index_m_rho_in_loop;

  // Track the active coordinates of the XI stream.
  reg [CONTROL_SIZE-1:0] index_s_xi_in_loop;

  // Track the active coordinates of the H stream.
  reg [CONTROL_SIZE-1:0] index_l_h_in_loop;

  // Track the active coordinates of the H stream.
  reg [CONTROL_SIZE-1:0] index_l_h_out_loop;

  // Retain input handshake flags until the required samples are available.
  reg data_w_in_enable_int;
  reg data_k_in_enable_int;
  reg data_u_in_enable_int;
  reg data_v_in_enable_int;
  reg data_d_in_enable_int;
  reg data_b_in_enable_int;

  // Retain input handshake flags until the required samples are available.
  reg data_x_in_enable_int;
  reg data_r_in_enable_int;
  reg data_xi_in_enable_int;
  reg data_rho_in_enable_int;
  reg data_h_in_enable_int;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Capture W samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_w_in_fsm
    if (RST == 1'b0) begin
      controller_w_in_fsm_int <= STATE_STARTER_W_IN;

      // Control Outputs
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;

      // Control Internal
      index_l_w_in_loop <= ZERO_CONTROL;
      index_x_w_in_loop <= ZERO_CONTROL;

      data_w_in_enable_int <= 1'b0;

    end else begin

      case (controller_w_in_fsm_int)
        STATE_STARTER_W_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            W_OUT_L_ENABLE <= 1'b1;
            W_OUT_X_ENABLE <= 1'b1;

            // Control Internal
            index_l_w_in_loop <= ZERO_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b0;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_L;
          end else begin
            // Control Outputs
            W_OUT_L_ENABLE <= 1'b0;
            W_OUT_X_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_W_IN_L: begin  // STEP 1

          if ((W_IN_L_ENABLE == 1'b1) && (W_IN_X_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(int'(index_l_w_in_loop), int'(index_x_w_in_loop))] <= W_IN;

            // FSM Control
            if (index_x_w_in_loop == SIZE_X_IN - ONE_CONTROL) begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_L;
            end else begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_X;
            end
          end

          // Control Outputs
          W_OUT_L_ENABLE <= 1'b0;
          W_OUT_X_ENABLE <= 1'b0;

        end
        STATE_INPUT_W_IN_X: begin  // STEP 2

          if (W_IN_X_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_w_in_int[matrix_index(int'(index_l_w_in_loop), int'(index_x_w_in_loop))] <= W_IN;

            // FSM Control
            if (index_x_w_in_loop == SIZE_X_IN - ONE_CONTROL) begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_L;
            end else begin
              controller_w_in_fsm_int <= STATE_CLEAN_W_IN_X;
            end
          end

          // Control Outputs
          W_OUT_X_ENABLE <= 1'b0;

        end
        STATE_CLEAN_W_IN_L: begin  // STEP 3

          if ((index_l_w_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_x_w_in_loop == SIZE_X_IN - ONE_CONTROL)) begin
            // Control Outputs
            W_OUT_L_ENABLE <= 1'b1;
            W_OUT_X_ENABLE <= 1'b1;

            // Control Internal
            index_l_w_in_loop <= ZERO_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;

            data_w_in_enable_int <= 1'b1;

            // FSM Control
            controller_w_in_fsm_int <= STATE_STARTER_W_IN;
          end else
            if ((index_l_w_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_x_w_in_loop == SIZE_X_IN - ONE_CONTROL)) begin
            // Control Outputs
            W_OUT_L_ENABLE <= 1'b1;
            W_OUT_X_ENABLE <= 1'b1;

            // Control Internal
            index_l_w_in_loop <= index_l_w_in_loop + ONE_CONTROL;
            index_x_w_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_L;
          end

        end
        STATE_CLEAN_W_IN_X: begin  // STEP 4

          if (index_x_w_in_loop < SIZE_X_IN - ONE_CONTROL) begin
            // Control Outputs
            W_OUT_X_ENABLE <= 1'b1;

            // Control Internal
            index_x_w_in_loop <= index_x_w_in_loop + ONE_CONTROL;

            // FSM Control
            controller_w_in_fsm_int <= STATE_INPUT_W_IN_X;
          end

        end
        default: begin
          // FSM Control
          controller_w_in_fsm_int <= STATE_STARTER_W_IN;
        end
      endcase
    end
  end

  // Capture K samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_k_in_fsm
    if (RST == 1'b0) begin
      controller_k_in_fsm_int <= STATE_STARTER_K_IN;

      // Control Outputs
      K_OUT_I_ENABLE <= 1'b0;
      K_OUT_L_ENABLE <= 1'b0;
      K_OUT_K_ENABLE <= 1'b0;

      // Control Internal
      index_i_k_in_loop <= ZERO_CONTROL;
      index_l_k_in_loop <= ZERO_CONTROL;
      index_k_k_in_loop <= ZERO_CONTROL;

      data_k_in_enable_int <= 1'b0;

    end else begin

      case (controller_k_in_fsm_int)
        STATE_STARTER_K_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            K_OUT_I_ENABLE <= 1'b1;
            K_OUT_L_ENABLE <= 1'b1;
            K_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= 1'b0;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          end else begin
            // Control Outputs
            K_OUT_I_ENABLE <= 1'b0;
            K_OUT_L_ENABLE <= 1'b0;
            K_OUT_K_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_K_IN_I: begin  // STEP 1

          if ((K_IN_I_ENABLE == 1'b1) && (K_IN_L_ENABLE == 1'b1) && (K_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(
              int'(index_i_k_in_loop), int'(index_l_k_in_loop), int'(index_k_k_in_loop)
            )] <= K_IN;

            // FSM Control
            if ((index_l_k_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            end else if (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
            end else begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end
          end

          // Control Outputs
          K_OUT_I_ENABLE <= 1'b0;
          K_OUT_L_ENABLE <= 1'b0;
          K_OUT_K_ENABLE <= 1'b0;

        end
        STATE_INPUT_K_IN_L: begin  // STEP 2

          if ((K_IN_L_ENABLE == 1'b1) && (K_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(
              int'(index_i_k_in_loop), int'(index_l_k_in_loop), int'(index_k_k_in_loop)
            )] <= K_IN;

            // FSM Control
            if ((index_l_k_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            end else if (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
            end else begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end
          end

          // Control Outputs
          K_OUT_L_ENABLE <= 1'b0;
          K_OUT_K_ENABLE <= 1'b0;

        end
        STATE_INPUT_K_IN_K: begin  // STEP 3

          if (K_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_k_in_int[tensor_index(
              int'(index_i_k_in_loop), int'(index_l_k_in_loop), int'(index_k_k_in_loop)
            )] <= K_IN;

            // FSM Control
            if ((index_l_k_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_I;
            end else if (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_L;
            end else begin
              controller_k_in_fsm_int <= STATE_CLEAN_K_IN_K;
            end
          end

          // Control Outputs
          K_OUT_K_ENABLE <= 1'b0;

        end
        STATE_CLEAN_K_IN_I: begin  // STEP 3

          if ((index_i_k_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_l_k_in_loop == SIZE_L_IN - ONE_CONTROL) &&
              (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            K_OUT_I_ENABLE <= 1'b1;
            K_OUT_L_ENABLE <= 1'b1;
            K_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= ZERO_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            data_k_in_enable_int <= 1'b1;

            // FSM Control
            controller_k_in_fsm_int <= STATE_STARTER_K_IN;
          end else if ((index_i_k_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_l_k_in_loop == SIZE_L_IN - ONE_CONTROL)
                       && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            K_OUT_I_ENABLE <= 1'b1;
            K_OUT_L_ENABLE <= 1'b1;
            K_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_i_k_in_loop <= index_i_k_in_loop + ONE_CONTROL;
            index_l_k_in_loop <= ZERO_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_I;
          end

        end
        STATE_CLEAN_K_IN_L: begin  // STEP 3

          if ((index_l_k_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_k_k_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            K_OUT_L_ENABLE <= 1'b1;
            K_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_l_k_in_loop <= index_l_k_in_loop + ONE_CONTROL;
            index_k_k_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_L;
          end

        end
        STATE_CLEAN_K_IN_K: begin  // STEP 4

          if (index_k_k_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            K_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_k_k_in_loop <= index_k_k_in_loop + ONE_CONTROL;

            // FSM Control
            controller_k_in_fsm_int <= STATE_INPUT_K_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_k_in_fsm_int <= STATE_STARTER_K_IN;
        end
      endcase
    end
  end

  // Capture U samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_u_in_fsm
    if (RST == 1'b0) begin
      controller_u_in_fsm_int <= STATE_STARTER_U_IN;

      // Control Outputs
      U_OUT_L_ENABLE <= 1'b0;
      U_OUT_P_ENABLE <= 1'b0;

      // Control Internal
      index_l_u_in_loop <= ZERO_CONTROL;
      index_p_u_in_loop <= ZERO_CONTROL;

      data_u_in_enable_int <= 1'b0;

    end else begin

      case (controller_u_in_fsm_int)
        STATE_STARTER_U_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            U_OUT_L_ENABLE <= 1'b1;
            U_OUT_P_ENABLE <= 1'b1;

            // Control Internal
            index_l_u_in_loop <= ZERO_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;

            data_u_in_enable_int <= 1'b0;

            // FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_L;
          end else begin
            // Control Outputs
            U_OUT_L_ENABLE <= 1'b0;
            U_OUT_P_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_U_IN_L: begin  // STEP 1

          if ((U_IN_L_ENABLE == 1'b1) && (U_IN_P_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_u_in_int[matrix_index(int'(index_l_u_in_loop), int'(index_p_u_in_loop))] <= U_IN;

            // FSM Control
            if (index_p_u_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_u_in_fsm_int <= STATE_CLEAN_U_IN_L;
            end else begin
              controller_u_in_fsm_int <= STATE_CLEAN_U_IN_P;
            end
          end

          // Control Outputs
          U_OUT_L_ENABLE <= 1'b0;
          U_OUT_P_ENABLE <= 1'b0;

        end
        STATE_INPUT_U_IN_P: begin  // STEP 2

          if (U_IN_P_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_u_in_int[matrix_index(int'(index_l_u_in_loop), int'(index_p_u_in_loop))] <= U_IN;

            // FSM Control
            if (index_p_u_in_loop == SIZE_L_IN - ONE_CONTROL) begin
              controller_u_in_fsm_int <= STATE_CLEAN_U_IN_L;
            end else begin
              controller_u_in_fsm_int <= STATE_CLEAN_U_IN_P;
            end
          end

          // Control Outputs
          U_OUT_P_ENABLE <= 1'b0;

        end
        STATE_CLEAN_U_IN_L: begin  // STEP 3

          if ((index_l_u_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_p_u_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            U_OUT_L_ENABLE <= 1'b1;
            U_OUT_P_ENABLE <= 1'b1;

            // Control Internal
            index_l_u_in_loop <= ZERO_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;

            data_u_in_enable_int <= 1'b1;

            // FSM Control
            controller_u_in_fsm_int <= STATE_STARTER_U_IN;
          end else
            if ((index_l_u_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_p_u_in_loop == SIZE_L_IN - ONE_CONTROL)) begin
            // Control Outputs
            U_OUT_L_ENABLE <= 1'b1;
            U_OUT_P_ENABLE <= 1'b1;

            // Control Internal
            index_l_u_in_loop <= index_l_u_in_loop + ONE_CONTROL;
            index_p_u_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_L;
          end

        end
        STATE_CLEAN_U_IN_P: begin  // STEP 4

          if (index_p_u_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            U_OUT_P_ENABLE <= 1'b1;

            // Control Internal
            index_p_u_in_loop <= index_p_u_in_loop + ONE_CONTROL;

            // FSM Control
            controller_u_in_fsm_int <= STATE_INPUT_U_IN_P;
          end

        end
        default: begin
          // FSM Control
          controller_u_in_fsm_int <= STATE_STARTER_U_IN;
        end
      endcase
    end
  end

  // Capture V samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_v_in_fsm
    if (RST == 1'b0) begin
      controller_v_in_fsm_int <= STATE_STARTER_V_IN;

      // Control Outputs
      V_OUT_L_ENABLE <= 1'b0;
      V_OUT_S_ENABLE <= 1'b0;

      // Control Internal
      index_l_v_in_loop <= ZERO_CONTROL;
      index_s_v_in_loop <= ZERO_CONTROL;

      data_v_in_enable_int <= 1'b0;

    end else begin

      case (controller_v_in_fsm_int)
        STATE_STARTER_V_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            V_OUT_L_ENABLE <= 1'b1;
            V_OUT_S_ENABLE <= 1'b1;

            // Control Internal
            index_l_v_in_loop <= ZERO_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;

            data_v_in_enable_int <= 1'b0;

            // FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_L;
          end else begin
            // Control Outputs
            V_OUT_L_ENABLE <= 1'b0;
            V_OUT_S_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_V_IN_L: begin  // STEP 1

          if ((V_IN_L_ENABLE == 1'b1) && (V_IN_S_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_v_in_int[matrix_index(int'(index_l_v_in_loop), int'(index_s_v_in_loop))] <= V_IN;

            // FSM Control
            if (index_s_v_in_loop == SIZE_S_IN - ONE_CONTROL) begin
              controller_v_in_fsm_int <= STATE_CLEAN_V_IN_L;
            end else begin
              controller_v_in_fsm_int <= STATE_CLEAN_V_IN_S;
            end
          end

          // Control Outputs
          V_OUT_L_ENABLE <= 1'b0;
          V_OUT_S_ENABLE <= 1'b0;

        end
        STATE_INPUT_V_IN_S: begin  // STEP 2

          if (V_IN_S_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_v_in_int[matrix_index(int'(index_l_v_in_loop), int'(index_s_v_in_loop))] <= V_IN;

            // FSM Control
            if (index_s_v_in_loop == SIZE_S_IN - ONE_CONTROL) begin
              controller_v_in_fsm_int <= STATE_CLEAN_V_IN_L;
            end else begin
              controller_v_in_fsm_int <= STATE_CLEAN_V_IN_S;
            end
          end

          // Control Outputs
          V_OUT_S_ENABLE <= 1'b0;

        end
        STATE_CLEAN_V_IN_L: begin  // STEP 3

          if ((index_l_v_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_s_v_in_loop == SIZE_S_IN - ONE_CONTROL)) begin
            // Control Outputs
            V_OUT_L_ENABLE <= 1'b1;
            V_OUT_S_ENABLE <= 1'b1;

            // Control Internal
            index_l_v_in_loop <= ZERO_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;

            data_v_in_enable_int <= 1'b1;

            // FSM Control
            controller_v_in_fsm_int <= STATE_STARTER_V_IN;
          end else
            if ((index_l_v_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_s_v_in_loop == SIZE_S_IN - ONE_CONTROL)) begin
            // Control Outputs
            V_OUT_L_ENABLE <= 1'b1;
            V_OUT_S_ENABLE <= 1'b1;

            // Control Internal
            index_l_v_in_loop <= index_l_v_in_loop + ONE_CONTROL;
            index_s_v_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_L;
          end

        end
        STATE_CLEAN_V_IN_S: begin  // STEP 4

          if (index_s_v_in_loop < SIZE_S_IN - ONE_CONTROL) begin
            // Control Outputs
            V_OUT_S_ENABLE <= 1'b1;

            // Control Internal
            index_s_v_in_loop <= index_s_v_in_loop + ONE_CONTROL;

            // FSM Control
            controller_v_in_fsm_int <= STATE_INPUT_V_IN_S;
          end

        end
        default: begin
          // FSM Control
          controller_v_in_fsm_int <= STATE_STARTER_V_IN;
        end
      endcase
    end
  end

  // Capture D samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_d_in_fsm
    if (RST == 1'b0) begin
      controller_d_in_fsm_int <= STATE_STARTER_D_IN;

      // Control Outputs
      D_OUT_I_ENABLE <= 1'b0;
      D_OUT_L_ENABLE <= 1'b0;
      D_OUT_M_ENABLE <= 1'b0;

      // Control Internal
      index_i_d_in_loop <= ZERO_CONTROL;
      index_l_d_in_loop <= ZERO_CONTROL;
      index_m_d_in_loop <= ZERO_CONTROL;

      data_d_in_enable_int <= 1'b0;

    end else begin

      case (controller_d_in_fsm_int)
        STATE_STARTER_D_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            D_OUT_I_ENABLE <= 1'b1;
            D_OUT_L_ENABLE <= 1'b1;
            D_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_i_d_in_loop <= ZERO_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            data_d_in_enable_int <= 1'b0;

            // FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_I;
          end else begin
            // Control Outputs
            D_OUT_I_ENABLE <= 1'b0;
            D_OUT_L_ENABLE <= 1'b0;
            D_OUT_M_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_D_IN_I: begin  // STEP 1

          if ((D_IN_I_ENABLE == 1'b1) && (D_IN_L_ENABLE == 1'b1) && (D_IN_M_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(
              int'(index_i_d_in_loop), int'(index_l_d_in_loop), int'(index_m_d_in_loop)
            )] <= D_IN;

            // FSM Control
            if ((index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            end else if (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
            end else begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
            end
          end

          // Control Outputs
          D_OUT_I_ENABLE <= 1'b0;
          D_OUT_L_ENABLE <= 1'b0;
          D_OUT_M_ENABLE <= 1'b0;

        end
        STATE_INPUT_D_IN_L: begin  // STEP 2

          if ((D_IN_L_ENABLE == 1'b1) && (D_IN_M_ENABLE == 1'b1)) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(
              int'(index_i_d_in_loop), int'(index_l_d_in_loop), int'(index_m_d_in_loop)
            )] <= D_IN;

            // FSM Control
            if ((index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            end else if (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
            end else begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
            end
          end

          // Control Outputs
          D_OUT_L_ENABLE <= 1'b0;
          D_OUT_M_ENABLE <= 1'b0;

        end
        STATE_INPUT_D_IN_M: begin  // STEP 3

          if (D_IN_M_ENABLE == 1'b1) begin
            // Data Inputs
            tensor_d_in_int[tensor_index(
              int'(index_i_d_in_loop), int'(index_l_d_in_loop), int'(index_m_d_in_loop)
            )] <= D_IN;

            // FSM Control
            if ((index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_I;
            end else if (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_L;
            end else begin
              controller_d_in_fsm_int <= STATE_CLEAN_D_IN_M;
            end
          end

          // Control Outputs
          D_OUT_M_ENABLE <= 1'b0;

        end
        STATE_CLEAN_D_IN_I: begin  // STEP 3

          if ((index_i_d_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL) &&
              (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            D_OUT_I_ENABLE <= 1'b1;
            D_OUT_L_ENABLE <= 1'b1;
            D_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_i_d_in_loop <= ZERO_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            data_d_in_enable_int <= 1'b1;

            // FSM Control
            controller_d_in_fsm_int <= STATE_STARTER_D_IN;
          end else if ((index_i_d_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_l_d_in_loop == SIZE_L_IN - ONE_CONTROL)
                       && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            D_OUT_I_ENABLE <= 1'b1;
            D_OUT_L_ENABLE <= 1'b1;
            D_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_i_d_in_loop <= index_i_d_in_loop + ONE_CONTROL;
            index_l_d_in_loop <= ZERO_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_I;
          end

        end
        STATE_CLEAN_D_IN_L: begin  // STEP 3

          if ((index_l_d_in_loop < SIZE_L_IN - ONE_CONTROL) && (index_m_d_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            D_OUT_L_ENABLE <= 1'b1;
            D_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_l_d_in_loop <= index_l_d_in_loop + ONE_CONTROL;
            index_m_d_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_L;
          end

        end
        STATE_CLEAN_D_IN_M: begin  // STEP 4

          if (index_m_d_in_loop < SIZE_M_IN - ONE_CONTROL) begin
            // Control Outputs
            D_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_m_d_in_loop <= index_m_d_in_loop + ONE_CONTROL;

            // FSM Control
            controller_d_in_fsm_int <= STATE_INPUT_D_IN_M;
          end

        end
        default: begin
          // FSM Control
          controller_d_in_fsm_int <= STATE_STARTER_D_IN;
        end
      endcase
    end
  end

  // Capture B samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_b_in_fsm
    if (RST == 1'b0) begin
      controller_b_in_fsm_int <= STATE_STARTER_B_IN;

      // Control Outputs
      B_OUT_ENABLE <= 1'b0;

      // Control Internal
      index_l_b_in_loop <= ZERO_CONTROL;

      data_b_in_enable_int <= 1'b0;

    end else begin

      case (controller_b_in_fsm_int)
        STATE_STARTER_B_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            B_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_l_b_in_loop <= ZERO_CONTROL;

            data_b_in_enable_int <= 1'b0;

            // FSM Control
            controller_b_in_fsm_int <= STATE_INPUT_B_IN_L;
          end else begin
            // Control Outputs
            B_OUT_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_B_IN_L: begin  // STEP 1

          if (B_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_b_in_int[index_l_b_in_loop] <= B_IN;

            // FSM Control
            controller_b_in_fsm_int <= STATE_CLEAN_B_IN_L;
          end

          // Control Outputs
          B_OUT_ENABLE <= 1'b0;

        end
        STATE_CLEAN_B_IN_L: begin  // STEP 2

          if (index_l_b_in_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            B_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_l_b_in_loop <= ZERO_CONTROL;

            data_b_in_enable_int <= 1'b1;

            // FSM Control
            controller_b_in_fsm_int <= STATE_STARTER_B_IN;
          end else if (index_l_b_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            B_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_l_b_in_loop <= index_l_b_in_loop + ONE_CONTROL;

            // FSM Control
            controller_b_in_fsm_int <= STATE_INPUT_B_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_b_in_fsm_int <= STATE_STARTER_B_IN;
        end
      endcase
    end
  end

  // Capture X samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_x_in_fsm
    if (RST == 1'b0) begin
      controller_x_in_fsm_int <= STATE_STARTER_X_IN;

      // Control Outputs
      X_OUT_ENABLE <= 1'b0;

      // Control Internal
      index_x_x_in_loop <= ZERO_CONTROL;

      data_x_in_enable_int <= 1'b0;

    end else begin

      case (controller_x_in_fsm_int)
        STATE_STARTER_X_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            X_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b0;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_X;
          end else begin
            // Control Outputs
            X_OUT_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_X_IN_X: begin  // STEP 1

          if (X_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_x_in_int[index_x_x_in_loop] <= X_IN;

            // FSM Control
            controller_x_in_fsm_int <= STATE_CLEAN_X_IN_X;
          end

          // Control Outputs
          X_OUT_ENABLE <= 1'b0;

        end
        STATE_CLEAN_X_IN_X: begin  // STEP 2

          if (index_x_x_in_loop == SIZE_X_IN - ONE_CONTROL) begin
            // Control Outputs
            X_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_x_x_in_loop <= ZERO_CONTROL;

            data_x_in_enable_int <= 1'b1;

            // FSM Control
            controller_x_in_fsm_int <= STATE_STARTER_X_IN;
          end else if (index_x_x_in_loop < SIZE_X_IN - ONE_CONTROL) begin
            // Control Outputs
            X_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_x_x_in_loop <= index_x_x_in_loop + ONE_CONTROL;

            // FSM Control
            controller_x_in_fsm_int <= STATE_INPUT_X_IN_X;
          end

        end
        default: begin
          // FSM Control
          controller_x_in_fsm_int <= STATE_STARTER_X_IN;
        end
      endcase
    end
  end

  // Capture R samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_r_in_fsm
    if (RST == 1'b0) begin
      controller_r_in_fsm_int <= STATE_STARTER_R_IN;

      // Control Outputs
      R_OUT_I_ENABLE <= 1'b0;
      R_OUT_K_ENABLE <= 1'b0;

      // Control Internal
      index_i_r_in_loop <= ZERO_CONTROL;
      index_k_r_in_loop <= ZERO_CONTROL;

      data_r_in_enable_int <= 1'b0;

    end else begin

      case (controller_r_in_fsm_int)
        STATE_STARTER_R_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            R_OUT_I_ENABLE <= 1'b1;
            R_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= 1'b0;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end else begin
            // Control Outputs
            R_OUT_I_ENABLE <= 1'b0;
            R_OUT_K_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_R_IN_I: begin  // STEP 1

          if ((R_IN_I_ENABLE == 1'b1) && (R_IN_K_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_r_in_int[matrix_index(int'(index_i_r_in_loop), int'(index_k_r_in_loop))] <= R_IN;

            // FSM Control
            if (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            end else begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
            end
          end

          // Control Outputs
          R_OUT_I_ENABLE <= 1'b0;
          R_OUT_K_ENABLE <= 1'b0;

        end
        STATE_INPUT_R_IN_K: begin  // STEP 2

          if (R_IN_K_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_r_in_int[matrix_index(int'(index_i_r_in_loop), int'(index_k_r_in_loop))] <= R_IN;

            // FSM Control
            if (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL) begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_I;
            end else begin
              controller_r_in_fsm_int <= STATE_CLEAN_R_IN_K;
            end
          end

          // Control Outputs
          R_OUT_K_ENABLE <= 1'b0;

        end
        STATE_CLEAN_R_IN_I: begin  // STEP 3

          if ((index_i_r_in_loop == SIZE_R_IN - ONE_CONTROL) && (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            R_OUT_I_ENABLE <= 1'b1;
            R_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= ZERO_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            data_r_in_enable_int <= 1'b1;

            // FSM Control
            controller_r_in_fsm_int <= STATE_STARTER_R_IN;
          end else
            if ((index_i_r_in_loop < SIZE_R_IN - ONE_CONTROL) && (index_k_r_in_loop == SIZE_W_IN - ONE_CONTROL)) begin
            // Control Outputs
            R_OUT_I_ENABLE <= 1'b1;
            R_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_i_r_in_loop <= index_i_r_in_loop + ONE_CONTROL;
            index_k_r_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_I;
          end

        end
        STATE_CLEAN_R_IN_K: begin  // STEP 4

          if (index_k_r_in_loop < SIZE_W_IN - ONE_CONTROL) begin
            // Control Outputs
            R_OUT_K_ENABLE <= 1'b1;

            // Control Internal
            index_k_r_in_loop <= index_k_r_in_loop + ONE_CONTROL;

            // FSM Control
            controller_r_in_fsm_int <= STATE_INPUT_R_IN_K;
          end

        end
        default: begin
          // FSM Control
          controller_r_in_fsm_int <= STATE_STARTER_R_IN;
        end
      endcase
    end
  end

  // Capture RHO samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_rho_in_fsm
    if (RST == 1'b0) begin
      controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;

      // Control Outputs
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;

      // Control Internal
      index_i_rho_in_loop <= ZERO_CONTROL;
      index_m_rho_in_loop <= ZERO_CONTROL;

      data_rho_in_enable_int <= 1'b0;

    end else begin

      case (controller_rho_in_fsm_int)
        STATE_STARTER_RHO_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            RHO_OUT_I_ENABLE <= 1'b1;
            RHO_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= 1'b0;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_I;
          end else begin
            // Control Outputs
            RHO_OUT_I_ENABLE <= 1'b0;
            RHO_OUT_M_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_RHO_IN_I: begin  // STEP 1

          if ((RHO_IN_I_ENABLE == 1'b1) && (RHO_IN_M_ENABLE == 1'b1)) begin
            // Data Inputs
            matrix_rho_in_int[matrix_index(int'(index_i_rho_in_loop), int'(index_m_rho_in_loop))] <= RHO_IN;

            // FSM Control
            if (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_I;
            end else begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_M;
            end
          end

          // Control Outputs
          RHO_OUT_I_ENABLE <= 1'b0;
          RHO_OUT_M_ENABLE <= 1'b0;

        end
        STATE_INPUT_RHO_IN_M: begin  // STEP 2

          if (RHO_IN_M_ENABLE == 1'b1) begin
            // Data Inputs
            matrix_rho_in_int[matrix_index(int'(index_i_rho_in_loop), int'(index_m_rho_in_loop))] <= RHO_IN;

            // FSM Control
            if (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL) begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_I;
            end else begin
              controller_rho_in_fsm_int <= STATE_CLEAN_RHO_IN_M;
            end
          end

          // Control Outputs
          RHO_OUT_M_ENABLE <= 1'b0;

        end
        STATE_CLEAN_RHO_IN_I: begin  // STEP 3

          if ((index_i_rho_in_loop == SIZE_R_IN - ONE_CONTROL) &&
              (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            RHO_OUT_I_ENABLE <= 1'b1;
            RHO_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_i_rho_in_loop <= ZERO_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            data_rho_in_enable_int <= 1'b1;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;
          end else if ((index_i_rho_in_loop < SIZE_R_IN - ONE_CONTROL) &&
                       (index_m_rho_in_loop == SIZE_M_IN - ONE_CONTROL)) begin
            // Control Outputs
            RHO_OUT_I_ENABLE <= 1'b1;
            RHO_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_i_rho_in_loop <= index_i_rho_in_loop + ONE_CONTROL;
            index_m_rho_in_loop <= ZERO_CONTROL;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_I;
          end

        end
        STATE_CLEAN_RHO_IN_M: begin  // STEP 4

          if (index_m_rho_in_loop < SIZE_M_IN - ONE_CONTROL) begin
            // Control Outputs
            RHO_OUT_M_ENABLE <= 1'b1;

            // Control Internal
            index_m_rho_in_loop <= index_m_rho_in_loop + ONE_CONTROL;

            // FSM Control
            controller_rho_in_fsm_int <= STATE_INPUT_RHO_IN_M;
          end

        end
        default: begin
          // FSM Control
          controller_rho_in_fsm_int <= STATE_STARTER_RHO_IN;
        end
      endcase
    end
  end

  // Capture XI samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_xi_in_fsm
    if (RST == 1'b0) begin
      controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;

      // Control Outputs
      XI_OUT_ENABLE <= 1'b0;

      // Control Internal
      index_s_xi_in_loop <= ZERO_CONTROL;

      data_xi_in_enable_int <= 1'b0;

    end else begin

      case (controller_xi_in_fsm_int)
        STATE_STARTER_XI_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            XI_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= 1'b0;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_S;
          end else begin
            // Control Outputs
            XI_OUT_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_XI_IN_S: begin  // STEP 1

          if (XI_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_xi_in_int[index_s_xi_in_loop] <= XI_IN;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_CLEAN_XI_IN_S;
          end

          // Control Outputs
          XI_OUT_ENABLE <= 1'b0;

        end
        STATE_CLEAN_XI_IN_S: begin  // STEP 2

          if (index_s_xi_in_loop == SIZE_S_IN - ONE_CONTROL) begin
            // Control Outputs
            XI_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_s_xi_in_loop <= ZERO_CONTROL;

            data_xi_in_enable_int <= 1'b1;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;
          end else if (index_s_xi_in_loop < SIZE_S_IN - ONE_CONTROL) begin
            // Control Outputs
            XI_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_s_xi_in_loop <= index_s_xi_in_loop + ONE_CONTROL;

            // FSM Control
            controller_xi_in_fsm_int <= STATE_INPUT_XI_IN_S;
          end

        end
        default: begin
          // FSM Control
          controller_xi_in_fsm_int <= STATE_STARTER_XI_IN;
        end
      endcase
    end
  end

  // Capture H samples and advance the corresponding input indices.
  always @(posedge CLK or negedge RST) begin : p_h_in_fsm
    if (RST == 1'b0) begin
      controller_h_in_fsm_int <= STATE_STARTER_H_IN;

      // Control Outputs
      H_OUT_ENABLE <= 1'b0;

      // Control Internal
      index_l_h_in_loop <= ZERO_CONTROL;

      data_h_in_enable_int <= 1'b0;

    end else begin

      case (controller_h_in_fsm_int)
        STATE_STARTER_H_IN: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Outputs
            H_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b0;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end else begin
            // Control Outputs
            H_OUT_ENABLE <= 1'b0;
          end

        end
        STATE_INPUT_H_IN_L: begin  // STEP 1

          if (H_IN_ENABLE == 1'b1) begin
            // Data Inputs
            vector_h_in_int[index_l_h_in_loop] <= H_IN;

            // FSM Control
            controller_h_in_fsm_int <= STATE_CLEAN_H_IN_L;
          end

          // Control Outputs
          H_OUT_ENABLE <= 1'b0;

        end
        STATE_CLEAN_H_IN_L: begin  // STEP 2

          if (index_l_h_in_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            H_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= ZERO_CONTROL;

            data_h_in_enable_int <= 1'b1;

            // FSM Control
            controller_h_in_fsm_int <= STATE_STARTER_H_IN;
          end else if (index_l_h_in_loop < SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            H_OUT_ENABLE <= 1'b1;

            // Control Internal
            index_l_h_in_loop <= index_l_h_in_loop + ONE_CONTROL;

            // FSM Control
            controller_h_in_fsm_int <= STATE_INPUT_H_IN_L;
          end

        end
        default: begin
          // FSM Control
          controller_h_in_fsm_int <= STATE_STARTER_H_IN;
        end
      endcase
    end
  end

  // Sequence H output samples and their transfer strobes.
  always @(posedge CLK or negedge RST) begin : p_h_out_fsm
    if (RST == 1'b0) begin
      controller_h_out_fsm_int <= STATE_STARTER_H_OUT;

      // Data Outputs
      H_OUT <= ZERO_DATA;

      // Control Outputs
      READY <= 1'b0;

      H_ENABLE <= 1'b0;

      // Control Internal
      index_l_h_out_loop <= ZERO_CONTROL;

    end else begin

      case (controller_h_out_fsm_int)
        STATE_STARTER_H_OUT: begin  // STEP 0
          if (START == 1'b1) begin
            // Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end

          // Control Outputs
          READY <= 1'b0;

          H_ENABLE <= 1'b0;

        end
        STATE_CLEAN_H_OUT_L: begin  // STEP 1

          if (index_l_h_out_loop == ZERO_CONTROL) begin
            if (data_w_in_enable_int == 1'b1 && data_k_in_enable_int == 1'b1 && data_u_in_enable_int == 1'b1 &&
                data_v_in_enable_int == 1'b1 && data_d_in_enable_int == 1'b1 && data_b_in_enable_int == 1'b1 &&
                data_x_in_enable_int == 1'b1 && data_r_in_enable_int == 1'b1 && data_xi_in_enable_int == 1'b1 &&
                data_rho_in_enable_int == 1'b1 && data_h_in_enable_int == 1'b1) begin
              // Data Internal
              vector_h_out_int <= function_model_fnn_convolutional_controller(
                SIZE_X_IN,
                SIZE_W_IN,
                SIZE_L_IN,
                SIZE_R_IN,
                SIZE_S_IN,
                SIZE_M_IN,
                matrix_w_in_int,
                tensor_k_in_int,
                matrix_u_in_int,
                matrix_v_in_int,
                tensor_d_in_int,
                vector_b_in_int,
                vector_x_in_int,
                matrix_r_in_int,
                vector_xi_in_int,
                matrix_rho_in_int,
                vector_h_in_int
              );

              // FSM Control
              controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;
            end
          end else begin
            // FSM Control
            controller_h_out_fsm_int <= STATE_OUTPUT_H_OUT_L;
          end

          // Control Outputs
          H_ENABLE <= 1'b0;

        end
        STATE_OUTPUT_H_OUT_L: begin  // STEP 2

          if (index_l_h_out_loop == SIZE_L_IN - ONE_CONTROL) begin
            // Control Outputs
            READY <= 1'b1;

            // Control Internal
            index_l_h_out_loop <= ZERO_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
          end else begin
            // Control Internal
            index_l_h_out_loop <= index_l_h_out_loop + ONE_CONTROL;

            // FSM Control
            controller_h_out_fsm_int <= STATE_CLEAN_H_OUT_L;
          end

          // Data Outputs
          H_OUT <= vector_h_out_int[index_l_h_out_loop];

          // Control Outputs
          H_ENABLE <= 1'b1;

        end
        default: begin
          // FSM Control
          controller_h_out_fsm_int <= STATE_STARTER_H_OUT;
        end
      endcase
    end
  end

endmodule : model_controller
