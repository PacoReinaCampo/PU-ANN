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

module accelerator_activation_trainer #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input  wire  CLK,
  input  wire  RST,

  // CONTROL
  input  wire  START,
  output logic READY,
  input  wire  X_IN_T_ENABLE,
  input  wire  X_IN_X_ENABLE,
  output logic X_OUT_T_ENABLE,
  output logic X_OUT_X_ENABLE,
  input  wire  R_IN_T_ENABLE,
  input  wire  R_IN_I_ENABLE,
  input  wire  R_IN_K_ENABLE,
  output logic R_OUT_T_ENABLE,
  output logic R_OUT_I_ENABLE,
  output logic R_OUT_K_ENABLE,
  input  wire  RHO_IN_T_ENABLE,
  input  wire  RHO_IN_I_ENABLE,
  input  wire  RHO_IN_M_ENABLE,
  output logic RHO_OUT_T_ENABLE,
  output logic RHO_OUT_I_ENABLE,
  output logic RHO_OUT_M_ENABLE,
  input  wire  XI_IN_T_ENABLE,
  input  wire  XI_IN_S_ENABLE,
  output logic XI_OUT_T_ENABLE,
  output logic XI_OUT_S_ENABLE,
  input  wire  H_IN_T_ENABLE,
  input  wire  H_IN_L_ENABLE,
  output logic H_OUT_T_ENABLE,
  output logic H_OUT_L_ENABLE,
  input  wire  A_IN_T_ENABLE,
  input  wire  A_IN_L_ENABLE,
  output logic A_OUT_T_ENABLE,
  output logic A_OUT_L_ENABLE,
  input  wire  I_IN_T_ENABLE,
  input  wire  I_IN_L_ENABLE,
  output logic I_OUT_T_ENABLE,
  output logic I_OUT_L_ENABLE,
  input  wire  S_IN_T_ENABLE,
  input  wire  S_IN_L_ENABLE,
  output logic S_OUT_T_ENABLE,
  output logic S_OUT_L_ENABLE,
  output logic W_OUT_L_ENABLE,
  output logic W_OUT_X_ENABLE,
  output logic K_OUT_L_ENABLE,
  output logic K_OUT_I_ENABLE,
  output logic K_OUT_K_ENABLE,
  output logic D_OUT_L_ENABLE,
  output logic D_OUT_I_ENABLE,
  output logic D_OUT_M_ENABLE,
  output logic U_OUT_L_ENABLE,
  output logic U_OUT_P_ENABLE,
  output logic V_OUT_L_ENABLE,
  output logic V_OUT_S_ENABLE,
  output logic B_OUT_L_ENABLE,

  // DATA
  input  wire  [CONTROL_SIZE-1:0] SIZE_T_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_X_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_W_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_L_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_R_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_S_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_M_IN,
  input  wire  [DATA_SIZE-1:0] X_IN,
  input  wire  [DATA_SIZE-1:0] R_IN,
  input  wire  [DATA_SIZE-1:0] RHO_IN,
  input  wire  [DATA_SIZE-1:0] XI_IN,
  input  wire  [DATA_SIZE-1:0] H_IN,
  input  wire  [DATA_SIZE-1:0] A_IN,
  input  wire  [DATA_SIZE-1:0] I_IN,
  input  wire  [DATA_SIZE-1:0] S_IN,
  output logic [DATA_SIZE-1:0] W_OUT,
  output logic [DATA_SIZE-1:0] D_OUT,
  output logic [DATA_SIZE-1:0] K_OUT,
  output logic [DATA_SIZE-1:0] U_OUT,
  output logic [DATA_SIZE-1:0] V_OUT,
  output logic [DATA_SIZE-1:0] B_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // Accumulate parameter gradients from the activation differences.
  // Use unit time steps, zero initial derivative and the previous hidden state for dU.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  localparam integer MAX_DIM = 2**CONTROL_SIZE-1;
  typedef enum logic [4:0] {
    STARTER_STATE,
    INPUT_STATE,
    DERIVATIVE_DIFFERENCE_STATE,
    DERIVATIVE_GATE_STATE,
    WEIGHT_START_STATE,
    WEIGHT_SUM_STATE,
    WEIGHT_STORE_STATE,
    READ_START_STATE,
    READ_SUM_STATE,
    READ_STORE_STATE,
    INTERFACE_START_STATE,
    INTERFACE_SUM_STATE,
    INTERFACE_STORE_STATE,
    CONTEXT_START_STATE,
    CONTEXT_SUM_STATE,
    CONTEXT_STORE_STATE,
    BIAS_START_STATE,
    BIAS_SUM_STATE,
    BIAS_STORE_STATE,
    RECURRENT_START_STATE,
    RECURRENT_SUM_STATE,
    RECURRENT_STORE_STATE
  } controller_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  controller_fsm state;
  logic [$clog2(MAX_DIM+1)-1:0] len_t;
  logic [$clog2(MAX_DIM+1)-1:0] len_x;
  logic [$clog2(MAX_DIM+1)-1:0] len_w;
  logic [$clog2(MAX_DIM+1)-1:0] len_l;
  logic [$clog2(MAX_DIM+1)-1:0] len_r;
  logic [$clog2(MAX_DIM+1)-1:0] len_s;
  logic [$clog2(MAX_DIM+1)-1:0] len_m;
  logic [$clog2(MAX_DIM+1)-1:0] idx_i;
  logic [$clog2(MAX_DIM+1)-1:0] idx_k;
  logic [$clog2(MAX_DIM+1)-1:0] idx_l;
  logic [$clog2(MAX_DIM+1)-1:0] idx_m;
  logic [$clog2(MAX_DIM+1)-1:0] idx_p;
  logic [$clog2(MAX_DIM+1)-1:0] idx_s;
  logic [$clog2(MAX_DIM+1)-1:0] idx_t;
  logic [$clog2(MAX_DIM+1)-1:0] idx_x;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_x;
  logic [$clog2(MAX_DIM+1)-1:0] pos_x_1;
  logic [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_r;
  logic [$clog2(MAX_DIM+1)-1:0] pos_r_1;
  logic [$clog2(MAX_DIM+1)-1:0] pos_r_2;
  logic [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_rho;
  logic [$clog2(MAX_DIM+1)-1:0] pos_rho_1;
  logic [$clog2(MAX_DIM+1)-1:0] pos_rho_2;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_xi;
  logic [$clog2(MAX_DIM+1)-1:0] pos_xi_1;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_h;
  logic [$clog2(MAX_DIM+1)-1:0] pos_h_1;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_a;
  logic [$clog2(MAX_DIM+1)-1:0] pos_a_1;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_i;
  logic [$clog2(MAX_DIM+1)-1:0] pos_i_1;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_s;
  logic [$clog2(MAX_DIM+1)-1:0] pos_s_1;

  ann_word change;
  ann_word acc_weight;
  ann_word acc_read;
  ann_word acc_interface;
  ann_word acc_context;
  ann_word acc_bias;
  ann_word acc_recurrent;
  ann_word x_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word r_buf [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word rho_buf [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word xi_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word h_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word a_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word i_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word s_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word delta_buf [0:MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      state <= STARTER_STATE;
      READY <= 1'b0;
      X_OUT_T_ENABLE <= 1'b0;
      X_OUT_X_ENABLE <= 1'b0;
      R_OUT_T_ENABLE <= 1'b0;
      R_OUT_I_ENABLE <= 1'b0;
      R_OUT_K_ENABLE <= 1'b0;
      RHO_OUT_T_ENABLE <= 1'b0;
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;
      XI_OUT_T_ENABLE <= 1'b0;
      XI_OUT_S_ENABLE <= 1'b0;
      H_OUT_T_ENABLE <= 1'b0;
      H_OUT_L_ENABLE <= 1'b0;
      A_OUT_T_ENABLE <= 1'b0;
      A_OUT_L_ENABLE <= 1'b0;
      I_OUT_T_ENABLE <= 1'b0;
      I_OUT_L_ENABLE <= 1'b0;
      S_OUT_T_ENABLE <= 1'b0;
      S_OUT_L_ENABLE <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;
      K_OUT_L_ENABLE <= 1'b0;
      K_OUT_I_ENABLE <= 1'b0;
      K_OUT_K_ENABLE <= 1'b0;
      D_OUT_L_ENABLE <= 1'b0;
      D_OUT_I_ENABLE <= 1'b0;
      D_OUT_M_ENABLE <= 1'b0;
      U_OUT_L_ENABLE <= 1'b0;
      U_OUT_P_ENABLE <= 1'b0;
      V_OUT_L_ENABLE <= 1'b0;
      V_OUT_S_ENABLE <= 1'b0;
      B_OUT_L_ENABLE <= 1'b0;
      W_OUT <= ZERO_DATA;
      D_OUT <= ZERO_DATA;
      K_OUT <= ZERO_DATA;
      U_OUT <= ZERO_DATA;
      V_OUT <= ZERO_DATA;
      B_OUT <= ZERO_DATA;
      idx_i <= 0;
      idx_k <= 0;
      idx_l <= 0;
      idx_m <= 0;
      idx_p <= 0;
      idx_s <= 0;
      idx_t <= 0;
      idx_x <= 0;
      len_t <= 0;
      len_x <= 0;
      len_w <= 0;
      len_l <= 0;
      len_r <= 0;
      len_s <= 0;
      len_m <= 0;
      count_x <= 0;
      pos_x_1 <= 0;
      count_r <= 0;
      pos_r_1 <= 0;
      pos_r_2 <= 0;
      count_rho <= 0;
      pos_rho_1 <= 0;
      pos_rho_2 <= 0;
      count_xi <= 0;
      pos_xi_1 <= 0;
      count_h <= 0;
      pos_h_1 <= 0;
      count_a <= 0;
      pos_a_1 <= 0;
      count_i <= 0;
      pos_i_1 <= 0;
      count_s <= 0;
      pos_s_1 <= 0;
    end else begin
      READY <= 1'b0;
      X_OUT_T_ENABLE <= 1'b0;
      X_OUT_X_ENABLE <= 1'b0;
      R_OUT_T_ENABLE <= 1'b0;
      R_OUT_I_ENABLE <= 1'b0;
      R_OUT_K_ENABLE <= 1'b0;
      RHO_OUT_T_ENABLE <= 1'b0;
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;
      XI_OUT_T_ENABLE <= 1'b0;
      XI_OUT_S_ENABLE <= 1'b0;
      H_OUT_T_ENABLE <= 1'b0;
      H_OUT_L_ENABLE <= 1'b0;
      A_OUT_T_ENABLE <= 1'b0;
      A_OUT_L_ENABLE <= 1'b0;
      I_OUT_T_ENABLE <= 1'b0;
      I_OUT_L_ENABLE <= 1'b0;
      S_OUT_T_ENABLE <= 1'b0;
      S_OUT_L_ENABLE <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;
      K_OUT_L_ENABLE <= 1'b0;
      K_OUT_I_ENABLE <= 1'b0;
      K_OUT_K_ENABLE <= 1'b0;
      D_OUT_L_ENABLE <= 1'b0;
      D_OUT_I_ENABLE <= 1'b0;
      D_OUT_M_ENABLE <= 1'b0;
      U_OUT_L_ENABLE <= 1'b0;
      U_OUT_P_ENABLE <= 1'b0;
      V_OUT_L_ENABLE <= 1'b0;
      V_OUT_S_ENABLE <= 1'b0;
      B_OUT_L_ENABLE <= 1'b0;
      case (state)

        STARTER_STATE: begin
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
            if (SIZE_T_IN == 0 || SIZE_X_IN == 0 || SIZE_W_IN == 0 || SIZE_L_IN == 0 || SIZE_R_IN == 0 || SIZE_S_IN == 0 || SIZE_M_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_x <= 0;
              pos_x_1 <= 0;
              X_OUT_T_ENABLE <= 1'b1;
              X_OUT_X_ENABLE <= 1'b1;
              count_r <= 0;
              pos_r_1 <= 0;
              pos_r_2 <= 0;
              R_OUT_T_ENABLE <= 1'b1;
              R_OUT_I_ENABLE <= 1'b1;
              R_OUT_K_ENABLE <= 1'b1;
              count_rho <= 0;
              pos_rho_1 <= 0;
              pos_rho_2 <= 0;
              RHO_OUT_T_ENABLE <= 1'b1;
              RHO_OUT_I_ENABLE <= 1'b1;
              RHO_OUT_M_ENABLE <= 1'b1;
              count_xi <= 0;
              pos_xi_1 <= 0;
              XI_OUT_T_ENABLE <= 1'b1;
              XI_OUT_S_ENABLE <= 1'b1;
              count_h <= 0;
              pos_h_1 <= 0;
              H_OUT_T_ENABLE <= 1'b1;
              H_OUT_L_ENABLE <= 1'b1;
              count_a <= 0;
              pos_a_1 <= 0;
              A_OUT_T_ENABLE <= 1'b1;
              A_OUT_L_ENABLE <= 1'b1;
              count_i <= 0;
              pos_i_1 <= 0;
              I_OUT_T_ENABLE <= 1'b1;
              I_OUT_L_ENABLE <= 1'b1;
              count_s <= 0;
              pos_s_1 <= 0;
              S_OUT_T_ENABLE <= 1'b1;
              S_OUT_L_ENABLE <= 1'b1;
              state <= INPUT_STATE;
            end
          end
        end

        INPUT_STATE: begin
          if (count_x < len_t*len_x && X_IN_X_ENABLE == 1'b1 && (X_IN_T_ENABLE == 1'b1 || pos_x_1 != 0)) begin
            x_buf[count_x] <= X_IN;
            count_x <= count_x + 1;
            if (count_x + 1 < len_t*len_x) begin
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
          if (count_r < len_t*len_r*len_w && R_IN_K_ENABLE == 1'b1 && (R_IN_T_ENABLE == 1'b1 || pos_r_1 != 0 || pos_r_2 != 0) && (R_IN_I_ENABLE == 1'b1 || pos_r_2 != 0)) begin
            r_buf[count_r] <= R_IN;
            count_r <= count_r + 1;
            if (count_r + 1 < len_t*len_r*len_w) begin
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
          if (count_rho < len_t*len_r*len_m && RHO_IN_M_ENABLE == 1'b1 && (RHO_IN_T_ENABLE == 1'b1 || pos_rho_1 != 0 || pos_rho_2 != 0) && (RHO_IN_I_ENABLE == 1'b1 || pos_rho_2 != 0)) begin
            rho_buf[count_rho] <= RHO_IN;
            count_rho <= count_rho + 1;
            if (count_rho + 1 < len_t*len_r*len_m) begin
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
          if (count_xi < len_t*len_s && XI_IN_S_ENABLE == 1'b1 && (XI_IN_T_ENABLE == 1'b1 || pos_xi_1 != 0)) begin
            xi_buf[count_xi] <= XI_IN;
            count_xi <= count_xi + 1;
            if (count_xi + 1 < len_t*len_s) begin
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
          if (count_h < len_t*len_l && H_IN_L_ENABLE == 1'b1 && (H_IN_T_ENABLE == 1'b1 || pos_h_1 != 0)) begin
            h_buf[count_h] <= H_IN;
            count_h <= count_h + 1;
            if (count_h + 1 < len_t*len_l) begin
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
          if (count_a < len_t*len_l && A_IN_L_ENABLE == 1'b1 && (A_IN_T_ENABLE == 1'b1 || pos_a_1 != 0)) begin
            a_buf[count_a] <= A_IN;
            count_a <= count_a + 1;
            if (count_a + 1 < len_t*len_l) begin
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
          if (count_i < len_t*len_l && I_IN_L_ENABLE == 1'b1 && (I_IN_T_ENABLE == 1'b1 || pos_i_1 != 0)) begin
            i_buf[count_i] <= I_IN;
            count_i <= count_i + 1;
            if (count_i + 1 < len_t*len_l) begin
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
          if (count_s < len_t*len_l && S_IN_L_ENABLE == 1'b1 && (S_IN_T_ENABLE == 1'b1 || pos_s_1 != 0)) begin
            s_buf[count_s] <= S_IN;
            count_s <= count_s + 1;
            if (count_s + 1 < len_t*len_l) begin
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
          if (count_x == len_t*len_x && count_r == len_t*len_r*len_w && count_rho == len_t*len_r*len_m && count_xi == len_t*len_s && count_h == len_t*len_l && count_a == len_t*len_l && count_i == len_t*len_l && count_s == len_t*len_l) begin
            state <= DERIVATIVE_DIFFERENCE_STATE;
          end
        end

        DERIVATIVE_DIFFERENCE_STATE: begin
          if (idx_t == 0) begin
            change <= ZERO_DATA;
          end else begin
            change <= fp_sub(s_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], s_buf[(int'(idx_t) - 1)*int'(len_l) + int'(idx_l)]);
          end
          state <= DERIVATIVE_GATE_STATE;
        end

        DERIVATIVE_GATE_STATE: begin
          if (idx_t == 0) begin
            delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)] <= ZERO_DATA;
          end else begin
            delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)] <= fp_mul(fp_mul(change, i_buf[int'(idx_t)*int'(len_l) + int'(idx_l)]), fp_sub(ONE_DATA, fp_mul(a_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], a_buf[int'(idx_t)*int'(len_l) + int'(idx_l)])));
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            if (idx_t + 1 == len_t) begin
              idx_t <= 0;
              state <= WEIGHT_START_STATE;
            end else begin
              idx_t <= idx_t + 1;
              state <= DERIVATIVE_DIFFERENCE_STATE;
            end
          end else begin
            idx_l <= idx_l + 1;
            state <= DERIVATIVE_DIFFERENCE_STATE;
          end
        end

        WEIGHT_START_STATE: begin
          acc_weight <= ZERO_DATA;
          state <= WEIGHT_SUM_STATE;
        end

        WEIGHT_SUM_STATE: begin
          acc_weight <= fp_add(acc_weight, fp_mul(delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], x_buf[int'(idx_t)*int'(len_x) + int'(idx_x)]));
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= WEIGHT_STORE_STATE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        WEIGHT_STORE_STATE: begin
          W_OUT <= acc_weight;
          if (idx_x == 0) begin
            W_OUT_L_ENABLE <= 1'b1;
          end
          W_OUT_X_ENABLE <= 1'b1;
          if (idx_x + 1 == len_x) begin
            idx_x <= 0;
            if (idx_l + 1 == len_l) begin
              idx_l <= 0;
              state <= READ_START_STATE;
            end else begin
              idx_l <= idx_l + 1;
              state <= WEIGHT_START_STATE;
            end
          end else begin
            idx_x <= idx_x + 1;
            state <= WEIGHT_START_STATE;
          end
        end

        READ_START_STATE: begin
          acc_read <= ZERO_DATA;
          state <= READ_SUM_STATE;
        end

        READ_SUM_STATE: begin
          acc_read <= fp_add(acc_read, fp_mul(delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], r_buf[(int'(idx_t)*int'(len_r) + int'(idx_i))*int'(len_w) + int'(idx_k)]));
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= READ_STORE_STATE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        READ_STORE_STATE: begin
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
                state <= INTERFACE_START_STATE;
              end else begin
                idx_l <= idx_l + 1;
                state <= READ_START_STATE;
              end
            end else begin
              idx_i <= idx_i + 1;
              state <= READ_START_STATE;
            end
          end else begin
            idx_k <= idx_k + 1;
            state <= READ_START_STATE;
          end
        end

        INTERFACE_START_STATE: begin
          acc_interface <= ZERO_DATA;
          state <= INTERFACE_SUM_STATE;
        end

        INTERFACE_SUM_STATE: begin
          acc_interface <= fp_add(acc_interface, fp_mul(delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], rho_buf[(int'(idx_t)*int'(len_r) + int'(idx_i))*int'(len_m) + int'(idx_m)]));
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= INTERFACE_STORE_STATE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        INTERFACE_STORE_STATE: begin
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
                state <= CONTEXT_START_STATE;
              end else begin
                idx_l <= idx_l + 1;
                state <= INTERFACE_START_STATE;
              end
            end else begin
              idx_i <= idx_i + 1;
              state <= INTERFACE_START_STATE;
            end
          end else begin
            idx_m <= idx_m + 1;
            state <= INTERFACE_START_STATE;
          end
        end

        CONTEXT_START_STATE: begin
          acc_context <= ZERO_DATA;
          state <= CONTEXT_SUM_STATE;
        end

        CONTEXT_SUM_STATE: begin
          acc_context <= fp_add(acc_context, fp_mul(delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], xi_buf[int'(idx_t)*int'(len_s) + int'(idx_s)]));
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= CONTEXT_STORE_STATE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        CONTEXT_STORE_STATE: begin
          V_OUT <= acc_context;
          if (idx_s == 0) begin
            V_OUT_L_ENABLE <= 1'b1;
          end
          V_OUT_S_ENABLE <= 1'b1;
          if (idx_s + 1 == len_s) begin
            idx_s <= 0;
            if (idx_l + 1 == len_l) begin
              idx_l <= 0;
              state <= BIAS_START_STATE;
            end else begin
              idx_l <= idx_l + 1;
              state <= CONTEXT_START_STATE;
            end
          end else begin
            idx_s <= idx_s + 1;
            state <= CONTEXT_START_STATE;
          end
        end

        BIAS_START_STATE: begin
          acc_bias <= ZERO_DATA;
          state <= BIAS_SUM_STATE;
        end

        BIAS_SUM_STATE: begin
          acc_bias <= fp_add(acc_bias, delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)]);
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= BIAS_STORE_STATE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        BIAS_STORE_STATE: begin
          B_OUT <= acc_bias;
          B_OUT_L_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= RECURRENT_START_STATE;
          end else begin
            idx_l <= idx_l + 1;
            state <= BIAS_START_STATE;
          end
        end

        RECURRENT_START_STATE: begin
          acc_recurrent <= ZERO_DATA;
          state <= RECURRENT_SUM_STATE;
        end

        RECURRENT_SUM_STATE: begin
          if (idx_t > 0) begin
            acc_recurrent <= fp_add(acc_recurrent, fp_mul(delta_buf[int'(idx_t)*int'(len_l) + int'(idx_l)], h_buf[(int'(idx_t) - 1)*int'(len_l) + int'(idx_p)]));
          end
          if (idx_t + 1 == len_t) begin
            idx_t <= 0;
            state <= RECURRENT_STORE_STATE;
          end else begin
            idx_t <= idx_t + 1;
          end
        end

        RECURRENT_STORE_STATE: begin
          U_OUT <= acc_recurrent;
          if (idx_p == 0) begin
            U_OUT_L_ENABLE <= 1'b1;
          end
          U_OUT_P_ENABLE <= 1'b1;
          if (idx_p + 1 == len_l) begin
            idx_p <= 0;
            if (idx_l + 1 == len_l) begin
              idx_l <= 0;
              state <= STARTER_STATE;
              READY <= 1'b1;
            end else begin
              idx_l <= idx_l + 1;
              state <= RECURRENT_START_STATE;
            end
          end else begin
            idx_p <= idx_p + 1;
            state <= RECURRENT_START_STATE;
          end
        end

        default: state <= STARTER_STATE;
      endcase
    end
  end

endmodule
