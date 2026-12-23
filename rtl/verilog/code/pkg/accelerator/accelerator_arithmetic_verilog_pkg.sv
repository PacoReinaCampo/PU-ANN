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

// Share numeric constants, operand types and arithmetic operations across the datapath.
package accelerator_arithmetic_verilog_pkg;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // Sample and dimension widths in bits.
  parameter DATA_SIZE = 64;
  parameter CONTROL_SIZE = 4;

  // Small integers at the dimension counter width.
  localparam logic [CONTROL_SIZE-1:0] ZERO_CONTROL = 0;
  localparam logic [CONTROL_SIZE-1:0] ONE_CONTROL = 1;
  localparam logic [CONTROL_SIZE-1:0] TWO_CONTROL = 2;
  localparam logic [CONTROL_SIZE-1:0] THREE_CONTROL = 3;
  localparam logic [CONTROL_SIZE-1:0] FOUR_CONTROL = 4;
  localparam logic [CONTROL_SIZE-1:0] FIVE_CONTROL = 5;

  // Unsigned operand encodings from zero through five.
  localparam logic [DATA_SIZE-1:0] ZERO_UDATA = 0;
  localparam logic [DATA_SIZE-1:0] ONE_UDATA = 1;
  localparam logic [DATA_SIZE-1:0] TWO_UDATA = 2;
  localparam logic [DATA_SIZE-1:0] THREE_UDATA = 3;
  localparam logic [DATA_SIZE-1:0] FOUR_UDATA = 4;
  localparam logic [DATA_SIZE-1:0] FIVE_UDATA = 5;

  // Word patterns for nonnegative signed operands.
  localparam logic [DATA_SIZE-1:0] ZERO_SDATA = 0;
  localparam logic [DATA_SIZE-1:0] ONE_SDATA = 1;
  localparam logic [DATA_SIZE-1:0] TWO_SDATA = 2;
  localparam logic [DATA_SIZE-1:0] THREE_SDATA = 3;
  localparam logic [DATA_SIZE-1:0] FOUR_SDATA = 4;
  localparam logic [DATA_SIZE-1:0] FIVE_SDATA = 5;

  // Real-valued counterparts of the encoded operands.
  localparam real ZERO_REAL = 0.0;
  localparam real ONE_REAL = 1.0;
  localparam real TWO_REAL = 2.0;
  localparam real THREE_REAL = 3.0;
  localparam real FOUR_REAL = 4.0;
  localparam real FIVE_REAL = 5.0;

  // Binary64 encodings of the small integer constants.
  localparam logic [DATA_SIZE-1:0] ZERO_DATA = 64'h0000000000000000;
  localparam logic [DATA_SIZE-1:0] ONE_DATA = 64'h3ff0000000000000;
  localparam logic [DATA_SIZE-1:0] TWO_DATA = 64'h4000000000000000;
  localparam logic [DATA_SIZE-1:0] THREE_DATA = 64'h4008000000000000;
  localparam logic [DATA_SIZE-1:0] FOUR_DATA = 64'h4010000000000000;
  localparam logic [DATA_SIZE-1:0] FIVE_DATA = 64'h4014000000000000;

  //////////////////////////////////////////////////////////////////////////////
  // Types
  //////////////////////////////////////////////////////////////////////////////

  // Store one data word at each packed vector position.
  typedef logic [CONTROL_SIZE-1:0][DATA_SIZE-1:0] vector_buffer_t;
  // Pack the column index into the fastest varying position.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] matrix_buffer_t;
  // Pack the innermost tensor axis contiguously.
  typedef logic [CONTROL_SIZE*CONTROL_SIZE*CONTROL_SIZE-1:0][DATA_SIZE-1:0] tensor_buffer_t;

  // Binary64 datapath for finite, normal operands. Flush subnormals to zero
  // and saturate overflow. Division by zero returns zero.
  typedef logic [63:0] ann_word_t;

  //////////////////////////////////////////////////////////////////////////////
  // Functions
  //////////////////////////////////////////////////////////////////////////////

  // Packed buffers store the last index contiguously.
  function automatic int matrix_index(input logic [CONTROL_SIZE-1:0] i,  // Outermost packed index.
                                      input logic [CONTROL_SIZE-1:0] j);
    return int'(i) * CONTROL_SIZE + int'(j);
  endfunction

  function automatic int tensor_index(input logic [CONTROL_SIZE-1:0] i,  // Outermost packed index.
                                      input logic [CONTROL_SIZE-1:0] j,  // Second packed index.
                                      input logic [CONTROL_SIZE-1:0] k);
    return matrix_index(i, j) * CONTROL_SIZE + int'(k);
  endfunction

  function automatic logic fp_less(input ann_word_t a,  // Left floating-point operand.
                                   input ann_word_t b);
    if (a[63] != b[63]) return a[63];
    return a[63] ? a > b : a < b;
  endfunction

  // Extract the biased exponent without sign extension.
  function automatic int exponent(input ann_word_t a  /* Binary64 operand. */);
    return {21'b0, a[62:52]};
  endfunction

  // Normalize bit 55 and round to nearest, ties to even.
  function automatic ann_word_t pack_word(input logic sign_bit,  // Sign of the packed floating-point result.
                                          input int power,  // Exponent before packing.
                                          input ann_word_t value);
    // Working significand and exponent during normalization and rounding.
    ann_word_t mantissa;
    int        e;
    mantissa = value;
    e        = power;
    if (value == 0) return ZERO_DATA;
    if (mantissa[56]) begin
      mantissa[1] |= mantissa[0];
      mantissa >>= 1;
      e++;
    end
    for (int i = 0; i < 55; i++) begin
      if (!mantissa[55]) begin
        mantissa <<= 1;
        e--;
      end
    end
    if (mantissa[2] && (mantissa[3] || |mantissa[1:0])) begin
      mantissa += 8;
      if (mantissa[56]) e++;
    end
    if (e < 1) return ZERO_DATA;
    if (e > 2046) return {sign_bit, 63'h7fefffffffffffff};
    return {sign_bit, e[10:0], mantissa[54:3]};
  endfunction

  // Restore the implicit leading bit of a normalized operand.
  function automatic logic [52:0] fraction(input ann_word_t a  /* Binary64 operand. */);
    return {1'b1, a[51:0]};
  endfunction

  function automatic ann_word_t fp_add(input ann_word_t a,  // Left floating-point operand.
                                       input ann_word_t b);
    // Align the smaller operand to the larger exponent.
    ann_word_t hi;
    ann_word_t lo;
    ann_word_t x;
    ann_word_t y;
    int        distance;
    hi = a[62:0] >= b[62:0] ? a : b;
    lo = a[62:0] >= b[62:0] ? b : a;
    if (exponent(hi) == 0) return ZERO_DATA;
    distance = exponent(hi) - exponent(lo);
    if (exponent(lo) == 0 || distance > 55) return hi;
    x = {8'b0, fraction(hi), 3'b0};
    y = {8'b0, fraction(lo), 3'b0};
    if (((y >> distance) << distance) != y) y = (y >> distance) | 1;
    else y >>= distance;
    return pack_word(hi[63], exponent(hi), hi[63] == lo[63] ? x + y : x - y);
  endfunction

  function automatic ann_word_t fp_sub(input ann_word_t a,  // Left floating-point operand.
                                       input ann_word_t b);
    return fp_add(a, {~b[63], b[62:0]});
  endfunction

  function automatic ann_word_t fp_mul(input ann_word_t a,  // Left floating-point operand.
                                       input ann_word_t b);
    // Widen the product before normalizing the significand.
    logic      [105:0] product;
    ann_word_t         m;
    if (exponent(a) == 0 || exponent(b) == 0) return ZERO_DATA;
    product = fraction(a) * fraction(b);
    m       = {7'b0, product[105:49]};
    if (|product[48:0]) m[0] = 1;
    return pack_word(a[63] ^ b[63], exponent(a) + exponent(b) - 1023, m);
  endfunction

  // A zero norm contributes zero similarity.
  function automatic ann_word_t fp_div(input ann_word_t a,  // Left floating-point operand.
                                       input ann_word_t b);
    // Partial remainder, divisor and emerging quotient.
    ann_word_t rem_q;
    ann_word_t divisor;
    ann_word_t quotient;
    if (exponent(a) == 0 || exponent(b) == 0) return ZERO_DATA;
    rem_q    = {11'b0, fraction(a)};
    divisor  = {11'b0, fraction(b)};
    quotient = 0;
    for (int i = 55; i >= 0; i--) begin
      if (rem_q >= divisor) begin
        quotient[i] = 1;
        rem_q -= divisor;
      end
      rem_q <<= 1;
    end
    if (rem_q != 0) quotient[0] = 1;
    return pack_word(a[63] ^ b[63], exponent(a) - exponent(b) + 1023, quotient);
  endfunction

  // Compute the square root by testing successive root bits.
  function automatic ann_word_t fp_sqrt(input ann_word_t a  /* Binary64 operand. */);
    // Working values for digit-by-digit square root extraction.
    logic      [111:0] radicand;
    ann_word_t         rem_q;
    ann_word_t         root;
    ann_word_t         trial;
    if (exponent(a) == 0 || a[63]) return ZERO_DATA;
    radicand = {1'b0, fraction(a), 58'b0};
    if (!a[52]) radicand <<= 1;
    root  = 0;
    rem_q = 0;
    for (int i = 55; i >= 0; i--) begin
      rem_q = {rem_q[61:0], radicand[2*i+:2]};
      trial = (root << 2) + 1;
      root <<= 1;
      if (rem_q >= trial) begin
        rem_q -= trial;
        root[0] = 1;
      end
    end
    if (rem_q != 0) root[0] = 1;
    return pack_word(0, (exponent(a) + 1023) / 2, root);
  endfunction

  // IEEE math_real.UNIFORM, with both seeds carried between samples.
  function automatic logic [64:0] uniform_sample(input integer seed1,  // First random stream state.
                                                 input integer seed2);
    // Update each random stream before combining the seeds.
    integer k;
    integer z;
    k     = seed1 / 53668;
    seed1 = 40014 * (seed1 - k * 53668) - k * 12211;
    if (seed1 < 0) seed1 += 2147483563;
    k     = seed2 / 52774;
    seed2 = 40692 * (seed2 - k * 52774) - k * 3791;
    if (seed2 < 0) seed2 += 2147483399;
    z = seed1 - seed2;
    if (z < 1) z += 2147483562;
    return {seed1, seed2, z * 4.656613e-10 > 0.5};
  endfunction

  // Build a random scalar from successive samples of two seeded streams.
  function automatic logic [DATA_SIZE-1:0] scalar_randomness_generation(
    input integer seed1_in,  // First random stream state.
    input integer seed2_in);
    // Local generator state and partially assembled random sample.
    integer                 seed1;
    integer                 seed2;
    logic                   r;
    logic   [DATA_SIZE-1:0] random_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int m = 0; m < DATA_SIZE; m++) begin
      {seed1, seed2, r} = uniform_sample(seed1, seed2);

      random_sample[m] = r;
    end

    return random_sample;

  endfunction

  // Build a random vector from successive samples of two seeded streams.
  function automatic vector_buffer_t vector_randomness_generation(
    input integer data_l_in,  // Random sample count along L.
    input integer seed1_in,  // First random stream state.
    input integer seed2_in);
    // Local generator state and partially assembled random sample.
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    vector_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int l = 0; l < data_l_in; l++) begin
      for (int m = 0; m < DATA_SIZE; m++) begin
        {seed1, seed2, r} = uniform_sample(seed1, seed2);

        word_sample[m] = r;
      end
      random_sample[l] = word_sample;
    end

    return random_sample;

  endfunction

  // Build a random matrix from successive samples of two seeded streams.
  function automatic matrix_buffer_t matrix_randomness_generation(
    input integer data_i_in,  // Random sample count along I.
    input integer data_j_in,  // Random sample count along J.
    input integer seed1_in,  // First random stream state.
    input integer seed2_in);
    // Local generator state and partially assembled random sample.
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    matrix_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int i = 0; i < data_i_in; i++) begin
      for (int j = 0; j < data_j_in; j++) begin
        for (int m = 0; m < DATA_SIZE; m++) begin
          {seed1, seed2, r} = uniform_sample(seed1, seed2);

          word_sample[m] = r;
        end
        random_sample[matrix_index(CONTROL_SIZE'(i), CONTROL_SIZE'(j))] = word_sample;
      end
    end

    return random_sample;

  endfunction

  // Build a random tensor from successive samples of two seeded streams.
  function automatic tensor_buffer_t tensor_randomness_generation(
    input integer data_i_in,  // Random sample count along I.
    input integer data_j_in,  // Random sample count along J.
    input integer data_k_in,  // Random sample count along K.
    input integer seed1_in,  // First random stream state.
    input integer seed2_in);
    // Local generator state and partially assembled random sample.
    integer                         seed1;
    integer                         seed2;
    logic                           r;
    tensor_buffer_t                 random_sample;
    logic           [DATA_SIZE-1:0] word_sample;

    seed1 = seed1_in;
    seed2 = seed2_in;

    // randomness generation
    for (int i = 0; i < data_i_in; i++) begin
      for (int j = 0; j < data_j_in; j++) begin
        for (int k = 0; k < data_k_in; k++) begin
          for (int m = 0; m < DATA_SIZE; m++) begin
            {seed1, seed2, r} = uniform_sample(seed1, seed2);

            word_sample[m] = r;
          end
          random_sample[tensor_index(CONTROL_SIZE'(i), CONTROL_SIZE'(j), CONTROL_SIZE'(k))] = word_sample;
        end
      end
    end

    return random_sample;

  endfunction

endpackage : accelerator_arithmetic_verilog_pkg
