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

// Coordinate sample transfers for the attention network decoder.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module accelerator_decoder #(
  // Sample and dimension widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // Rising-edge clock and active-low reset.
  input wire CLK,
  input wire RST,

  // START and READY frame the operation. Enable signals coordinate individual transfers.
  input  wire  START,
  output logic READY,
  input  wire  W_IN_L_ENABLE,
  input  wire  W_IN_X_ENABLE,
  output logic W_OUT_L_ENABLE,
  output logic W_OUT_X_ENABLE,
  input  wire  K_IN_I_ENABLE,
  input  wire  K_IN_L_ENABLE,
  input  wire  K_IN_K_ENABLE,
  output logic K_OUT_I_ENABLE,
  output logic K_OUT_L_ENABLE,
  output logic K_OUT_K_ENABLE,
  input  wire  D_IN_I_ENABLE,
  input  wire  D_IN_L_ENABLE,
  input  wire  D_IN_M_ENABLE,
  output logic D_OUT_I_ENABLE,
  output logic D_OUT_L_ENABLE,
  output logic D_OUT_M_ENABLE,
  input  wire  U_IN_L_ENABLE,
  input  wire  U_IN_P_ENABLE,
  output logic U_OUT_L_ENABLE,
  output logic U_OUT_P_ENABLE,
  input  wire  V_IN_L_ENABLE,
  input  wire  V_IN_S_ENABLE,
  output logic V_OUT_L_ENABLE,
  output logic V_OUT_S_ENABLE,
  input  wire  B_IN_ENABLE,
  output logic B_OUT_ENABLE,
  input  wire  X_IN_ENABLE,
  output logic X_OUT_ENABLE,
  input  wire  R_IN_I_ENABLE,
  input  wire  R_IN_K_ENABLE,
  output logic R_OUT_I_ENABLE,
  output logic R_OUT_K_ENABLE,
  input  wire  RHO_IN_I_ENABLE,
  input  wire  RHO_IN_M_ENABLE,
  output logic RHO_OUT_I_ENABLE,
  output logic RHO_OUT_M_ENABLE,
  input  wire  XI_IN_ENABLE,
  output logic XI_OUT_ENABLE,
  input  wire  H_IN_ENABLE,
  output logic H_OUT_ENABLE,

  // Dimension limits and data words for the active streams.
  input  wire  [CONTROL_SIZE-1:0] SIZE_X_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_W_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_L_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_R_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_S_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_M_IN,
  input  wire  [   DATA_SIZE-1:0] W_IN,
  input  wire  [   DATA_SIZE-1:0] D_IN,
  input  wire  [   DATA_SIZE-1:0] K_IN,
  input  wire  [   DATA_SIZE-1:0] U_IN,
  input  wire  [   DATA_SIZE-1:0] V_IN,
  input  wire  [   DATA_SIZE-1:0] B_IN,
  input  wire  [   DATA_SIZE-1:0] X_IN,
  input  wire  [   DATA_SIZE-1:0] R_IN,
  input  wire  [   DATA_SIZE-1:0] RHO_IN,
  input  wire  [   DATA_SIZE-1:0] XI_IN,
  input  wire  [   DATA_SIZE-1:0] H_IN,
  output logic [   DATA_SIZE-1:0] W_OUT,
  output logic [   DATA_SIZE-1:0] D_OUT,
  output logic [   DATA_SIZE-1:0] K_OUT,
  output logic [   DATA_SIZE-1:0] U_OUT,
  output logic [   DATA_SIZE-1:0] V_OUT,
  output logic [   DATA_SIZE-1:0] B_OUT,
  output logic [   DATA_SIZE-1:0] H_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // K[R,L,W] holds keys and R[R,W] queries. Compute attention over L positions.
  // Each head gates D[i,l,:] * RHO[i,:] by its normalized score at l.
  // Add the input, recurrent and interface projections before activation.
  // B_IN is a binary mask. Zero excludes a position.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.
  // Stream L samples on H_IN after START. H_OUT_ENABLE only qualifies results.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Largest dimension representable by the control inputs.
  localparam integer MAX_DIM = 2 ** CONTROL_SIZE - 1;
  // State encoding for the operation sequence.
  typedef enum logic [4:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAR,
    STATE_WIDTH,
    STATE_SCALE,
    STATE_SCORE_START,
    STATE_SCORE_SUM,
    STATE_SCORE_STORE,
    STATE_SOFTMAX_INIT,
    STATE_SOFTMAX_MAX,
    STATE_SOFTMAX_EXP,
    STATE_SOFTMAX_SUM,
    STATE_SOFTMAX_NORMALIZE,
    STATE_SOFTMAX_NEXT,
    STATE_NEURON_BIAS,
    STATE_NEURON_INPUT,
    STATE_NEURON_HIDDEN,
    STATE_NEURON_INTERFACE,
    STATE_NEURON_CONTEXT,
    STATE_NEURON_OUTPUT
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                                         state;
  // Latched dimensions and counters for traversing the active samples.
  logic            [                $clog2(MAX_DIM+1)-1:0] len_x;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_w;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_l;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_r;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_s;
  logic            [                $clog2(MAX_DIM+1)-1:0] len_m;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_i;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_j;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_k;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_l;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_m;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_p;
  logic            [                $clog2(MAX_DIM+1)-1:0] idx_s;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_w;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_w_1;
  logic            [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_k;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_k_1;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_k_2;
  logic            [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_d;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_d_1;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_d_2;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_u;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_u_1;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_v;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_v_1;
  logic            [                $clog2(MAX_DIM+1)-1:0] count_b;
  logic            [                $clog2(MAX_DIM+1)-1:0] count_x;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_r;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_r_1;
  logic            [        $clog2(MAX_DIM*MAX_DIM+1)-1:0] count_rho;
  logic            [                $clog2(MAX_DIM+1)-1:0] pos_rho_1;
  logic            [                $clog2(MAX_DIM+1)-1:0] count_xi;
  logic            [                $clog2(MAX_DIM+1)-1:0] count_h;

  // Floating-point scaling and partial sums for attention scores.
  ann_word_t width_fp;
  ann_word_t scale_factor;
  ann_word_t max_score;
  ann_word_t normalizer;
  ann_word_t acc_score;
  ann_word_t activation;
  // Track whether an unmasked sample has initialized the running maximum.
  logic      seen;
  // Retain input streams for indexed access during computation.
  ann_word_t w_buf        [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t k_buf        [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word_t d_buf        [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word_t u_buf        [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t v_buf        [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t b_buf        [                0:MAX_DIM-1];
  ann_word_t x_buf        [                0:MAX_DIM-1];
  ann_word_t r_buf        [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t rho_buf      [        0:MAX_DIM*MAX_DIM-1];
  ann_word_t xi_buf       [                0:MAX_DIM-1];
  ann_word_t h_buf        [                0:MAX_DIM-1];
  ann_word_t scores_buf   [        0:MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Advance the operation state and coordinate data transfers on each clock edge.
  always @(posedge CLK or negedge RST) begin : p_control
    if (RST == 1'b0) begin
      state            <= STATE_STARTER;
      READY            <= 1'b0;
      W_OUT_L_ENABLE   <= 1'b0;
      W_OUT_X_ENABLE   <= 1'b0;
      K_OUT_I_ENABLE   <= 1'b0;
      K_OUT_L_ENABLE   <= 1'b0;
      K_OUT_K_ENABLE   <= 1'b0;
      D_OUT_I_ENABLE   <= 1'b0;
      D_OUT_L_ENABLE   <= 1'b0;
      D_OUT_M_ENABLE   <= 1'b0;
      U_OUT_L_ENABLE   <= 1'b0;
      U_OUT_P_ENABLE   <= 1'b0;
      V_OUT_L_ENABLE   <= 1'b0;
      V_OUT_S_ENABLE   <= 1'b0;
      B_OUT_ENABLE     <= 1'b0;
      X_OUT_ENABLE     <= 1'b0;
      R_OUT_I_ENABLE   <= 1'b0;
      R_OUT_K_ENABLE   <= 1'b0;
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;
      XI_OUT_ENABLE    <= 1'b0;
      H_OUT_ENABLE     <= 1'b0;
      W_OUT            <= ZERO_DATA;
      D_OUT            <= ZERO_DATA;
      K_OUT            <= ZERO_DATA;
      U_OUT            <= ZERO_DATA;
      V_OUT            <= ZERO_DATA;
      B_OUT            <= ZERO_DATA;
      H_OUT            <= ZERO_DATA;
      idx_i            <= 0;
      idx_j            <= 0;
      idx_k            <= 0;
      idx_l            <= 0;
      idx_m            <= 0;
      idx_p            <= 0;
      idx_s            <= 0;
      seen             <= 1'b0;
      len_x            <= 0;
      len_w            <= 0;
      len_l            <= 0;
      len_r            <= 0;
      len_s            <= 0;
      len_m            <= 0;
      count_w          <= 0;
      pos_w_1          <= 0;
      count_k          <= 0;
      pos_k_1          <= 0;
      pos_k_2          <= 0;
      count_d          <= 0;
      pos_d_1          <= 0;
      pos_d_2          <= 0;
      count_u          <= 0;
      pos_u_1          <= 0;
      count_v          <= 0;
      pos_v_1          <= 0;
      count_b          <= 0;
      count_x          <= 0;
      count_r          <= 0;
      pos_r_1          <= 0;
      count_rho        <= 0;
      pos_rho_1        <= 0;
      count_xi         <= 0;
      count_h          <= 0;
    end else begin
      READY            <= 1'b0;
      W_OUT_L_ENABLE   <= 1'b0;
      W_OUT_X_ENABLE   <= 1'b0;
      K_OUT_I_ENABLE   <= 1'b0;
      K_OUT_L_ENABLE   <= 1'b0;
      K_OUT_K_ENABLE   <= 1'b0;
      D_OUT_I_ENABLE   <= 1'b0;
      D_OUT_L_ENABLE   <= 1'b0;
      D_OUT_M_ENABLE   <= 1'b0;
      U_OUT_L_ENABLE   <= 1'b0;
      U_OUT_P_ENABLE   <= 1'b0;
      V_OUT_L_ENABLE   <= 1'b0;
      V_OUT_S_ENABLE   <= 1'b0;
      B_OUT_ENABLE     <= 1'b0;
      X_OUT_ENABLE     <= 1'b0;
      R_OUT_I_ENABLE   <= 1'b0;
      R_OUT_K_ENABLE   <= 1'b0;
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;
      XI_OUT_ENABLE    <= 1'b0;
      H_OUT_ENABLE     <= 1'b0;
      case (state)

        STATE_STARTER: begin
          if (START == 1'b1) begin
            len_x <= SIZE_X_IN;
            len_w <= SIZE_W_IN;
            len_l <= SIZE_L_IN;
            len_r <= SIZE_R_IN;
            len_s <= SIZE_S_IN;
            len_m <= SIZE_M_IN;
            idx_i <= 0;
            idx_j <= 0;
            idx_k <= 0;
            idx_l <= 0;
            idx_m <= 0;
            idx_p <= 0;
            idx_s <= 0;
            if (SIZE_X_IN == 0 || SIZE_W_IN == 0 || SIZE_L_IN == 0 || SIZE_R_IN == 0 || SIZE_S_IN == 0 ||
                SIZE_M_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_w          <= 0;
              pos_w_1          <= 0;
              W_OUT_L_ENABLE   <= 1'b1;
              W_OUT_X_ENABLE   <= 1'b1;
              count_k          <= 0;
              pos_k_1          <= 0;
              pos_k_2          <= 0;
              K_OUT_I_ENABLE   <= 1'b1;
              K_OUT_L_ENABLE   <= 1'b1;
              K_OUT_K_ENABLE   <= 1'b1;
              count_d          <= 0;
              pos_d_1          <= 0;
              pos_d_2          <= 0;
              D_OUT_I_ENABLE   <= 1'b1;
              D_OUT_L_ENABLE   <= 1'b1;
              D_OUT_M_ENABLE   <= 1'b1;
              count_u          <= 0;
              pos_u_1          <= 0;
              U_OUT_L_ENABLE   <= 1'b1;
              U_OUT_P_ENABLE   <= 1'b1;
              count_v          <= 0;
              pos_v_1          <= 0;
              V_OUT_L_ENABLE   <= 1'b1;
              V_OUT_S_ENABLE   <= 1'b1;
              count_b          <= 0;
              B_OUT_ENABLE     <= 1'b1;
              count_x          <= 0;
              X_OUT_ENABLE     <= 1'b1;
              count_r          <= 0;
              pos_r_1          <= 0;
              R_OUT_I_ENABLE   <= 1'b1;
              R_OUT_K_ENABLE   <= 1'b1;
              count_rho        <= 0;
              pos_rho_1        <= 0;
              RHO_OUT_I_ENABLE <= 1'b1;
              RHO_OUT_M_ENABLE <= 1'b1;
              count_xi         <= 0;
              XI_OUT_ENABLE    <= 1'b1;
              count_h          <= 0;
              state            <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (count_w < len_l * len_x && W_IN_X_ENABLE == 1'b1 && (W_IN_L_ENABLE == 1'b1 || pos_w_1 != 0)) begin
            w_buf[count_w] <= W_IN;
            count_w        <= count_w + 1;
            W_OUT          <= W_IN;
            if (count_w + 1 < len_l * len_x) begin
              if (pos_w_1 + 1 == len_x) begin
                W_OUT_L_ENABLE <= 1'b1;
              end
              W_OUT_X_ENABLE <= 1'b1;
            end
            if (pos_w_1 + 1 == len_x) begin
              pos_w_1 <= 0;
            end else begin
              pos_w_1 <= pos_w_1 + 1;
            end
          end
          if (count_k < len_r * len_l * len_w && K_IN_K_ENABLE == 1'b1 &&
              (K_IN_I_ENABLE == 1'b1 || pos_k_1 != 0 || pos_k_2 != 0) && (K_IN_L_ENABLE == 1'b1 || pos_k_2 != 0)) begin
            k_buf[count_k] <= K_IN;
            count_k        <= count_k + 1;
            K_OUT          <= K_IN;
            if (count_k + 1 < len_r * len_l * len_w) begin
              if (pos_k_1 + 1 == len_l && pos_k_2 + 1 == len_w) begin
                K_OUT_I_ENABLE <= 1'b1;
              end
              if (pos_k_2 + 1 == len_w) begin
                K_OUT_L_ENABLE <= 1'b1;
              end
              K_OUT_K_ENABLE <= 1'b1;
            end
            if (pos_k_2 + 1 == len_w) begin
              pos_k_2 <= 0;
              if (pos_k_1 + 1 == len_l) begin
                pos_k_1 <= 0;
              end else begin
                pos_k_1 <= pos_k_1 + 1;
              end
            end else begin
              pos_k_2 <= pos_k_2 + 1;
            end
          end
          if (count_d < len_r * len_l * len_m && D_IN_M_ENABLE == 1'b1 &&
              (D_IN_I_ENABLE == 1'b1 || pos_d_1 != 0 || pos_d_2 != 0) && (D_IN_L_ENABLE == 1'b1 || pos_d_2 != 0)) begin
            d_buf[count_d] <= D_IN;
            count_d        <= count_d + 1;
            D_OUT          <= D_IN;
            if (count_d + 1 < len_r * len_l * len_m) begin
              if (pos_d_1 + 1 == len_l && pos_d_2 + 1 == len_m) begin
                D_OUT_I_ENABLE <= 1'b1;
              end
              if (pos_d_2 + 1 == len_m) begin
                D_OUT_L_ENABLE <= 1'b1;
              end
              D_OUT_M_ENABLE <= 1'b1;
            end
            if (pos_d_2 + 1 == len_m) begin
              pos_d_2 <= 0;
              if (pos_d_1 + 1 == len_l) begin
                pos_d_1 <= 0;
              end else begin
                pos_d_1 <= pos_d_1 + 1;
              end
            end else begin
              pos_d_2 <= pos_d_2 + 1;
            end
          end
          if (count_u < len_l * len_l && U_IN_P_ENABLE == 1'b1 && (U_IN_L_ENABLE == 1'b1 || pos_u_1 != 0)) begin
            u_buf[count_u] <= U_IN;
            count_u        <= count_u + 1;
            U_OUT          <= U_IN;
            if (count_u + 1 < len_l * len_l) begin
              if (pos_u_1 + 1 == len_l) begin
                U_OUT_L_ENABLE <= 1'b1;
              end
              U_OUT_P_ENABLE <= 1'b1;
            end
            if (pos_u_1 + 1 == len_l) begin
              pos_u_1 <= 0;
            end else begin
              pos_u_1 <= pos_u_1 + 1;
            end
          end
          if (count_v < len_l * len_s && V_IN_S_ENABLE == 1'b1 && (V_IN_L_ENABLE == 1'b1 || pos_v_1 != 0)) begin
            v_buf[count_v] <= V_IN;
            count_v        <= count_v + 1;
            V_OUT          <= V_IN;
            if (count_v + 1 < len_l * len_s) begin
              if (pos_v_1 + 1 == len_s) begin
                V_OUT_L_ENABLE <= 1'b1;
              end
              V_OUT_S_ENABLE <= 1'b1;
            end
            if (pos_v_1 + 1 == len_s) begin
              pos_v_1 <= 0;
            end else begin
              pos_v_1 <= pos_v_1 + 1;
            end
          end
          if (count_b < len_l && B_IN_ENABLE == 1'b1) begin
            b_buf[count_b] <= B_IN;
            count_b        <= count_b + 1;
            B_OUT          <= B_IN;
            if (count_b + 1 < len_l) begin
              B_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_x < len_x && X_IN_ENABLE == 1'b1) begin
            x_buf[count_x] <= X_IN;
            count_x        <= count_x + 1;
            if (count_x + 1 < len_x) begin
              X_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_r < len_r * len_w && R_IN_K_ENABLE == 1'b1 && (R_IN_I_ENABLE == 1'b1 || pos_r_1 != 0)) begin
            r_buf[count_r] <= R_IN;
            count_r        <= count_r + 1;
            if (count_r + 1 < len_r * len_w) begin
              if (pos_r_1 + 1 == len_w) begin
                R_OUT_I_ENABLE <= 1'b1;
              end
              R_OUT_K_ENABLE <= 1'b1;
            end
            if (pos_r_1 + 1 == len_w) begin
              pos_r_1 <= 0;
            end else begin
              pos_r_1 <= pos_r_1 + 1;
            end
          end
          if (count_rho < len_r * len_m && RHO_IN_M_ENABLE == 1'b1 && (RHO_IN_I_ENABLE == 1'b1 || pos_rho_1 != 0)) begin
            rho_buf[count_rho] <= RHO_IN;
            count_rho          <= count_rho + 1;
            if (count_rho + 1 < len_r * len_m) begin
              if (pos_rho_1 + 1 == len_m) begin
                RHO_OUT_I_ENABLE <= 1'b1;
              end
              RHO_OUT_M_ENABLE <= 1'b1;
            end
            if (pos_rho_1 + 1 == len_m) begin
              pos_rho_1 <= 0;
            end else begin
              pos_rho_1 <= pos_rho_1 + 1;
            end
          end
          if (count_xi < len_s && XI_IN_ENABLE == 1'b1) begin
            xi_buf[count_xi] <= XI_IN;
            count_xi         <= count_xi + 1;
            if (count_xi + 1 < len_s) begin
              XI_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_h < len_l && H_IN_ENABLE == 1'b1) begin
            h_buf[count_h] <= H_IN;
            count_h        <= count_h + 1;
          end
          if (count_w == len_l * len_x && count_k == len_r * len_l * len_w && count_d == len_r * len_l * len_m &&
              count_u == len_l * len_l && count_v == len_l * len_s && count_b == len_l && count_x == len_x &&
              count_r == len_r * len_w && count_rho == len_r * len_m && count_xi == len_s && count_h == len_l) begin
            state <= STATE_CLEAR;
          end
        end

        STATE_CLEAR: begin
          width_fp <= ZERO_DATA;
          state    <= STATE_WIDTH;
        end

        STATE_WIDTH: begin
          width_fp <= fp_add(width_fp, ONE_DATA);
          if (idx_k + 1 == len_w) begin
            idx_k <= 0;
            state <= STATE_SCALE;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        STATE_SCALE: begin
          scale_factor <= fp_div(ONE_DATA, fp_sqrt(width_fp));
          state        <= STATE_SCORE_START;
        end

        STATE_SCORE_START: begin
          // Dot product of each key and the query of the same head, scaled by sqrt(W).
          acc_score <= ZERO_DATA;
          state     <= STATE_SCORE_SUM;
        end

        STATE_SCORE_SUM: begin
          acc_score <= fp_add(
            acc_score,
            fp_mul(
              k_buf[((int'(idx_i)*int'(len_l)+int'(idx_l))*int'(len_w)+int'(idx_k))],
              r_buf[(int'(idx_i)*int'(len_w)+int'(idx_k))])
          );
          if (idx_k + 1 == len_w) begin
            idx_k <= 0;
            state <= STATE_SCORE_STORE;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        STATE_SCORE_STORE: begin
          scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))] <= fp_mul(acc_score, scale_factor);
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              state <= STATE_SOFTMAX_INIT;
            end else begin
              idx_i <= idx_i + 1;
              state <= STATE_SCORE_START;
            end
          end else begin
            idx_l <= idx_l + 1;
            state <= STATE_SCORE_START;
          end
        end

        STATE_SOFTMAX_INIT: begin
          // Subtract the maximum before exponentiation. An empty mask yields zero weights.
          max_score  <= scores_buf[(int'(idx_i)*int'(len_l)+0)];
          normalizer <= ZERO_DATA;
          seen       <= 1'b0;
          state      <= STATE_SOFTMAX_MAX;
        end

        STATE_SOFTMAX_MAX: begin
          if (b_buf[idx_l] != ZERO_DATA && (seen == 1'b0 || fp_less(
              max_score, scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))]
            ))) begin
            seen      <= 1'b1;
            max_score <= scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))];
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_SOFTMAX_EXP;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        STATE_SOFTMAX_EXP: begin
          if (b_buf[idx_l] == ZERO_DATA) begin
            scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))] <= ZERO_DATA;
          end else begin
            scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))] <=
              exp_negative(fp_sub(max_score, scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))]));
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_SOFTMAX_SUM;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        STATE_SOFTMAX_SUM: begin
          normalizer <= fp_add(normalizer, scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))]);
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_SOFTMAX_NORMALIZE;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        STATE_SOFTMAX_NORMALIZE: begin
          scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))] <= fp_div(
            scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))], normalizer
          );
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_SOFTMAX_NEXT;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        STATE_SOFTMAX_NEXT: begin
          if (idx_i + 1 == len_r) begin
            idx_i <= 0;
            state <= STATE_NEURON_BIAS;
          end else begin
            idx_i <= idx_i + 1;
            state <= STATE_SOFTMAX_INIT;
          end
        end

        STATE_NEURON_BIAS: begin
          activation <= ZERO_DATA;
          state      <= STATE_NEURON_INPUT;
        end

        STATE_NEURON_INPUT: begin
          activation <= fp_add(activation, fp_mul(w_buf[(int'(idx_l)*int'(len_x)+int'(idx_j))], x_buf[idx_j]));
          if (idx_j + 1 == len_x) begin
            idx_j <= 0;
            state <= STATE_NEURON_HIDDEN;
          end else begin
            idx_j <= idx_j + 1;
          end
        end

        STATE_NEURON_HIDDEN: begin
          activation <= fp_add(activation, fp_mul(u_buf[(int'(idx_l)*int'(len_l)+int'(idx_p))], h_buf[idx_p]));
          if (idx_p + 1 == len_l) begin
            idx_p <= 0;
            state <= STATE_NEURON_INTERFACE;
          end else begin
            idx_p <= idx_p + 1;
          end
        end

        STATE_NEURON_INTERFACE: begin
          activation <= fp_add(activation, fp_mul(v_buf[(int'(idx_l)*int'(len_s)+int'(idx_s))], xi_buf[idx_s]));
          if (idx_s + 1 == len_s) begin
            idx_s <= 0;
            state <= STATE_NEURON_CONTEXT;
          end else begin
            idx_s <= idx_s + 1;
          end
        end

        STATE_NEURON_CONTEXT: begin
          activation <= fp_add(
            activation,
            fp_mul(
              scores_buf[(int'(idx_i)*int'(len_l)+int'(idx_l))],
              fp_mul(
                d_buf[((int'(idx_i)*int'(len_l)+int'(idx_l))*int'(len_m)+int'(idx_m))],
                rho_buf[(int'(idx_i)*int'(len_m)+int'(idx_m))]))
          );
          if (idx_m + 1 == len_m) begin
            idx_m <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              state <= STATE_NEURON_OUTPUT;
            end else begin
              idx_i <= idx_i + 1;
            end
          end else begin
            idx_m <= idx_m + 1;
          end
        end

        STATE_NEURON_OUTPUT: begin
          H_OUT        <= logistic(activation);
          H_OUT_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_STARTER;
            READY <= 1'b1;
          end else begin
            idx_l <= idx_l + 1;
            state <= STATE_NEURON_BIAS;
          end
        end

        default: state <= STATE_STARTER;
      endcase
    end
  end

endmodule : accelerator_decoder
