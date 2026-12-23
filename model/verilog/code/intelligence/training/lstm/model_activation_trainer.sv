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

// Accumulate LSTM parameter gradients for the activation gate across the input sequence.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module model_activation_trainer #(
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

  // Qualify incoming samples on the X path.
  input X_IN_T_ENABLE,
  input X_IN_X_ENABLE,

  // Coordinate sample transfers on the X path.
  output reg X_OUT_T_ENABLE,
  output reg X_OUT_X_ENABLE,

  // Qualify incoming samples on the R path.
  input R_IN_T_ENABLE,
  input R_IN_I_ENABLE,
  input R_IN_K_ENABLE,

  // Coordinate sample transfers on the R path.
  output reg R_OUT_T_ENABLE,
  output reg R_OUT_I_ENABLE,
  output reg R_OUT_K_ENABLE,

  // Qualify incoming samples on the RHO path.
  input RHO_IN_T_ENABLE,
  input RHO_IN_I_ENABLE,
  input RHO_IN_M_ENABLE,

  // Coordinate sample transfers on the RHO path.
  output reg RHO_OUT_T_ENABLE,
  output reg RHO_OUT_I_ENABLE,
  output reg RHO_OUT_M_ENABLE,

  // Qualify incoming samples on the XI path.
  input XI_IN_T_ENABLE,
  input XI_IN_S_ENABLE,

  // Coordinate sample transfers on the XI path.
  output reg XI_OUT_T_ENABLE,
  output reg XI_OUT_S_ENABLE,

  // Qualify incoming samples on the H path.
  input H_IN_T_ENABLE,
  input H_IN_L_ENABLE,

  // Coordinate sample transfers on the H path.
  output reg H_OUT_T_ENABLE,
  output reg H_OUT_L_ENABLE,

  // Qualify incoming samples on the A path.
  input A_IN_T_ENABLE,
  input A_IN_L_ENABLE,

  // Coordinate sample transfers on the A path.
  output reg A_OUT_T_ENABLE,
  output reg A_OUT_L_ENABLE,

  // Qualify incoming samples on the I path.
  input I_IN_T_ENABLE,
  input I_IN_L_ENABLE,

  // Coordinate sample transfers on the I path.
  output reg I_OUT_T_ENABLE,
  output reg I_OUT_L_ENABLE,

  // Qualify incoming samples on the S path.
  input S_IN_T_ENABLE,
  input S_IN_L_ENABLE,

  // Coordinate sample transfers on the S path.
  output reg S_OUT_T_ENABLE,
  output reg S_OUT_L_ENABLE,

  // Coordinate sample transfers on the W path.
  output reg W_OUT_L_ENABLE,
  output reg W_OUT_X_ENABLE,

  // Coordinate sample transfers on the K path.
  output reg K_OUT_L_ENABLE,
  output reg K_OUT_I_ENABLE,
  output reg K_OUT_K_ENABLE,

  // Coordinate sample transfers on the D path.
  output reg D_OUT_L_ENABLE,
  output reg D_OUT_I_ENABLE,
  output reg D_OUT_M_ENABLE,

  // Coordinate sample transfers on the U path.
  output reg U_OUT_L_ENABLE,
  output reg U_OUT_P_ENABLE,

  // Coordinate sample transfers on the V path.
  output reg V_OUT_L_ENABLE,
  output reg V_OUT_S_ENABLE,

  // Coordinate sample transfers on the B path.
  output reg B_OUT_L_ENABLE,

  // Extent of each active dimension.
  input [CONTROL_SIZE-1:0] SIZE_T_IN,
  input [CONTROL_SIZE-1:0] SIZE_X_IN,
  input [CONTROL_SIZE-1:0] SIZE_W_IN,
  input [CONTROL_SIZE-1:0] SIZE_L_IN,
  input [CONTROL_SIZE-1:0] SIZE_R_IN,
  input [CONTROL_SIZE-1:0] SIZE_S_IN,
  input [CONTROL_SIZE-1:0] SIZE_M_IN,

  // Input sample words for the X, R, RHO, XI, H streams.
  input [DATA_SIZE-1:0] X_IN,
  input [DATA_SIZE-1:0] R_IN,
  input [DATA_SIZE-1:0] RHO_IN,
  input [DATA_SIZE-1:0] XI_IN,
  input [DATA_SIZE-1:0] H_IN,

  // Input sample words for the A, I, S streams.
  input [DATA_SIZE-1:0] A_IN,
  input [DATA_SIZE-1:0] I_IN,
  input [DATA_SIZE-1:0] S_IN,

  // Output sample words for the W, D, K, U, V, B streams.
  output reg [DATA_SIZE-1:0] W_OUT,
  output reg [DATA_SIZE-1:0] D_OUT,
  output reg [DATA_SIZE-1:0] K_OUT,
  output reg [DATA_SIZE-1:0] U_OUT,
  output reg [DATA_SIZE-1:0] V_OUT,
  output reg [DATA_SIZE-1:0] B_OUT
);

  import model_arithmetic_verilog_pkg::*;
  import model_ann_controller_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Accumulate parameter gradients from the activation differences.
  // Use unit time steps, zero initial derivative and the previous hidden state for dU.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Largest dimension representable by the control inputs.
  localparam integer MAX_DIM = 2 ** CONTROL_SIZE - 1;
  // State encoding for the operation sequence.
  typedef enum logic [4:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_DERIVATIVE_DIFFERENCE,
    STATE_DERIVATIVE_GATE,
    STATE_WEIGHT_START,
    STATE_WEIGHT_SUM,
    STATE_WEIGHT_STORE,
    STATE_READ_START,
    STATE_READ_SUM,
    STATE_READ_STORE,
    STATE_INTERFACE_START,
    STATE_INTERFACE_SUM,
    STATE_INTERFACE_STORE,
    STATE_CONTEXT_START,
    STATE_CONTEXT_SUM,
    STATE_CONTEXT_STORE,
    STATE_BIAS_START,
    STATE_BIAS_SUM,
    STATE_BIAS_STORE,
    STATE_RECURRENT_START,
    STATE_RECURRENT_SUM,
    STATE_RECURRENT_STORE
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                                         state;
  // Latched dimensions and counters for traversing the active samples.
  logic            [                $clog2(MAX_DIM+1)-1:0] len_t;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_x;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_w;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_l;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_r;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_s;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_m;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_i;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_k;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_l;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_m;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_p;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_s;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_t;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_x;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_x;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_x_1;
  logic            [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_r;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_r_1;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_r_2;
  logic            [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_rho;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_rho_1;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_rho_2;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_xi;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_xi_1;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_h;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_h_1;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_a;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_a_1;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_i;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_i_1;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_s;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_s_1;

  // Gradient terms and cached samples for parameter updates.
  ann_word_t change;
  ann_word_t acc_weight;
  ann_word_t acc_read;
  ann_word_t acc_interface;
  ann_word_t acc_context;
  ann_word_t acc_bias;
  ann_word_t acc_recurrent;
  ann_word_t x_buf         [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t r_buf         [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word_t rho_buf       [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word_t xi_buf        [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t h_buf         [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t a_buf         [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t i_buf         [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t s_buf         [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t delta_buf     [        0:MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      state            <= STATE_STARTER;
      READY            <= 1'b0;
      X_OUT_T_ENABLE   <= 1'b0;
      X_OUT_X_ENABLE   <= 1'b0;
      R_OUT_T_ENABLE   <= 1'b0;
      R_OUT_I_ENABLE   <= 1'b0;
      R_OUT_K_ENABLE   <= 1'b0;
      RHO_OUT_T_ENABLE <= 1'b0;
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;
      XI_OUT_T_ENABLE  <= 1'b0;
      XI_OUT_S_ENABLE  <= 1'b0;
      H_OUT_T_ENABLE   <= 1'b0;
      H_OUT_L_ENABLE   <= 1'b0;
      A_OUT_T_ENABLE   <= 1'b0;
      A_OUT_L_ENABLE   <= 1'b0;
      I_OUT_T_ENABLE   <= 1'b0;
      I_OUT_L_ENABLE   <= 1'b0;
      S_OUT_T_ENABLE   <= 1'b0;
      S_OUT_L_ENABLE   <= 1'b0;
      W_OUT_L_ENABLE   <= 1'b0;
      W_OUT_X_ENABLE   <= 1'b0;
      K_OUT_L_ENABLE   <= 1'b0;
      K_OUT_I_ENABLE   <= 1'b0;
      K_OUT_K_ENABLE   <= 1'b0;
      D_OUT_L_ENABLE   <= 1'b0;
      D_OUT_I_ENABLE   <= 1'b0;
      D_OUT_M_ENABLE   <= 1'b0;
      U_OUT_L_ENABLE   <= 1'b0;
      U_OUT_P_ENABLE   <= 1'b0;
      V_OUT_L_ENABLE   <= 1'b0;
      V_OUT_S_ENABLE   <= 1'b0;
      B_OUT_L_ENABLE   <= 1'b0;
      W_OUT            <= ZERO_DATA;
      D_OUT            <= ZERO_DATA;
      K_OUT            <= ZERO_DATA;
      U_OUT            <= ZERO_DATA;
      V_OUT            <= ZERO_DATA;
      B_OUT            <= ZERO_DATA;
      idx_i            <= 0;
      idx_k            <= 0;
      idx_l            <= 0;
      idx_m            <= 0;
      idx_p            <= 0;
      idx_s            <= 0;
      idx_t            <= 0;
      idx_x            <= 0;
      len_t            <= 0;
      len_x            <= 0;
      len_w            <= 0;
      len_l            <= 0;
      len_r            <= 0;
      len_s            <= 0;
      len_m            <= 0;
      count_x          <= 0;
      pos_x_1          <= 0;
      count_r          <= 0;
      pos_r_1          <= 0;
      pos_r_2          <= 0;
      count_rho        <= 0;
      pos_rho_1        <= 0;
      pos_rho_2        <= 0;
      count_xi         <= 0;
      pos_xi_1         <= 0;
      count_h          <= 0;
      pos_h_1          <= 0;
      count_a          <= 0;
      pos_a_1          <= 0;
      count_i          <= 0;
      pos_i_1          <= 0;
      count_s          <= 0;
      pos_s_1          <= 0;
    end else begin
      READY            <= 1'b0;
      X_OUT_T_ENABLE   <= 1'b0;
      X_OUT_X_ENABLE   <= 1'b0;
      R_OUT_T_ENABLE   <= 1'b0;
      R_OUT_I_ENABLE   <= 1'b0;
      R_OUT_K_ENABLE   <= 1'b0;
      RHO_OUT_T_ENABLE <= 1'b0;
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;
      XI_OUT_T_ENABLE  <= 1'b0;
      XI_OUT_S_ENABLE  <= 1'b0;
      H_OUT_T_ENABLE   <= 1'b0;
      H_OUT_L_ENABLE   <= 1'b0;
      A_OUT_T_ENABLE   <= 1'b0;
      A_OUT_L_ENABLE   <= 1'b0;
      I_OUT_T_ENABLE   <= 1'b0;
      I_OUT_L_ENABLE   <= 1'b0;
      S_OUT_T_ENABLE   <= 1'b0;
      S_OUT_L_ENABLE   <= 1'b0;
      W_OUT_L_ENABLE   <= 1'b0;
      W_OUT_X_ENABLE   <= 1'b0;
      K_OUT_L_ENABLE   <= 1'b0;
      K_OUT_I_ENABLE   <= 1'b0;
      K_OUT_K_ENABLE   <= 1'b0;
      D_OUT_L_ENABLE   <= 1'b0;
      D_OUT_I_ENABLE   <= 1'b0;
      D_OUT_M_ENABLE   <= 1'b0;
      U_OUT_L_ENABLE   <= 1'b0;
      U_OUT_P_ENABLE   <= 1'b0;
      V_OUT_L_ENABLE   <= 1'b0;
      V_OUT_S_ENABLE   <= 1'b0;
      B_OUT_L_ENABLE   <= 1'b0;
      case (state)

        STATE_STARTER: begin
          if (START == 1'b1) begin
            len_t <= SIZE_T_IN;
            len_x <= SIZE_X_IN;
            len_w <= SIZE_W_IN;
            len_l <= SIZE_L_IN;
            len_r <= SIZE_R_IN;
            len_s <= SIZE_S_IN;
            len_m <= SIZE_M_IN;
            idx_i <= 0;
            idx_k <= 0;
            idx_l <= 0;
            idx_m <= 0;
            idx_p <= 0;
            idx_s <= 0;
            idx_t <= 0;
            idx_x <= 0;
            if (SIZE_T_IN == 0 || SIZE_X_IN == 0 || SIZE_W_IN == 0 || SIZE_L_IN == 0 || SIZE_R_IN == 0 ||
                SIZE_S_IN == 0 || SIZE_M_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_x          <= 0;
              pos_x_1          <= 0;
              X_OUT_T_ENABLE   <= 1'b1;
              X_OUT_X_ENABLE   <= 1'b1;
              count_r          <= 0;
              pos_r_1          <= 0;
              pos_r_2          <= 0;
              R_OUT_T_ENABLE   <= 1'b1;
              R_OUT_I_ENABLE   <= 1'b1;
              R_OUT_K_ENABLE   <= 1'b1;
              count_rho        <= 0;
              pos_rho_1        <= 0;
              pos_rho_2        <= 0;
              RHO_OUT_T_ENABLE <= 1'b1;
              RHO_OUT_I_ENABLE <= 1'b1;
              RHO_OUT_M_ENABLE <= 1'b1;
              count_xi         <= 0;
              pos_xi_1         <= 0;
              XI_OUT_T_ENABLE  <= 1'b1;
              XI_OUT_S_ENABLE  <= 1'b1;
              count_h          <= 0;
              pos_h_1          <= 0;
              H_OUT_T_ENABLE   <= 1'b1;
              H_OUT_L_ENABLE   <= 1'b1;
              count_a          <= 0;
              pos_a_1          <= 0;
              A_OUT_T_ENABLE   <= 1'b1;
              A_OUT_L_ENABLE   <= 1'b1;
              count_i          <= 0;
              pos_i_1          <= 0;
              I_OUT_T_ENABLE   <= 1'b1;
              I_OUT_L_ENABLE   <= 1'b1;
              count_s          <= 0;
              pos_s_1          <= 0;
              S_OUT_T_ENABLE   <= 1'b1;
              S_OUT_L_ENABLE   <= 1'b1;
              state            <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (count_x < len_t * len_x && X_IN_X_ENABLE == 1'b1 && (X_IN_T_ENABLE == 1'b1 || pos_x_1 != 0)) begin
            x_buf[count_x] <= X_IN;
            count_x        <= count_x + 1;
            if (count_x + 1 < len_t * len_x) begin
              if (pos_x_1 + 1 == len_x) begin
                X_OUT_T_ENABLE <= 1'b1;
              end
              X_OUT_X_ENABLE <= 1'b1;
            end
            if (pos_x_1 + 1 == len_x) begin
              pos_x_1 <= 0;
            end else begin
              pos_x_1 <= pos_x_1 + 1;
            end
          end
          if (count_r < len_t * len_r * len_w && R_IN_K_ENABLE == 1'b1 &&
              (R_IN_T_ENABLE == 1'b1 || pos_r_1 != 0 || pos_r_2 != 0) && (R_IN_I_ENABLE == 1'b1 || pos_r_2 != 0)) begin
            r_buf[count_r] <= R_IN;
            count_r        <= count_r + 1;
            if (count_r + 1 < len_t * len_r * len_w) begin
              if (pos_r_1 + 1 == len_r && pos_r_2 + 1 == len_w) begin
                R_OUT_T_ENABLE <= 1'b1;
              end
              if (pos_r_2 + 1 == len_w) begin
                R_OUT_I_ENABLE <= 1'b1;
              end
              R_OUT_K_ENABLE <= 1'b1;
            end
            if (pos_r_2 + 1 == len_w) begin
              pos_r_2 <= 0;
              if (pos_r_1 + 1 == len_r) begin
                pos_r_1 <= 0;
              end else begin
                pos_r_1 <= pos_r_1 + 1;
              end
            end else begin
              pos_r_2 <= pos_r_2 + 1;
            end
          end
          if (count_rho < len_t * len_r * len_m && RHO_IN_M_ENABLE == 1'b1 &&
              (RHO_IN_T_ENABLE == 1'b1 || pos_rho_1 != 0 || pos_rho_2 != 0) &&
              (RHO_IN_I_ENABLE == 1'b1 || pos_rho_2 != 0)) begin
            rho_buf[count_rho] <= RHO_IN;
            count_rho          <= count_rho + 1;
            if (count_rho + 1 < len_t * len_r * len_m) begin
              if (pos_rho_1 + 1 == len_r && pos_rho_2 + 1 == len_m) begin
                RHO_OUT_T_ENABLE <= 1'b1;
              end
              if (pos_rho_2 + 1 == len_m) begin
                RHO_OUT_I_ENABLE <= 1'b1;
              end
              RHO_OUT_M_ENABLE <= 1'b1;
            end
            if (pos_rho_2 + 1 == len_m) begin
              pos_rho_2 <= 0;
              if (pos_rho_1 + 1 == len_r) begin
                pos_rho_1 <= 0;
              end else begin
                pos_rho_1 <= pos_rho_1 + 1;
              end
            end else begin
              pos_rho_2 <= pos_rho_2 + 1;
            end
          end
          if (count_xi < len_t * len_s && XI_IN_S_ENABLE == 1'b1 && (XI_IN_T_ENABLE == 1'b1 || pos_xi_1 != 0)) begin
            xi_buf[count_xi] <= XI_IN;
            count_xi         <= count_xi + 1;
            if (count_xi + 1 < len_t * len_s) begin
              if (pos_xi_1 + 1 == len_s) begin
                XI_OUT_T_ENABLE <= 1'b1;
              end
              XI_OUT_S_ENABLE <= 1'b1;
            end
            if (pos_xi_1 + 1 == len_s) begin
              pos_xi_1 <= 0;
            end else begin
              pos_xi_1 <= pos_xi_1 + 1;
            end
          end
          if (count_h < len_t * len_l && H_IN_L_ENABLE == 1'b1 && (H_IN_T_ENABLE == 1'b1 || pos_h_1 != 0)) begin
            h_buf[count_h] <= H_IN;
            count_h        <= count_h + 1;
            if (count_h + 1 < len_t * len_l) begin
              if (pos_h_1 + 1 == len_l) begin
                H_OUT_T_ENABLE <= 1'b1;
              end
              H_OUT_L_ENABLE <= 1'b1;
            end
            if (pos_h_1 + 1 == len_l) begin
              pos_h_1 <= 0;
            end else begin
              pos_h_1 <= pos_h_1 + 1;
            end
          end
          if (count_a < len_t * len_l && A_IN_L_ENABLE == 1'b1 && (A_IN_T_ENABLE == 1'b1 || pos_a_1 != 0)) begin
            a_buf[count_a] <= A_IN;
            count_a        <= count_a + 1;
            if (count_a + 1 < len_t * len_l) begin
              if (pos_a_1 + 1 == len_l) begin
                A_OUT_T_ENABLE <= 1'b1;
              end
              A_OUT_L_ENABLE <= 1'b1;
            end
            if (pos_a_1 + 1 == len_l) begin
              pos_a_1 <= 0;
            end else begin
              pos_a_1 <= pos_a_1 + 1;
            end
          end
          if (count_i < len_t * len_l && I_IN_L_ENABLE == 1'b1 && (I_IN_T_ENABLE == 1'b1 || pos_i_1 != 0)) begin
            i_buf[count_i] <= I_IN;
            count_i        <= count_i + 1;
            if (count_i + 1 < len_t * len_l) begin
              if (pos_i_1 + 1 == len_l) begin
                I_OUT_T_ENABLE <= 1'b1;
              end
              I_OUT_L_ENABLE <= 1'b1;
            end
            if (pos_i_1 + 1 == len_l) begin
              pos_i_1 <= 0;
            end else begin
              pos_i_1 <= pos_i_1 + 1;
            end
          end
          if (count_s < len_t * len_l && S_IN_L_ENABLE == 1'b1 && (S_IN_T_ENABLE == 1'b1 || pos_s_1 != 0)) begin
            s_buf[count_s] <= S_IN;
            count_s        <= count_s + 1;
            if (count_s + 1 < len_t * len_l) begin
              if (pos_s_1 + 1 == len_l) begin
                S_OUT_T_ENABLE <= 1'b1;
              end
              S_OUT_L_ENABLE <= 1'b1;
            end
            if (pos_s_1 + 1 == len_l) begin
              pos_s_1 <= 0;
            end else begin
              pos_s_1 <= pos_s_1 + 1;
            end
          end
          if (count_x == len_t * len_x && count_r == len_t * len_r * len_w && count_rho == len_t * len_r * len_m &&
              count_xi == len_t * len_s && count_h == len_t * len_l && count_a == len_t * len_l &&
              count_i == len_t * len_l && count_s == len_t * len_l) begin
            state <= STATE_DERIVATIVE_DIFFERENCE;
          end
        end

        STATE_DERIVATIVE_DIFFERENCE: begin
          if (idx_t == 0) begin
            change <= ZERO_DATA;
          end else begin
            change <=
              fp_sub(s_buf[int'(idx_t)*int'(len_l)+int'(idx_l)], s_buf[(int'(idx_t)-1)*int'(len_l)+int'(idx_l)]);
          end
          state <= STATE_DERIVATIVE_GATE;
        end

        STATE_DERIVATIVE_GATE: begin
          if (idx_t == 0) begin
            delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)] <= ZERO_DATA;
          end else begin
            delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)] <= fp_mul(
              fp_mul(
                change, i_buf[int'(idx_t)*int'(len_l)+int'(idx_l)]
              ),
              fp_sub(
                ONE_DATA,
                fp_mul(
                  a_buf[int'(idx_t)*int'(len_l)+int'(idx_l)], a_buf[int'(idx_t)*int'(len_l)+int'(idx_l)]))
            );
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            if (idx_t + 1 == len_t) begin
              idx_t <= 0;
              state <= STATE_WEIGHT_START;
            end else begin
              idx_t <= idx_t + 1;
              state <= STATE_DERIVATIVE_DIFFERENCE;
            end
          end else begin
            idx_l <= idx_l + 1;
            state <= STATE_DERIVATIVE_DIFFERENCE;
          end
        end

        STATE_WEIGHT_START: begin
          acc_weight <= ZERO_DATA;
          state      <= STATE_WEIGHT_SUM;
        end

        STATE_WEIGHT_SUM: begin
          acc_weight <= fp_add(
            acc_weight,
            fp_mul(
              delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)], x_buf[int'(idx_t)*int'(len_x)+int'(idx_x)])
          );
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= STATE_WEIGHT_STORE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        STATE_WEIGHT_STORE: begin
          W_OUT <= acc_weight;
          if (idx_x == 0) begin
            W_OUT_L_ENABLE <= 1'b1;
          end
          W_OUT_X_ENABLE <= 1'b1;
          if (idx_x + 1 == len_x) begin
            idx_x <= 0;
            if (idx_l + 1 == len_l) begin
              idx_l <= 0;
              state <= STATE_READ_START;
            end else begin
              idx_l <= idx_l + 1;
              state <= STATE_WEIGHT_START;
            end
          end else begin
            idx_x <= idx_x + 1;
            state <= STATE_WEIGHT_START;
          end
        end

        STATE_READ_START: begin
          acc_read <= ZERO_DATA;
          state    <= STATE_READ_SUM;
        end

        STATE_READ_SUM: begin
          acc_read <= fp_add(
            acc_read,
            fp_mul(
              delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)],
              r_buf[(int'(idx_t)*int'(len_r)+int'(idx_i))*int'(len_w)+int'(idx_k)])
          );
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= STATE_READ_STORE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        STATE_READ_STORE: begin
          K_OUT <= acc_read;
          if (idx_i == 0 && idx_k == 0) begin
            K_OUT_L_ENABLE <= 1'b1;
          end
          if (idx_k == 0) begin
            K_OUT_I_ENABLE <= 1'b1;
          end
          K_OUT_K_ENABLE <= 1'b1;
          if (idx_k + 1 == len_w) begin
            idx_k <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              if (idx_l + 1 == len_l) begin
                idx_l <= 0;
                state <= STATE_INTERFACE_START;
              end else begin
                idx_l <= idx_l + 1;
                state <= STATE_READ_START;
              end
            end else begin
              idx_i <= idx_i + 1;
              state <= STATE_READ_START;
            end
          end else begin
            idx_k <= idx_k + 1;
            state <= STATE_READ_START;
          end
        end

        STATE_INTERFACE_START: begin
          acc_interface <= ZERO_DATA;
          state         <= STATE_INTERFACE_SUM;
        end

        STATE_INTERFACE_SUM: begin
          acc_interface <= fp_add(
            acc_interface,
            fp_mul(
              delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)],
              rho_buf[(int'(idx_t)*int'(len_r)+int'(idx_i))*int'(len_m)+int'(idx_m)])
          );
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= STATE_INTERFACE_STORE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        STATE_INTERFACE_STORE: begin
          D_OUT <= acc_interface;
          if (idx_i == 0 && idx_m == 0) begin
            D_OUT_L_ENABLE <= 1'b1;
          end
          if (idx_m == 0) begin
            D_OUT_I_ENABLE <= 1'b1;
          end
          D_OUT_M_ENABLE <= 1'b1;
          if (idx_m + 1 == len_m) begin
            idx_m <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              if (idx_l + 1 == len_l) begin
                idx_l <= 0;
                state <= STATE_CONTEXT_START;
              end else begin
                idx_l <= idx_l + 1;
                state <= STATE_INTERFACE_START;
              end
            end else begin
              idx_i <= idx_i + 1;
              state <= STATE_INTERFACE_START;
            end
          end else begin
            idx_m <= idx_m + 1;
            state <= STATE_INTERFACE_START;
          end
        end

        STATE_CONTEXT_START: begin
          acc_context <= ZERO_DATA;
          state       <= STATE_CONTEXT_SUM;
        end

        STATE_CONTEXT_SUM: begin
          acc_context <= fp_add(
            acc_context,
            fp_mul(
              delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)], xi_buf[int'(idx_t)*int'(len_s)+int'(idx_s)])
          );
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= STATE_CONTEXT_STORE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        STATE_CONTEXT_STORE: begin
          V_OUT <= acc_context;
          if (idx_s == 0) begin
            V_OUT_L_ENABLE <= 1'b1;
          end
          V_OUT_S_ENABLE <= 1'b1;
          if (idx_s + 1 == len_s) begin
            idx_s <= 0;
            if (idx_l + 1 == len_l) begin
              idx_l <= 0;
              state <= STATE_BIAS_START;
            end else begin
              idx_l <= idx_l + 1;
              state <= STATE_CONTEXT_START;
            end
          end else begin
            idx_s <= idx_s + 1;
            state <= STATE_CONTEXT_START;
          end
        end

        STATE_BIAS_START: begin
          acc_bias <= ZERO_DATA;
          state    <= STATE_BIAS_SUM;
        end

        STATE_BIAS_SUM: begin
          acc_bias <= fp_add(acc_bias, delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)]);
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= STATE_BIAS_STORE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        STATE_BIAS_STORE: begin
          B_OUT          <= acc_bias;
          B_OUT_L_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_RECURRENT_START;
          end else begin
            idx_l <= idx_l + 1;
            state <= STATE_BIAS_START;
          end
        end

        STATE_RECURRENT_START: begin
          acc_recurrent <= ZERO_DATA;
          state         <= STATE_RECURRENT_SUM;
        end

        STATE_RECURRENT_SUM: begin
          if (idx_t > 0) begin
            acc_recurrent <= fp_add(
              acc_recurrent,
              fp_mul(
                delta_buf[int'(idx_t)*int'(len_l)+int'(idx_l)], h_buf[(int'(idx_t)-1)*int'(len_l)+int'(idx_p)])
            );
          end
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= STATE_RECURRENT_STORE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        STATE_RECURRENT_STORE: begin
          U_OUT <= acc_recurrent;
          if (idx_p == 0) begin
            U_OUT_L_ENABLE <= 1'b1;
          end
          U_OUT_P_ENABLE <= 1'b1;
          if (idx_p + 1 == len_l) begin
            idx_p <= 0;
            if (idx_l + 1 == len_l) begin
              idx_l <= 0;
              state <= STATE_STARTER;
              READY <= 1'b1;
            end else begin
              idx_l <= idx_l + 1;
              state <= STATE_RECURRENT_START;
            end
          end else begin
            idx_p <= idx_p + 1;
            state <= STATE_RECURRENT_START;
          end
        end

        default: state <= STATE_STARTER;
      endcase
    end
  end

endmodule : model_activation_trainer
