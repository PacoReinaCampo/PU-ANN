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

// Provide the fixed-point range reduction tables and activation functions for binary64 samples.
package accelerator_core_verilog_pkg;

  import accelerator_arithmetic_verilog_pkg::*;
  import accelerator_math_verilog_pkg::*;

  // Fixed-point representation of unity with 54 fractional bits.
  localparam ann_word_t UNIT_Q = 64'h0040000000000000;

  // -ln(1 - 2**(-i)) in Q10.54. Each rotation uses one shift and subtraction.
  function automatic ann_word_t step_q(input int i  /* Logarithmic step index. */);
    case (i)
      1:       return 64'h002c5c85fdf473de;
      2:       return 64'h001269621134db92;
      3:       return 64'h00088bc74113f23e;
      4:       return 64'h000421662d678e82;
      5:       return 64'h0002082bb13ce888;
      6:       return 64'h0001020565893584;
      7:       return 64'h00008080abac46f4;
      8:       return 64'h000040201565622d;
      9:       return 64'h0000200802abab11;
      10:      return 64'h0000100200556559;
      11:      return 64'h00000800800aabab;
      12:      return 64'h0000040020015565;
      13:      return 64'h0000020008002aac;
      14:      return 64'h0000010002000555;
      15:      return 64'h00000080008000ab;
      16:      return 64'h0000004000200015;
      17:      return 64'h0000002000080003;
      18:      return 64'h0000001000020000;
      19:      return 64'h0000000800008000;
      20:      return 64'h0000000400002000;
      21:      return 64'h0000000200000800;
      22:      return 64'h0000000100000200;
      23:      return 64'h0000000080000080;
      24:      return 64'h0000000040000020;
      25:      return 64'h0000000020000008;
      26:      return 64'h0000000010000002;
      27:      return 64'h0000000008000000;
      28:      return 64'h0000000004000000;
      29:      return 64'h0000000002000000;
      30:      return 64'h0000000001000000;
      31:      return 64'h0000000000800000;
      32:      return 64'h0000000000400000;
      33:      return 64'h0000000000200000;
      34:      return 64'h0000000000100000;
      35:      return 64'h0000000000080000;
      36:      return 64'h0000000000040000;
      37:      return 64'h0000000000020000;
      38:      return 64'h0000000000010000;
      39:      return 64'h0000000000008000;
      40:      return 64'h0000000000004000;
      41:      return 64'h0000000000002000;
      42:      return 64'h0000000000001000;
      43:      return 64'h0000000000000800;
      44:      return 64'h0000000000000400;
      45:      return 64'h0000000000000200;
      46:      return 64'h0000000000000100;
      47:      return 64'h0000000000000080;
      48:      return 64'h0000000000000040;
      49:      return 64'h0000000000000020;
      50:      return 64'h0000000000000010;
      51:      return 64'h0000000000000008;
      52:      return 64'h0000000000000004;
      53:      return 64'h0000000000000002;
      54:      return 64'h0000000000000001;
      default: return 0;
    endcase
  endfunction

  // Approximate exp(-abs(a)) in fixed point using shift and subtract steps.
  function automatic ann_word_t decay_q(input ann_word_t a  /* Binary64 operand. */);
    // Residual and accumulated approximation during range reduction.
    ann_word_t residual;
    ann_word_t result;
    if (exponent(a) >= 1029) begin
      residual = 0;
      result   = 0;
    end else begin
      residual = {4'b0, fraction(a), 7'b0} >> (1028 - exponent(a));
      result   = UNIT_Q;
    end
    for (int i = 6; i >= 0; i--) begin
      if (residual >= (step_q(1) << i)) begin
        residual -= step_q(1) << i;
        result >>= (1 << i);
      end
    end
    for (int i = 2; i <= 54; i++) begin
      for (int j = 0; j < 2; j++) begin
        if (residual >= step_q(i)) begin
          residual -= step_q(i);
          result -= result >> i;
        end
      end
    end
    return result;
  endfunction

  // Compute exp(-abs(a)) with range reduction and binary64 packing.
  function automatic ann_word_t exp_negative(input ann_word_t a  /* Binary64 operand. */);
    // Range reduction must not shift the significand into fixed-point underflow.
    ann_word_t residual;
    ann_word_t result;
    integer    power;
    power = 1024;
    if (exponent(a) >= 1033) begin
      residual = 0;
      result   = 0;
    end else begin
      residual = {fraction(a), 11'b0} >> (1032 - exponent(a));
      result   = UNIT_Q;
    end
    for (int i = 10; i >= 0; i--) begin
      if (residual >= (step_q(1) << i)) begin
        residual -= step_q(1) << i;
        power -= 1 << i;
      end
    end
    for (int i = 2; i <= 54; i++) begin
      for (int j = 0; j < 2; j++) begin
        if (residual >= step_q(i)) begin
          residual -= step_q(i);
          result -= result >> i;
        end
      end
    end
    return pack_word(0, power, result);
  endfunction

  // Use the sign to evaluate the sigmoid with a nonpositive exponential argument.
  function automatic ann_word_t logistic(input ann_word_t a  /* Binary64 operand. */);
    // Magnitude-dependent exponential shared by both signs.
    ann_word_t decay;
    decay = exp_negative(a);
    return fp_div(a[63] ? decay : ONE_DATA, fp_add(ONE_DATA, decay));
  endfunction

  // Recover the hyperbolic tangent from the sigmoid of twice the input.
  function automatic ann_word_t fp_tanh(input ann_word_t a  /* Binary64 operand. */);
    return fp_sub(fp_mul(TWO_DATA, logistic(fp_add(a, a))), ONE_DATA);
  endfunction

  // Combine the positive part of the input with a logarithmic correction and unit offset.
  function automatic ann_word_t oneplus(input ann_word_t a  /* Binary64 operand. */);
    // Residual and accumulated approximation during range reduction.
    ann_word_t residual;
    ann_word_t result;
    ann_word_t trial;
    ann_word_t base;
    base     = a[63] ? ONE_DATA : fp_add(ONE_DATA, a);
    residual = UNIT_Q + decay_q(a);
    result   = 0;
    for (int i = 1; i <= 54; i++) begin
      for (int j = 0; j < 2; j++) begin
        trial = residual - (residual >> i);
        if (trial >= UNIT_Q) begin
          residual = trial;
          result += step_q(i);
        end
      end
    end
    return fp_add(base, pack_word(0, 1024, result));
  endfunction

endpackage : accelerator_core_verilog_pkg
