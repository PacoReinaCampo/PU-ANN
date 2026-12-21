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

// Shared finite binary64 unit. The caller holds operands until READY.
// Normalize, divide and rotate one digit at a time instead of unrolling the loops.
module accelerator_ann_arithmetic (
  input wire CLK, RST, START,
  input wire [2:0] op,
  input wire [63:0] a, b,
  output reg [63:0] result,
  output reg READY
);
  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_core_verilog_pkg::*;

  typedef enum logic [4:0] {
    IDLE, ORDER_ADD, ALIGN_ADD, ADD_DIGITS, PRODUCT, PRODUCT_END,
    DIVIDE, DIVIDE_END, ROOT, ROOT_END, DECAY_SCALE, DECAY_SHIFT,
    DECAY_TEST, DECAY_ROTATE, DECAY_APPLY, NORMALIZE, ROUND_DIGITS, PACK
  } phase_t;
  phase_t phase;
  reg [63:0] hi, lo, mant, aligned, residual, divisor, digits, step_value, delta;
  // Radix 256. Seven bytes cover the zero-extended 53-bit significand.
  reg [108:0] product_q;
  reg [60:0] digit_product;
  reg [111:0] radicand;
  reg signed [13:0] power;
  reg sign_q, second;
  reg [5:0] count;
  wire [63:0] addend = {b[63] ^ (op == 1), b[62:0]};
  wire [7:0] digit = phase == IDLE ? b[7:0] : product_q[15:8];
  wire [60:0] partial = {8'b0, product_q[108:56]} + digit_product;
  wire [63:0] trial = (digits << 2) | 64'd1;
  wire [63:0] pair_in = {residual[61:0], radicand[111:110]};
  wire [63:0] shifted = aligned >> count;

  // Only the handshake needs reset. Each operation initializes its own scratch registers.
  always @(posedge CLK) begin
    // Compute the next byte product in parallel with the current accumulation.
    if ((phase == IDLE && START && op == 2) || phase == PRODUCT)
      digit_product <= fraction(a) * digit;
    READY <= 0;
    if (!RST) phase <= IDLE;
    else case (phase)
      IDLE: if (START) begin
        result <= 0;
        sign_q <= a[63] ^ b[63];
        count <= 55;
        residual <= 0;
        digits <= 0;
        case (op)
          0, 1: begin
            hi <= a[62:0] >= b[62:0] ? a : addend;
            lo <= a[62:0] >= b[62:0] ? addend : a;
            phase <= ORDER_ADD;
          end
          2: if (exponent(a) == 0 || exponent(b) == 0) READY <= 1;
             else begin
               power <= $signed({3'b0, a[62:52]}) + $signed({3'b0, b[62:52]}) - 14'sd1023;
               product_q <= {56'b0, fraction(b)};
               count <= 6;
               phase <= PRODUCT;
             end
          3: if (exponent(a) == 0 || exponent(b) == 0) READY <= 1;
             else begin
               power <= $signed({3'b0, a[62:52]}) - $signed({3'b0, b[62:52]}) + 14'sd1023;
               residual <= {11'b0, fraction(a)};
               divisor <= {11'b0, fraction(b)};
               phase <= DIVIDE;
             end
          4: if (exponent(a) == 0 || a[63]) READY <= 1;
             else begin
               sign_q <= 0;
               power <= ($signed({3'b0, a[62:52]}) + 14'sd1023) >>> 1;
               radicand <= a[52] ? {1'b0, fraction(a), 58'b0} : {fraction(a), 59'b0};
               phase <= ROOT;
             end
          default: if (exponent(a) >= 1033) READY <= 1;
                   else begin
                     sign_q <= 0;
                     power <= 1024;
                     residual <= {fraction(a), 11'b0} >> (1032 - exponent(a));
                     mant <= UNIT_Q;
                     count <= 10;
                     phase <= DECAY_SCALE;
                   end
        endcase
      end
      ORDER_ADD: begin
        if (exponent(hi) == 0) begin
          READY <= 1;
          phase <= IDLE;
        end else if (exponent(lo) == 0 || exponent(hi) - exponent(lo) > 55) begin
          result <= hi;
          READY <= 1;
          phase <= IDLE;
        end else begin
          count <= hi[57:52] - lo[57:52];
          power <= $signed({3'b0, hi[62:52]});
          sign_q <= hi[63];
          aligned <= {8'b0, fraction(lo), 3'b0};
          phase <= ALIGN_ADD;
        end
      end
      ALIGN_ADD: begin
        aligned <= shifted | {63'b0, ((shifted << count) != aligned)};
        mant <= {8'b0, fraction(hi), 3'b0};
        phase <= ADD_DIGITS;
      end
      ADD_DIGITS: begin
        mant <= hi[63] == lo[63] ? mant + aligned : mant - aligned;
        phase <= NORMALIZE;
      end
      PRODUCT: begin
        product_q <= {partial, product_q[55:8]};
        if (count == 0) phase <= PRODUCT_END;
        else count <= count - 1'b1;
      end
      PRODUCT_END: begin
        mant <= {7'b0, product_q[105:50], |product_q[49:0]};
        phase <= NORMALIZE;
      end
      DIVIDE: begin
        digits <= {digits[62:0], residual >= divisor};
        residual <= (residual >= divisor ? residual - divisor : residual) << 1;
        if (count == 0) phase <= DIVIDE_END;
        else count <= count - 1'b1;
      end
      DIVIDE_END: begin
        mant <= digits | {63'b0, |residual};
        phase <= NORMALIZE;
      end
      ROOT: begin
        radicand <= radicand << 2;
        residual <= pair_in >= trial ? pair_in - trial : pair_in;
        digits <= {digits[62:0], pair_in >= trial};
        if (count == 0) phase <= ROOT_END;
        else count <= count - 1'b1;
      end
      ROOT_END: begin
        mant <= digits | {63'b0, |residual};
        phase <= NORMALIZE;
      end
      // Keep the binary scale in the exponent so small sigmoid tails survive.
      // Only the reduced argument and significand use Q10.54.
      DECAY_SCALE: begin
        step_value <= step_q(1) << count;
        phase <= residual == 0 ? NORMALIZE : DECAY_SHIFT;
      end
      DECAY_SHIFT: begin
        if (residual >= step_value) begin
          residual <= residual - step_value;
          power <= power - (14'sd1 <<< count);
        end
        if (count != 0) begin
          count <= count - 1'b1;
          phase <= DECAY_SCALE;
        end else begin
          count <= 2;
          second <= 0;
          phase <= DECAY_TEST;
        end
      end
      DECAY_TEST: begin
        step_value <= step_q({26'b0, count});
        phase <= residual == 0 ? NORMALIZE : DECAY_ROTATE;
      end
      DECAY_ROTATE: begin
        delta <= mant >> count;
        phase <= DECAY_APPLY;
      end
      DECAY_APPLY: begin
        if (residual >= step_value) begin
          residual <= residual - step_value;
          mant <= mant - delta;
        end
        second <= !second;
        if (!second) phase <= DECAY_ROTATE;
        else if (count == 54) phase <= NORMALIZE;
        else begin
          count <= count + 1'b1;
          phase <= DECAY_TEST;
        end
      end
      NORMALIZE: begin
        if (mant == 0) begin
          READY <= 1;
          phase <= IDLE;
        end else if (mant[56]) begin
          mant <= {1'b0, mant[63:2], |mant[1:0]};
          power <= power + 1'b1;
        end else if (!mant[55]) begin
          mant <= mant << 1;
          power <= power - 1'b1;
        end else phase <= ROUND_DIGITS;
      end
      ROUND_DIGITS: begin
        if (mant[2] && (mant[3] || |mant[1:0])) mant <= mant + 8;
        phase <= PACK;
      end
      PACK: begin
        if (power + $signed({13'b0, mant[56]}) > 2046) result <= {sign_q, 63'h7fefffffffffffff};
        else if (power + $signed({13'b0, mant[56]}) >= 1)
          result <= {sign_q, power[10:0] + {10'b0, mant[56]}, mant[54:3]};
        READY <= 1;
        phase <= IDLE;
      end
      default: phase <= IDLE;
    endcase
  end
endmodule

module accelerator_controller #(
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

  // DATA
  input  wire  [CONTROL_SIZE-1:0] SIZE_X_IN,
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

  // K[R,L,W] holds keys and R[R,W] queries. Compute attention over L positions.
  // Each head gates D[i,l,:] * RHO[i,:] by its normalized score at l.
  // Add the input, recurrent and interface projections before activation.
  // B_IN supplies the output bias.
  // Dimensions and scalar inputs are latched on START. Each request accepts one sample.
  // Stream L samples on H_IN after START. H_OUT_ENABLE only qualifies results.

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  localparam integer MAX_DIM = 2**CONTROL_SIZE-1;
  typedef enum logic [5:0] {
    STARTER_STATE,
    INPUT_STATE,
    ADDRESS_STATE,
    READ_STATE,
    WAIT_MATH,
    CLEAR_STATE,
    WIDTH_STATE,
    WIDTH_NEXT,
    ROOT_STATE,
    RECIPROCAL,
    SCALE_STATE,
    SCORE_INIT,
    SCORE_TERM,
    SCORE_ADD,
    SCORE_NEXT,
    SCORE_SCALE,
    SCORE_STORE,
    SOFTMAX_INIT,
    SOFTMAX_MAX,
    SOFTMAX_DIFF,
    SOFTMAX_EXP,
    EXP_STORE,
    SOFTMAX_SUM,
    SOFTMAX_DIV,
    WEIGHT_STORE,
    NEURON_BIAS,
    INPUT_MUL,
    INPUT_ADD,
    INPUT_NEXT,
    HIDDEN_MUL,
    HIDDEN_ADD,
    HIDDEN_NEXT,
    INTERFACE_MUL,
    INTERFACE_ADD,
    INTERFACE_NEXT,
    CONTEXT_MUL,
    CONTEXT_WEIGHT,
    CONTEXT_ADD,
    CONTEXT_NEXT,
    ACTIVATE,
    SIGMOID_SUM,
    SIGMOID_DIV,
    OUTPUT_STATE
  } controller_fsm;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  controller_fsm state;
  logic [$clog2(MAX_DIM+1)-1:0] len_x;
  logic [$clog2(MAX_DIM+1)-1:0] len_w;
  logic [$clog2(MAX_DIM+1)-1:0] len_l;
  logic [$clog2(MAX_DIM+1)-1:0] len_r;
  logic [$clog2(MAX_DIM+1)-1:0] len_s;
  logic [$clog2(MAX_DIM+1)-1:0] len_m;
  logic [$clog2(MAX_DIM+1)-1:0] idx_i;
  logic [$clog2(MAX_DIM+1)-1:0] idx_j;
  logic [$clog2(MAX_DIM+1)-1:0] idx_k;
  logic [$clog2(MAX_DIM+1)-1:0] idx_l;
  logic [$clog2(MAX_DIM+1)-1:0] idx_m;
  logic [$clog2(MAX_DIM+1)-1:0] idx_p;
  logic [$clog2(MAX_DIM+1)-1:0] idx_s;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_w;
  logic [$clog2(MAX_DIM+1)-1:0] pos_w_1;
  logic [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_k;
  logic [$clog2(MAX_DIM+1)-1:0] pos_k_1;
  logic [$clog2(MAX_DIM+1)-1:0] pos_k_2;
  logic [$clog2(MAX_DIM*MAX_DIM*MAX_DIM+1)-1:0] count_d;
  logic [$clog2(MAX_DIM+1)-1:0] pos_d_1;
  logic [$clog2(MAX_DIM+1)-1:0] pos_d_2;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_u;
  logic [$clog2(MAX_DIM+1)-1:0] pos_u_1;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_v;
  logic [$clog2(MAX_DIM+1)-1:0] pos_v_1;
  logic [$clog2(MAX_DIM+1)-1:0] count_b;
  logic [$clog2(MAX_DIM+1)-1:0] count_x;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_r;
  logic [$clog2(MAX_DIM+1)-1:0] pos_r_1;
  logic [$clog2(MAX_DIM*MAX_DIM+1)-1:0] count_rho;
  logic [$clog2(MAX_DIM+1)-1:0] pos_rho_1;
  logic [$clog2(MAX_DIM+1)-1:0] count_xi;
  logic [$clog2(MAX_DIM+1)-1:0] count_h;

  ann_word numerator;
  ann_word scale_factor;
  ann_word max_score;
  ann_word normalizer;
  ann_word acc_score;
  ann_word activation;
  ann_word w_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word k_buf [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word d_buf [0:MAX_DIM*MAX_DIM*MAX_DIM-1];
  ann_word u_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word v_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word b_buf [0:MAX_DIM-1];
  ann_word x_buf [0:MAX_DIM-1];
  ann_word r_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word rho_buf [0:MAX_DIM*MAX_DIM-1];
  ann_word xi_buf [0:MAX_DIM-1];
  ann_word h_buf [0:MAX_DIM-1];
  ann_word scores_buf [0:MAX_DIM*MAX_DIM-1];

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  logic [3*CONTROL_SIZE-1:0] limit_k;
  logic [3*CONTROL_SIZE-1:0] limit_d;
  logic [2*CONTROL_SIZE-1:0] limit_w;
  logic [2*CONTROL_SIZE-1:0] limit_u;
  logic [2*CONTROL_SIZE-1:0] limit_v;
  logic [2*CONTROL_SIZE-1:0] limit_r;
  logic [2*CONTROL_SIZE-1:0] limit_rho;
  controller_fsm resume_state, read_state;
  ann_word operand_a, operand_b, math_result;
  logic [2:0] operation;
  logic math_start;
  wire math_ready;
  logic [2*CONTROL_SIZE-1:0] head_pos;
  ann_word w_q;
  wire load_w;
  ann_word k_q;
  wire load_k;
  ann_word d_q;
  wire load_d;
  ann_word u_q;
  wire load_u;
  ann_word v_q;
  wire load_v;
  ann_word b_q;
  wire load_b;
  ann_word x_q;
  wire load_x;
  ann_word r_q;
  wire load_r;
  ann_word rho_q;
  wire load_rho;
  ann_word xi_q;
  wire load_xi;
  ann_word h_q;
  wire load_h;
  ann_word scores_q;

  // Give each linear address the full product width before indexing a RAM.
  wire [2*CONTROL_SIZE-1:0] addr_w = idx_l*len_x + idx_j;
  wire [3*CONTROL_SIZE-1:0] addr_k = head_pos*len_w + idx_k;
  wire [3*CONTROL_SIZE-1:0] addr_d = head_pos*len_m + idx_m;
  wire [2*CONTROL_SIZE-1:0] addr_u = idx_l*len_l + idx_p;
  wire [2*CONTROL_SIZE-1:0] addr_v = idx_l*len_s + idx_s;
  wire [2*CONTROL_SIZE-1:0] addr_r = idx_i*len_w + idx_k;
  wire [2*CONTROL_SIZE-1:0] addr_rho = idx_i*len_m + idx_m;

  assign load_w = state == INPUT_STATE && count_w < limit_w && W_IN_X_ENABLE == 1'b1 && (W_IN_L_ENABLE == 1'b1 || pos_w_1 != 0);
  assign load_k = state == INPUT_STATE && count_k < limit_k && K_IN_K_ENABLE == 1'b1 && (K_IN_I_ENABLE == 1'b1 || pos_k_1 != 0 || pos_k_2 != 0) && (K_IN_L_ENABLE == 1'b1 || pos_k_2 != 0);
  assign load_d = state == INPUT_STATE && count_d < limit_d && D_IN_M_ENABLE == 1'b1 && (D_IN_I_ENABLE == 1'b1 || pos_d_1 != 0 || pos_d_2 != 0) && (D_IN_L_ENABLE == 1'b1 || pos_d_2 != 0);
  assign load_u = state == INPUT_STATE && count_u < limit_u && U_IN_P_ENABLE == 1'b1 && (U_IN_L_ENABLE == 1'b1 || pos_u_1 != 0);
  assign load_v = state == INPUT_STATE && count_v < limit_v && V_IN_S_ENABLE == 1'b1 && (V_IN_L_ENABLE == 1'b1 || pos_v_1 != 0);
  assign load_b = state == INPUT_STATE && count_b < len_l && B_IN_ENABLE == 1'b1;
  assign load_x = state == INPUT_STATE && count_x < len_x && X_IN_ENABLE == 1'b1;
  assign load_r = state == INPUT_STATE && count_r < limit_r && R_IN_K_ENABLE == 1'b1 && (R_IN_I_ENABLE == 1'b1 || pos_r_1 != 0);
  assign load_rho = state == INPUT_STATE && count_rho < limit_rho && RHO_IN_M_ENABLE == 1'b1 && (RHO_IN_I_ENABLE == 1'b1 || pos_rho_1 != 0);
  assign load_xi = state == INPUT_STATE && count_xi < len_s && XI_IN_ENABLE == 1'b1;
  assign load_h = state == INPUT_STATE && count_h < len_l && H_IN_ENABLE == 1'b1;

  accelerator_ann_arithmetic arithmetic (
    .CLK(CLK), .RST(RST), .START(math_start), .op(operation),
    .a(operand_a), .b(operand_b), .result(math_result), .READY(math_ready)
  );

  // Do not reset RAM contents. INPUT_STATE fills every addressed word before use.
  always @(posedge CLK) begin
    head_pos <= idx_i*len_l + idx_l;
    if (load_w) w_buf[count_w] <= W_IN;
    if (load_k) k_buf[count_k] <= K_IN;
    if (load_d) d_buf[count_d] <= D_IN;
    if (load_u) u_buf[count_u] <= U_IN;
    if (load_v) v_buf[count_v] <= V_IN;
    if (load_b) b_buf[count_b] <= B_IN;
    if (load_x) x_buf[count_x] <= X_IN;
    if (load_r) r_buf[count_r] <= R_IN;
    if (load_rho) rho_buf[count_rho] <= RHO_IN;
    if (load_xi) xi_buf[count_xi] <= XI_IN;
    if (load_h) h_buf[count_h] <= H_IN;
    if (state == SCORE_STORE || state == EXP_STORE || state == WEIGHT_STORE) scores_buf[head_pos] <= math_result;

    w_q <= w_buf[addr_w];
    k_q <= k_buf[addr_k];
    d_q <= d_buf[addr_d];
    u_q <= u_buf[addr_u];
    v_q <= v_buf[addr_v];
    b_q <= b_buf[idx_l];
    x_q <= x_buf[idx_j];
    r_q <= r_buf[addr_r];
    rho_q <= rho_buf[addr_rho];
    xi_q <= xi_buf[idx_s];
    h_q <= h_buf[idx_p];
    scores_q <= scores_buf[head_pos];
  end

  always @(posedge CLK or negedge RST) begin : ctrl_fsm
    if (RST == 1'b0) begin
      state <= STARTER_STATE;
      math_start <= 1'b0;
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
      U_OUT <= ZERO_DATA;
      V_OUT <= ZERO_DATA;
      B_OUT <= ZERO_DATA;
      H_OUT <= ZERO_DATA;
      idx_i <= 0;
      idx_j <= 0;
      idx_k <= 0;
      idx_l <= 0;
      idx_m <= 0;
      idx_p <= 0;
      idx_s <= 0;
      len_x <= 0;
      len_w <= 0;
      len_l <= 0;
      len_r <= 0;
      len_s <= 0;
      len_m <= 0;
      count_w <= 0;
      pos_w_1 <= 0;
      count_k <= 0;
      pos_k_1 <= 0;
      pos_k_2 <= 0;
      count_d <= 0;
      pos_d_1 <= 0;
      pos_d_2 <= 0;
      count_u <= 0;
      pos_u_1 <= 0;
      count_v <= 0;
      pos_v_1 <= 0;
      count_b <= 0;
      count_x <= 0;
      count_r <= 0;
      pos_r_1 <= 0;
      count_rho <= 0;
      pos_rho_1 <= 0;
      count_xi <= 0;
      count_h <= 0;
    end else begin
      math_start <= 1'b0;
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
            limit_k <= SIZE_R_IN*SIZE_L_IN*SIZE_W_IN;
            limit_d <= SIZE_R_IN*SIZE_L_IN*SIZE_M_IN;
            limit_w <= SIZE_L_IN*SIZE_X_IN;
            limit_u <= SIZE_L_IN*SIZE_L_IN;
            limit_v <= SIZE_L_IN*SIZE_S_IN;
            limit_r <= SIZE_R_IN*SIZE_W_IN;
            limit_rho <= SIZE_R_IN*SIZE_M_IN;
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
            if (SIZE_X_IN == 0 || SIZE_W_IN == 0 || SIZE_L_IN == 0 || SIZE_R_IN == 0 || SIZE_S_IN == 0 || SIZE_M_IN == 0) begin
              READY <= 1'b1;
            end else begin
              count_w <= 0;
              pos_w_1 <= 0;
              W_OUT_L_ENABLE <= 1'b1;
              W_OUT_X_ENABLE <= 1'b1;
              count_k <= 0;
              pos_k_1 <= 0;
              pos_k_2 <= 0;
              K_OUT_I_ENABLE <= 1'b1;
              K_OUT_L_ENABLE <= 1'b1;
              K_OUT_K_ENABLE <= 1'b1;
              count_d <= 0;
              pos_d_1 <= 0;
              pos_d_2 <= 0;
              D_OUT_I_ENABLE <= 1'b1;
              D_OUT_L_ENABLE <= 1'b1;
              D_OUT_M_ENABLE <= 1'b1;
              count_u <= 0;
              pos_u_1 <= 0;
              U_OUT_L_ENABLE <= 1'b1;
              U_OUT_P_ENABLE <= 1'b1;
              count_v <= 0;
              pos_v_1 <= 0;
              V_OUT_L_ENABLE <= 1'b1;
              V_OUT_S_ENABLE <= 1'b1;
              count_b <= 0;
              B_OUT_ENABLE <= 1'b1;
              count_x <= 0;
              X_OUT_ENABLE <= 1'b1;
              count_r <= 0;
              pos_r_1 <= 0;
              R_OUT_I_ENABLE <= 1'b1;
              R_OUT_K_ENABLE <= 1'b1;
              count_rho <= 0;
              pos_rho_1 <= 0;
              RHO_OUT_I_ENABLE <= 1'b1;
              RHO_OUT_M_ENABLE <= 1'b1;
              count_xi <= 0;
              XI_OUT_ENABLE <= 1'b1;
              count_h <= 0;
              state <= INPUT_STATE;
            end
          end
        end

        INPUT_STATE: begin
          if (load_w) begin
            count_w <= count_w + 1;
            W_OUT <= W_IN;
            if (count_w + 1 < limit_w) begin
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
          if (load_k) begin
            count_k <= count_k + 1;
            K_OUT <= K_IN;
            if (count_k + 1 < limit_k) begin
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
          if (load_d) begin
            count_d <= count_d + 1;
            D_OUT <= D_IN;
            if (count_d + 1 < limit_d) begin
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
          if (load_u) begin
            count_u <= count_u + 1;
            U_OUT <= U_IN;
            if (count_u + 1 < limit_u) begin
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
          if (load_v) begin
            count_v <= count_v + 1;
            V_OUT <= V_IN;
            if (count_v + 1 < limit_v) begin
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
          if (load_b) begin
            count_b <= count_b + 1;
            B_OUT <= B_IN;
            if (count_b + 1 < len_l) begin
              B_OUT_ENABLE <= 1'b1;
            end
          end
          if (load_x) begin
            count_x <= count_x + 1;
            if (count_x + 1 < len_x) begin
              X_OUT_ENABLE <= 1'b1;
            end
          end
          if (load_r) begin
            count_r <= count_r + 1;
            if (count_r + 1 < limit_r) begin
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
          if (load_rho) begin
            count_rho <= count_rho + 1;
            if (count_rho + 1 < limit_rho) begin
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
          if (load_xi) begin
            count_xi <= count_xi + 1;
            if (count_xi + 1 < len_s) begin
              XI_OUT_ENABLE <= 1'b1;
            end
          end
          if (load_h) begin
            count_h <= count_h + 1;
          end
          if (count_w == limit_w && count_k == limit_k && count_d == limit_d && count_u == limit_u && count_v == limit_v && count_b == len_l && count_x == len_x && count_r == limit_r && count_rho == limit_rho && count_xi == len_s && count_h == len_l) begin
            state <= CLEAR_STATE;
          end
        end


        // Register the head offset, then read all operand RAMs synchronously.
        ADDRESS_STATE: begin
          state <= READ_STATE;
        end

        READ_STATE: begin
          state <= read_state;
        end

        // The arithmetic unit holds the result until the next request.
        WAIT_MATH: begin
          if (math_ready == 1'b1) begin
            state <= resume_state;
          end
        end

        // Build 1 / sqrt(W) once per frame.
        CLEAR_STATE: begin
          acc_score <= 64'b0;
          state <= WIDTH_STATE;
        end

        WIDTH_STATE: begin
          operand_a <= acc_score;
          operand_b <= 64'h3ff0000000000000;
          operation <= 3'd0;
          math_start <= 1'b1;
          resume_state <= WIDTH_NEXT;
          state <= WAIT_MATH;
        end

        WIDTH_NEXT: begin
          acc_score <= math_result;
          if (idx_k + 1 == len_w) begin
            idx_k <= 0;
            state <= ROOT_STATE;
          end else begin
            idx_k <= idx_k + 1;
            state <= WIDTH_STATE;
          end
        end

        ROOT_STATE: begin
          operand_a <= math_result;
          operand_b <= 64'b0;
          operation <= 3'd4;
          math_start <= 1'b1;
          resume_state <= RECIPROCAL;
          state <= WAIT_MATH;
        end

        RECIPROCAL: begin
          operand_a <= 64'h3ff0000000000000;
          operand_b <= math_result;
          operation <= 3'd3;
          math_start <= 1'b1;
          resume_state <= SCALE_STATE;
          state <= WAIT_MATH;
        end

        SCALE_STATE: begin
          scale_factor <= math_result;
          state <= SCORE_INIT;
        end

        // Compute each dot product before scaling it.
        SCORE_INIT: begin
          acc_score <= 64'b0;
          read_state <= SCORE_TERM;
          state <= ADDRESS_STATE;
        end

        SCORE_TERM: begin
          operand_a <= k_q;
          operand_b <= r_q;
          operation <= 3'd2;
          math_start <= 1'b1;
          resume_state <= SCORE_ADD;
          state <= WAIT_MATH;
        end

        SCORE_ADD: begin
          operand_a <= acc_score;
          operand_b <= math_result;
          operation <= 3'd0;
          math_start <= 1'b1;
          resume_state <= SCORE_NEXT;
          state <= WAIT_MATH;
        end

        SCORE_NEXT: begin
          acc_score <= math_result;
          if (idx_k + 1 == len_w) begin
            idx_k <= 0;
            state <= SCORE_SCALE;
          end else begin
            idx_k <= idx_k + 1;
            read_state <= SCORE_TERM;
            state <= ADDRESS_STATE;
          end
        end

        SCORE_SCALE: begin
          operand_a <= math_result;
          operand_b <= scale_factor;
          operation <= 3'd2;
          math_start <= 1'b1;
          resume_state <= SCORE_STORE;
          state <= WAIT_MATH;
        end

        SCORE_STORE: begin
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              read_state <= SOFTMAX_INIT;
              state <= ADDRESS_STATE;
            end else begin
              idx_i <= idx_i + 1;
              state <= SCORE_INIT;
            end
          end else begin
            idx_l <= idx_l + 1;
            state <= SCORE_INIT;
          end
        end

        // Normalize over positions, independently for each head.
        SOFTMAX_INIT: begin
          max_score <= scores_q;
          normalizer <= 64'b0;
          state <= SOFTMAX_MAX;
        end

        SOFTMAX_MAX: begin
          if (fp_less(max_score, scores_q)) begin
            max_score <= scores_q;
          end
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            read_state <= SOFTMAX_DIFF;
            state <= ADDRESS_STATE;
          end else begin
            idx_l <= idx_l + 1;
            read_state <= SOFTMAX_MAX;
            state <= ADDRESS_STATE;
          end
        end

        SOFTMAX_DIFF: begin
          operand_a <= max_score;
          operand_b <= scores_q;
          operation <= 3'd1;
          math_start <= 1'b1;
          resume_state <= SOFTMAX_EXP;
          state <= WAIT_MATH;
        end

        SOFTMAX_EXP: begin
          operand_a <= math_result;
          operand_b <= 64'b0;
          operation <= 3'd5;
          math_start <= 1'b1;
          resume_state <= EXP_STORE;
          state <= WAIT_MATH;
        end

        EXP_STORE: begin
          operand_a <= normalizer;
          operand_b <= math_result;
          operation <= 3'd0;
          math_start <= 1'b1;
          resume_state <= SOFTMAX_SUM;
          state <= WAIT_MATH;
        end

        SOFTMAX_SUM: begin
          normalizer <= math_result;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            read_state <= SOFTMAX_DIV;
            state <= ADDRESS_STATE;
          end else begin
            idx_l <= idx_l + 1;
            read_state <= SOFTMAX_DIFF;
            state <= ADDRESS_STATE;
          end
        end

        SOFTMAX_DIV: begin
          operand_a <= scores_q;
          operand_b <= normalizer;
          operation <= 3'd3;
          math_start <= 1'b1;
          resume_state <= WEIGHT_STORE;
          state <= WAIT_MATH;
        end

        WEIGHT_STORE: begin
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              read_state <= NEURON_BIAS;
              state <= ADDRESS_STATE;
            end else begin
              idx_i <= idx_i + 1;
              read_state <= SOFTMAX_INIT;
              state <= ADDRESS_STATE;
            end
          end else begin
            idx_l <= idx_l + 1;
            read_state <= SOFTMAX_DIV;
            state <= ADDRESS_STATE;
          end
        end

        // Accumulate bias, input, recurrent, interface and weighted context terms.
        NEURON_BIAS: begin
          activation <= b_q;
          state <= INPUT_MUL;
        end

        INPUT_MUL: begin
          operand_a <= w_q;
          operand_b <= x_q;
          operation <= 3'd2;
          math_start <= 1'b1;
          resume_state <= INPUT_ADD;
          state <= WAIT_MATH;
        end

        INPUT_ADD: begin
          operand_a <= activation;
          operand_b <= math_result;
          operation <= 3'd0;
          math_start <= 1'b1;
          resume_state <= INPUT_NEXT;
          state <= WAIT_MATH;
        end

        INPUT_NEXT: begin
          activation <= math_result;
          if (idx_j + 1 == len_x) begin
            idx_j <= 0;
            read_state <= HIDDEN_MUL;
            state <= ADDRESS_STATE;
          end else begin
            idx_j <= idx_j + 1;
            read_state <= INPUT_MUL;
            state <= ADDRESS_STATE;
          end
        end

        HIDDEN_MUL: begin
          operand_a <= u_q;
          operand_b <= h_q;
          operation <= 3'd2;
          math_start <= 1'b1;
          resume_state <= HIDDEN_ADD;
          state <= WAIT_MATH;
        end

        HIDDEN_ADD: begin
          operand_a <= activation;
          operand_b <= math_result;
          operation <= 3'd0;
          math_start <= 1'b1;
          resume_state <= HIDDEN_NEXT;
          state <= WAIT_MATH;
        end

        HIDDEN_NEXT: begin
          activation <= math_result;
          if (idx_p + 1 == len_l) begin
            idx_p <= 0;
            read_state <= INTERFACE_MUL;
            state <= ADDRESS_STATE;
          end else begin
            idx_p <= idx_p + 1;
            read_state <= HIDDEN_MUL;
            state <= ADDRESS_STATE;
          end
        end

        INTERFACE_MUL: begin
          operand_a <= v_q;
          operand_b <= xi_q;
          operation <= 3'd2;
          math_start <= 1'b1;
          resume_state <= INTERFACE_ADD;
          state <= WAIT_MATH;
        end

        INTERFACE_ADD: begin
          operand_a <= activation;
          operand_b <= math_result;
          operation <= 3'd0;
          math_start <= 1'b1;
          resume_state <= INTERFACE_NEXT;
          state <= WAIT_MATH;
        end

        INTERFACE_NEXT: begin
          activation <= math_result;
          if (idx_s + 1 == len_s) begin
            idx_s <= 0;
            read_state <= CONTEXT_MUL;
            state <= ADDRESS_STATE;
          end else begin
            idx_s <= idx_s + 1;
            read_state <= INTERFACE_MUL;
            state <= ADDRESS_STATE;
          end
        end

        CONTEXT_MUL: begin
          operand_a <= d_q;
          operand_b <= rho_q;
          operation <= 3'd2;
          math_start <= 1'b1;
          resume_state <= CONTEXT_WEIGHT;
          state <= WAIT_MATH;
        end

        CONTEXT_WEIGHT: begin
          operand_a <= scores_q;
          operand_b <= math_result;
          operation <= 3'd2;
          math_start <= 1'b1;
          resume_state <= CONTEXT_ADD;
          state <= WAIT_MATH;
        end

        CONTEXT_ADD: begin
          operand_a <= activation;
          operand_b <= math_result;
          operation <= 3'd0;
          math_start <= 1'b1;
          resume_state <= CONTEXT_NEXT;
          state <= WAIT_MATH;
        end

        CONTEXT_NEXT: begin
          activation <= math_result;
          if (idx_m + 1 == len_m) begin
            idx_m <= 0;
            if (idx_i + 1 == len_r) begin
              idx_i <= 0;
              state <= ACTIVATE;
            end else begin
              idx_i <= idx_i + 1;
              read_state <= CONTEXT_MUL;
              state <= ADDRESS_STATE;
            end
          end else begin
            idx_m <= idx_m + 1;
            read_state <= CONTEXT_MUL;
            state <= ADDRESS_STATE;
          end
        end

        // Stable sigmoid using exp(-abs(activation)).
        ACTIVATE: begin
          operand_a <= activation;
          operand_b <= 64'b0;
          operation <= 3'd5;
          math_start <= 1'b1;
          resume_state <= SIGMOID_SUM;
          state <= WAIT_MATH;
        end

        SIGMOID_SUM: begin
          if (activation[63] == 1'b1) begin
            numerator <= math_result;
          end else begin
            numerator <= 64'h3ff0000000000000;
          end
          operand_a <= 64'h3ff0000000000000;
          operand_b <= math_result;
          operation <= 3'd0;
          math_start <= 1'b1;
          resume_state <= SIGMOID_DIV;
          state <= WAIT_MATH;
        end

        SIGMOID_DIV: begin
          operand_a <= numerator;
          operand_b <= math_result;
          operation <= 3'd3;
          math_start <= 1'b1;
          resume_state <= OUTPUT_STATE;
          state <= WAIT_MATH;
        end

        OUTPUT_STATE: begin
          H_OUT <= math_result;
          H_OUT_ENABLE <= 1'b1;
          if (idx_l + 1 == len_l) begin
            idx_l <= 0;
            READY <= 1'b1;
            state <= STARTER_STATE;
          end else begin
            idx_l <= idx_l + 1;
            read_state <= NEURON_BIAS;
            state <= ADDRESS_STATE;
          end
        end

        default: state <= STARTER_STATE;
      endcase
    end
  end
endmodule
