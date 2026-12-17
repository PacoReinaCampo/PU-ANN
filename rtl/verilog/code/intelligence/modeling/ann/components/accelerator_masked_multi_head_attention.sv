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

module accelerator_masked_multi_head_attention #(
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // GLOBAL
  input  wire  CLK,
  input  wire  RST,

  // CONTROL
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
  input  wire  [CONTROL_SIZE-1:0] SIZE_X_IN,

  // DATA
  input  wire  [CONTROL_SIZE-1:0] SIZE_W_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_L_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_R_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_S_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_M_IN,
  input  wire  [DATA_SIZE-1:0] W_IN,
  input  wire  [DATA_SIZE-1:0] D_IN,
  input  wire  [DATA_SIZE-1:0] K_IN,
  input  wire  [DATA_SIZE-1:0] U_IN,
  input  wire  [DATA_SIZE-1:0] V_IN,
  input  wire  [DATA_SIZE-1:0] B_IN,
  input  wire  [DATA_SIZE-1:0] X_IN,
  input  wire  [DATA_SIZE-1:0] R_IN,
  input  wire  [DATA_SIZE-1:0] RHO_IN,
  input  wire  [DATA_SIZE-1:0] XI_IN,
  input  wire  [DATA_SIZE-1:0] H_IN,
  output logic [DATA_SIZE-1:0] W_OUT,
  output logic [DATA_SIZE-1:0] D_OUT,
  output logic [DATA_SIZE-1:0] K_OUT,
  output logic [DATA_SIZE-1:0] U_OUT,
  output logic [DATA_SIZE-1:0] V_OUT,
  output logic [DATA_SIZE-1:0] B_OUT,
  output logic [DATA_SIZE-1:0] H_OUT
);

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  //////////////////////////////////////////////////////////////////////////////
  // Functionality
  //////////////////////////////////////////////////////////////////////////////

  // K[R,L,W] holds keys, R[R,W] queries and D[R,L,M] values.
  // W projects the concatenated heads. Supply L rows of R*M weights on W_IN.
  // A zero B_IN masks the corresponding token in every head.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  localparam integer MAX_DIM = 2**CONTROL_SIZE-1;
  typedef enum logic [4:0] {
    STARTER_STATE,
    INPUT_STATE,
    CLEAR_STATE,
    WIDTH_STATE,
    SCALE_STATE,
    SCORE_START_STATE,
    SCORE_SUM_STATE,
    SCORE_STORE_STATE,
    SOFTMAX_INIT_STATE,
    SOFTMAX_MAX_STATE,
    SOFTMAX_EXP_STATE,
    SOFTMAX_SUM_STATE,
    SOFTMAX_NORMALIZE_STATE,
    SOFTMAX_NEXT_STATE,
    WEIGHTED_START_STATE,
    WEIGHTED_SUM_STATE,
    WEIGHTED_STORE_STATE,
    PROJECT_START_STATE,
    PROJECT_SUM_STATE,
    PROJECT_STORE_STATE
  } controller_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  controller_fsm state;
  logic [$clog2(MAX_DIM+1)-1:0] len_w;
  logic [$clog2(MAX_DIM+1)-1:0] len_l;
  logic [$clog2(MAX_DIM+1)-1:0] len_r;
  logic [$clog2(MAX_DIM+1)-1:0] len_m;
  logic [$clog2(MAX_DIM+1)-1:0] idx_i;
  logic [$clog2(MAX_DIM+1)-1:0] idx_k;
  logic [$clog2(MAX_DIM+1)-1:0] idx_l;
  logic [$clog2(MAX_DIM+1)-1:0] idx_m;
  logic [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_k;
  logic [$clog2(MAX_DIM+1)-1:0] pos_k_1;
  logic [$clog2(MAX_DIM+1)-1:0] pos_k_2;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_r;
  logic [$clog2(MAX_DIM+1)-1:0] pos_r_1;
  logic [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_d;
  logic [$clog2(MAX_DIM+1)-1:0] pos_d_1;
  logic [$clog2(MAX_DIM+1)-1:0] pos_d_2;
  logic [$clog2(MAX_DIM+1)-1:0] count_b;
  logic [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_w;
  logic [$clog2(MAX_DIM+1)-1:0] pos_w_1;
  logic [$clog2(MAX_DIM+1)-1:0] pos_w_2;

  ann_word width_fp;
  ann_word scale_factor;
  ann_word max_score;
  ann_word normalizer;
  ann_word acc_score;
  ann_word acc_weighted;
  ann_word acc_project;
  logic seen;
  ann_word k_buf [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word r_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word d_buf [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word b_buf [0:MAX_DIM-1];
  ann_word w_buf [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word scores_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word context_buf [0:MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Unused projections on the common controller interface.
  assign U_OUT = '0;
  assign V_OUT = '0;

  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      state <= STARTER_STATE;
      READY <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;
      K_OUT_I_ENABLE <= 1'b0;
      K_OUT_L_ENABLE <= 1'b0;
      K_OUT_K_ENABLE <= 1'b0;
      D_OUT_I_ENABLE <= 1'b0;
      D_OUT_L_ENABLE <= 1'b0;
      D_OUT_M_ENABLE <= 1'b0;
      U_OUT_L_ENABLE <= 1'b0;
      U_OUT_P_ENABLE <= 1'b0;
      V_OUT_L_ENABLE <= 1'b0;
      V_OUT_S_ENABLE <= 1'b0;
      B_OUT_ENABLE <= 1'b0;
      X_OUT_ENABLE <= 1'b0;
      R_OUT_I_ENABLE <= 1'b0;
      R_OUT_K_ENABLE <= 1'b0;
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;
      XI_OUT_ENABLE <= 1'b0;
      H_OUT_ENABLE <= 1'b0;
      W_OUT <= ZERO_DATA;
      D_OUT <= ZERO_DATA;
      K_OUT <= ZERO_DATA;
      B_OUT <= ZERO_DATA;
      H_OUT <= ZERO_DATA;
      idx_i <= 0;
      idx_k <= 0;
      idx_l <= 0;
      idx_m <= 0;
      seen <= 1'b0;
      len_w <= 0;
      len_l <= 0;
      len_r <= 0;
      len_m <= 0;
      count_k <= 0;
      pos_k_1 <= 0;
      pos_k_2 <= 0;
      count_r <= 0;
      pos_r_1 <= 0;
      count_d <= 0;
      pos_d_1 <= 0;
      pos_d_2 <= 0;
      count_b <= 0;
      count_w <= 0;
      pos_w_1 <= 0;
      pos_w_2 <= 0;
    end else begin
      READY <= 1'b0;
      W_OUT_L_ENABLE <= 1'b0;
      W_OUT_X_ENABLE <= 1'b0;
      K_OUT_I_ENABLE <= 1'b0;
      K_OUT_L_ENABLE <= 1'b0;
      K_OUT_K_ENABLE <= 1'b0;
      D_OUT_I_ENABLE <= 1'b0;
      D_OUT_L_ENABLE <= 1'b0;
      D_OUT_M_ENABLE <= 1'b0;
      U_OUT_L_ENABLE <= 1'b0;
      U_OUT_P_ENABLE <= 1'b0;
      V_OUT_L_ENABLE <= 1'b0;
      V_OUT_S_ENABLE <= 1'b0;
      B_OUT_ENABLE <= 1'b0;
      X_OUT_ENABLE <= 1'b0;
      R_OUT_I_ENABLE <= 1'b0;
      R_OUT_K_ENABLE <= 1'b0;
      RHO_OUT_I_ENABLE <= 1'b0;
      RHO_OUT_M_ENABLE <= 1'b0;
      XI_OUT_ENABLE <= 1'b0;
      H_OUT_ENABLE <= 1'b0;
      case (state)

        STARTER_STATE: begin
          if (START == 1'b1) begin
            len_w <= SIZE_W_IN;
            len_l <= SIZE_L_IN;
            len_r <= SIZE_R_IN;
            len_m <= SIZE_M_IN;
            idx_i <= 0;
            idx_k <= 0;
            idx_l <= 0;
            idx_m <= 0;
            if (SIZE_W_IN == 0 || SIZE_L_IN == 0 || SIZE_R_IN == 0 || SIZE_M_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_k <= 0;
              pos_k_1 <= 0;
              pos_k_2 <= 0;
              K_OUT_I_ENABLE <= 1'b1;
              K_OUT_L_ENABLE <= 1'b1;
              K_OUT_K_ENABLE <= 1'b1;
              count_r <= 0;
              pos_r_1 <= 0;
              R_OUT_I_ENABLE <= 1'b1;
              R_OUT_K_ENABLE <= 1'b1;
              count_d <= 0;
              pos_d_1 <= 0;
              pos_d_2 <= 0;
              D_OUT_I_ENABLE <= 1'b1;
              D_OUT_L_ENABLE <= 1'b1;
              D_OUT_M_ENABLE <= 1'b1;
              count_b <= 0;
              B_OUT_ENABLE <= 1'b1;
              count_w <= 0;
              pos_w_1 <= 0;
              pos_w_2 <= 0;
              W_OUT_L_ENABLE <= 1'b1;
              W_OUT_X_ENABLE <= 1'b1;
              state <= INPUT_STATE;
            end
          end
        end

        INPUT_STATE: begin
          if (count_k < len_r*len_l*len_w && K_IN_K_ENABLE == 1'b1 && (K_IN_I_ENABLE == 1'b1 || pos_k_1 != 0 || pos_k_2 != 0) && (K_IN_L_ENABLE == 1'b1 || pos_k_2 != 0)) begin
            k_buf[count_k] <= K_IN;
            count_k <= count_k + 1;
            K_OUT <= K_IN;
            if (count_k + 1 < len_r*len_l*len_w) begin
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
          if (count_r < len_r*len_w && R_IN_K_ENABLE == 1'b1 && (R_IN_I_ENABLE == 1'b1 || pos_r_1 != 0)) begin
            r_buf[count_r] <= R_IN;
            count_r <= count_r + 1;
            if (count_r + 1 < len_r*len_w) begin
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
          if (count_d < len_r*len_l*len_m && D_IN_M_ENABLE == 1'b1 && (D_IN_I_ENABLE == 1'b1 || pos_d_1 != 0 || pos_d_2 != 0) && (D_IN_L_ENABLE == 1'b1 || pos_d_2 != 0)) begin
            d_buf[count_d] <= D_IN;
            count_d <= count_d + 1;
            D_OUT <= D_IN;
            if (count_d + 1 < len_r*len_l*len_m) begin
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
          if (count_b < len_l && B_IN_ENABLE == 1'b1) begin
            b_buf[count_b] <= B_IN;
            count_b <= count_b + 1;
            B_OUT <= B_IN;
            if (count_b + 1 < len_l) begin
              B_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_w < len_l*len_r*len_m && W_IN_X_ENABLE == 1'b1 && (W_IN_L_ENABLE == 1'b1 || pos_w_1 != 0 || pos_w_2 != 0)) begin
            w_buf[count_w] <= W_IN;
            count_w <= count_w + 1;
            W_OUT <= W_IN;
            if (count_w + 1 < len_l*len_r*len_m) begin
              if (pos_w_1 + 1 == len_r && pos_w_2 + 1 == len_m) begin
                W_OUT_L_ENABLE <= 1'b1;
              end
              W_OUT_X_ENABLE <= 1'b1;
            end
            if (pos_w_2 + 1 == len_m) begin
              pos_w_2 <= 0;
              if (pos_w_1 + 1 == len_r) begin
                pos_w_1 <= 0;
              end else begin
                pos_w_1 <= pos_w_1 + 1;
              end
            end else begin
              pos_w_2 <= pos_w_2 + 1;
            end
          end
          if (count_k == len_r*len_l*len_w && count_r == len_r*len_w && count_d == len_r*len_l*len_m && count_b == len_l && count_w == len_l*len_r*len_m) begin
            state <= CLEAR_STATE;
          end
        end

        CLEAR_STATE: begin
          width_fp <= ZERO_DATA;
          state <= WIDTH_STATE;
        end

        WIDTH_STATE: begin
          width_fp <= fp_add(width_fp, ONE_DATA);
          if (idx_k + 1 == len_w) begin
            idx_k <= 0;
            state <= SCALE_STATE;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        SCALE_STATE: begin
          scale_factor <= fp_div(ONE_DATA, fp_sqrt(width_fp));
          state <= SCORE_START_STATE;
        end

        SCORE_START_STATE: begin
          // Dot product of each key and the query of the same head, scaled by sqrt(W).
          acc_score <= ZERO_DATA;
          state <= SCORE_SUM_STATE;
        end

        SCORE_SUM_STATE: begin
          acc_score <= fp_add(acc_score, fp_mul(k_buf[((int'(idx_i)*int'(len_l) + int'(idx_l))*int'(len_w) + int'(idx_k))], r_buf[(int'(idx_i)*int'(len_w) + int'(idx_k))]));
          if (idx_k + 1 == len_w) begin
            idx_k <= 0;
            state <= SCORE_STORE_STATE;
          end else begin
            idx_k <= idx_k + 1;
          end
        end

        SCORE_STORE_STATE: begin
          scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))] <= fp_mul(acc_score, scale_factor);
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              state <= SOFTMAX_INIT_STATE;
            end else begin
              idx_i <= idx_i + 1;
              state <= SCORE_START_STATE;
            end
          end else begin
            idx_l <= idx_l + 1;
            state <= SCORE_START_STATE;
          end
        end

        SOFTMAX_INIT_STATE: begin
          // Subtract the maximum before exponentiation. An empty mask yields zero weights.
          max_score <= scores_buf[(int'(idx_i)*int'(len_l) + 0)];
          normalizer <= ZERO_DATA;
          seen <= 1'b0;
          state <= SOFTMAX_MAX_STATE;
        end

        SOFTMAX_MAX_STATE: begin
          if (b_buf[idx_l] != ZERO_DATA && (seen == 1'b0 || fp_less(max_score, scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))]))) begin
            seen <= 1'b1;
            max_score <= scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))];
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= SOFTMAX_EXP_STATE;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        SOFTMAX_EXP_STATE: begin
          if (b_buf[idx_l] == ZERO_DATA) begin
            scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))] <= ZERO_DATA;
          end else begin
            scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))] <= exp_negative(fp_sub(max_score, scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))]));
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= SOFTMAX_SUM_STATE;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        SOFTMAX_SUM_STATE: begin
          normalizer <= fp_add(normalizer, scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))]);
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= SOFTMAX_NORMALIZE_STATE;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        SOFTMAX_NORMALIZE_STATE: begin
          scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))] <= fp_div(scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))], normalizer);
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= SOFTMAX_NEXT_STATE;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        SOFTMAX_NEXT_STATE: begin
          if (idx_i + 1 == len_r) begin
            idx_i <= 0;
            state <= WEIGHTED_START_STATE;
          end else begin
            idx_i <= idx_i + 1;
            state <= SOFTMAX_INIT_STATE;
          end
        end

        WEIGHTED_START_STATE: begin
          acc_weighted <= ZERO_DATA;
          state <= WEIGHTED_SUM_STATE;
        end

        WEIGHTED_SUM_STATE: begin
          acc_weighted <= fp_add(acc_weighted, fp_mul(scores_buf[(int'(idx_i)*int'(len_l) + int'(idx_l))], d_buf[((int'(idx_i)*int'(len_l) + int'(idx_l))*int'(len_m) + int'(idx_m))]));
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= WEIGHTED_STORE_STATE;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        WEIGHTED_STORE_STATE: begin
          context_buf[(int'(idx_i)*int'(len_m) + int'(idx_m))] <= acc_weighted;
          if (idx_m + 1 == len_m) begin
            idx_m <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              state <= PROJECT_START_STATE;
            end else begin
              idx_i <= idx_i + 1;
              state <= WEIGHTED_START_STATE;
            end
          end else begin
            idx_m <= idx_m + 1;
            state <= WEIGHTED_START_STATE;
          end
        end

        PROJECT_START_STATE: begin
          acc_project <= ZERO_DATA;
          state <= PROJECT_SUM_STATE;
        end

        PROJECT_SUM_STATE: begin
          acc_project <= fp_add(acc_project, fp_mul(w_buf[((int'(idx_l)*int'(len_r) + int'(idx_i))*int'(len_m) + int'(idx_m))], context_buf[(int'(idx_i)*int'(len_m) + int'(idx_m))]));
          if (idx_m + 1 == len_m) begin
            idx_m <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              state <= PROJECT_STORE_STATE;
            end else begin
              idx_i <= idx_i + 1;
            end
          end else begin
            idx_m <= idx_m + 1;
          end
        end

        PROJECT_STORE_STATE: begin
          H_OUT <= acc_project;
          H_OUT_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STARTER_STATE;
            READY <= 1'b1;
          end else begin
            idx_l <= idx_l + 1;
            state <= PROJECT_START_STATE;
          end
        end

        default: state <= STARTER_STATE;
      endcase
    end
  end

endmodule
