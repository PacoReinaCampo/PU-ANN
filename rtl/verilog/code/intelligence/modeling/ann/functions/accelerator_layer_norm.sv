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

// Coordinate sample transfers for the attention network layer norm.
// Sample START on the rising clock edge. READY indicates completion and RST is active low.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module accelerator_layer_norm #(
  // Sample and dimension widths in bits.
  parameter DATA_SIZE    = 64,
  parameter CONTROL_SIZE = 4
) (
  // Rising-edge clock and active-low reset.
  input wire CLK,
  input wire RST,

  // START and READY frame the operation. Enable signals coordinate individual transfers.
  input  wire                     START,
  output logic                    READY,
  input  wire                     W_IN_L_ENABLE,
  input  wire                     W_IN_X_ENABLE,
  output logic                    W_OUT_L_ENABLE,
  output logic                    W_OUT_X_ENABLE,
  input  wire                     K_IN_I_ENABLE,
  input  wire                     K_IN_L_ENABLE,
  input  wire                     K_IN_K_ENABLE,
  output logic                    K_OUT_I_ENABLE,
  output logic                    K_OUT_L_ENABLE,
  output logic                    K_OUT_K_ENABLE,
  input  wire                     D_IN_I_ENABLE,
  input  wire                     D_IN_L_ENABLE,
  input  wire                     D_IN_M_ENABLE,
  output logic                    D_OUT_I_ENABLE,
  output logic                    D_OUT_L_ENABLE,
  output logic                    D_OUT_M_ENABLE,
  input  wire                     U_IN_L_ENABLE,
  input  wire                     U_IN_P_ENABLE,
  output logic                    U_OUT_L_ENABLE,
  output logic                    U_OUT_P_ENABLE,
  input  wire                     V_IN_L_ENABLE,
  input  wire                     V_IN_S_ENABLE,
  output logic                    V_OUT_L_ENABLE,
  output logic                    V_OUT_S_ENABLE,
  input  wire                     B_IN_ENABLE,
  output logic                    B_OUT_ENABLE,
  input  wire                     X_IN_ENABLE,
  output logic                    X_OUT_ENABLE,
  input  wire                     R_IN_I_ENABLE,
  input  wire                     R_IN_K_ENABLE,
  output logic                    R_OUT_I_ENABLE,
  output logic                    R_OUT_K_ENABLE,
  input  wire                     RHO_IN_I_ENABLE,
  input  wire                     RHO_IN_M_ENABLE,
  output logic                    RHO_OUT_I_ENABLE,
  output logic                    RHO_OUT_M_ENABLE,
  input  wire                     XI_IN_ENABLE,
  output logic                    XI_OUT_ENABLE,
  input  wire                     H_IN_ENABLE,
  output logic                    H_OUT_ENABLE,
  input  wire  [CONTROL_SIZE-1:0] SIZE_X_IN,
  input  wire  [CONTROL_SIZE-1:0] SIZE_W_IN,

  // Dimension limits and data words for the active streams.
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

  // Normalize H_IN over L features. XI_IN and B_IN carry L scale and offset samples.
  // Use population variance and epsilon = 1e-5.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.
  // Stream L samples on H_IN after START. H_OUT_ENABLE only qualifies results.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Add a small positive offset to the variance before taking the square root.
  localparam ann_word_t EPSILON = 64'h3ee4f8b588e368f1;
  localparam integer MAX_DIM = 2 ** CONTROL_SIZE - 1;
  // State encoding for the operation sequence.
  typedef enum logic [2:0] {
    STATE_STARTER,
    STATE_INPUT,
    STATE_CLEAR,
    STATE_SUM,
    STATE_MEAN,
    STATE_VARIANCE,
    STATE_SCALE,
    STATE_OUTPUT
  } controller_fsm_t;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Current phase of the operation.
  controller_fsm_t                         state;
  // Latched dimensions and counters for traversing the active samples.
  logic            [$clog2(MAX_DIM+1)-1:0] len_l;
  logic            [$clog2(MAX_DIM+1)-1:0] idx_l;
  logic            [$clog2(MAX_DIM+1)-1:0] count_h;
  logic            [$clog2(MAX_DIM+1)-1:0] count_b;
  logic            [$clog2(MAX_DIM+1)-1:0] count_xi;

  // Partial statistics and stored samples for normalization.
  ann_word_t total;
  ann_word_t length_fp;
  ann_word_t mean;
  ann_word_t square_sum;
  ann_word_t inverse_std;
  ann_word_t h_buf       [0:MAX_DIM-1];
  ann_word_t b_buf       [0:MAX_DIM-1];
  ann_word_t xi_buf      [0:MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // Unused projections on the common controller interface.
  assign W_OUT = '0;
  assign D_OUT = '0;
  assign K_OUT = '0;
  assign U_OUT = '0;
  assign V_OUT = '0;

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
      B_OUT            <= ZERO_DATA;
      H_OUT            <= ZERO_DATA;
      idx_l            <= 0;
      len_l            <= 0;
      count_h          <= 0;
      count_b          <= 0;
      count_xi         <= 0;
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
            len_l <= SIZE_L_IN;
            idx_l <= 0;
            if (SIZE_L_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_h       <= 0;
              count_b       <= 0;
              B_OUT_ENABLE  <= 1'b1;
              count_xi      <= 0;
              XI_OUT_ENABLE <= 1'b1;
              state         <= STATE_INPUT;
            end
          end
        end

        STATE_INPUT: begin
          if (count_h < len_l && H_IN_ENABLE == 1'b1) begin
            h_buf[count_h] <= H_IN;
            count_h        <= count_h + 1;
          end
          if (count_b < len_l && B_IN_ENABLE == 1'b1) begin
            b_buf[count_b] <= B_IN;
            count_b        <= count_b + 1;
            B_OUT          <= B_IN;
            if (count_b + 1 < len_l) begin
              B_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_xi < len_l && XI_IN_ENABLE == 1'b1) begin
            xi_buf[count_xi] <= XI_IN;
            count_xi         <= count_xi + 1;
            if (count_xi + 1 < len_l) begin
              XI_OUT_ENABLE <= 1'b1;
            end
          end
          if (count_h == len_l && count_b == len_l && count_xi == len_l) begin
            state <= STATE_CLEAR;
          end
        end

        STATE_CLEAR: begin
          total      <= ZERO_DATA;
          length_fp  <= ZERO_DATA;
          square_sum <= ZERO_DATA;
          state      <= STATE_SUM;
        end

        STATE_SUM: begin
          total     <= fp_add(total, h_buf[idx_l]);
          length_fp <= fp_add(length_fp, ONE_DATA);
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_MEAN;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        STATE_MEAN: begin
          mean  <= fp_div(total, length_fp);
          state <= STATE_VARIANCE;
        end

        STATE_VARIANCE: begin
          square_sum <= fp_add(square_sum, fp_mul(fp_sub(h_buf[idx_l], mean), fp_sub(h_buf[idx_l], mean)));
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_SCALE;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        STATE_SCALE: begin
          inverse_std <= fp_div(ONE_DATA, fp_sqrt(fp_add(fp_div(square_sum, length_fp), EPSILON)));
          state       <= STATE_OUTPUT;
        end

        STATE_OUTPUT: begin
          H_OUT        <= fp_add(fp_mul(fp_mul(fp_sub(h_buf[idx_l], mean), inverse_std), xi_buf[idx_l]), b_buf[idx_l]);
          H_OUT_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            state <= STATE_STARTER;
            READY <= 1'b1;
          end else begin
            idx_l <= idx_l + 1;
          end
        end

        default: state <= STATE_STARTER;
      endcase
    end
  end

endmodule : accelerator_layer_norm
