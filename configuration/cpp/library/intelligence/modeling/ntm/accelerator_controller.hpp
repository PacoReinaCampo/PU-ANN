///////////////////////////////////////////////////////////////////////////////////
//                                            __ _      _     _                  //
//                                           / _(_)    | |   | |                 //
//                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 //
//               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 //
//              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 //
//               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 //
//                  | |                                                          //
//                  |_|                                                          //
//                                                                               //
//                                                                               //
//              PU-ANN                                                           //
//              Numerical accelerator model                                      //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

///////////////////////////////////////////////////////////////////////////////////
//                                                                               //
// Copyright (c) 2020-2024 by the author(s)                                      //
//                                                                               //
// Permission is hereby granted, free of charge, to any person obtaining a copy  //
// of this software and associated documentation files (the "Software"), to deal //
// in the Software without restriction, including without limitation the rights  //
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     //
// copies of the Software, and to permit persons to whom the Software is         //
// furnished to do so, subject to the following conditions:                      //
//                                                                               //
// The above copyright notice and this permission notice shall be included in    //
// all copies or substantial portions of the Software.                           //
//                                                                               //
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    //
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      //
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   //
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        //
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, //
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     //
// THE SOFTWARE.                                                                 //
//                                                                               //
// ============================================================================= //
// Author(s):                                                                    //
//   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           //
//                                                                               //
///////////////////////////////////////////////////////////////////////////////////

#pragma once

#include <cstddef>
#include <vector>

// Row-major arrays. Invalid inputs throw std::invalid_argument.

// Interpolate, circularly shift and sharpen content weights.
// keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
std::vector<double> ann_modeling_ntm_memory_addressing(std::size_t n, std::size_t m,
                                                      const std::vector<double>& keys, double strength,
                                                      double gate, const std::vector<double>& shift,
                                                      double gamma, const std::vector<double>& memory,
                                                      const std::vector<double>& previous);

// Softmax of strength-scaled cosine similarities.
// keys[h,n], strength[h], memory[m,n] -> result[h,m].
std::vector<double> ann_modeling_ntm_memory_matrix_content_based_addressing(
    std::size_t h, std::size_t n, std::size_t m, const std::vector<double>& keys,
    const std::vector<double>& strength, const std::vector<double>& memory);

// Softmax of strength-scaled cosine similarities.
// keys[n], strength, memory[m,n] -> result[m].
std::vector<double> ann_modeling_ntm_memory_vector_content_based_addressing(std::size_t n, std::size_t m,
                                                                           const std::vector<double>& keys,
                                                                           double strength,
                                                                           const std::vector<double>& memory);

// Read memory with a bank of heads.
// weights[h,m], memory[m,n] -> result[h,n].
std::vector<double> ann_modeling_ntm_read_heads_reading(std::size_t h, std::size_t m, std::size_t n,
                                                       const std::vector<double>& weights,
                                                       const std::vector<double>& memory);

// Project controller state to interface parameters.
// weights[h,m,n], hidden[n] -> result[h,m].
std::vector<double> ann_modeling_ntm_top_interface_matrix(std::size_t h, std::size_t m, std::size_t n,
                                                         const std::vector<double>& weights,
                                                         const std::vector<double>& hidden);

// Decode read keys into soft memory reads.
// keys[h,n], memory[m,n] -> result[h,n].
std::vector<double> ann_modeling_ntm_top_interface_top(std::size_t h, std::size_t n, std::size_t m,
                                                      const std::vector<double>& keys,
                                                      const std::vector<double>& memory);

// Project controller state to interface parameters.
// weights[m,n], hidden[n] -> result[m].
std::vector<double> ann_modeling_ntm_top_interface_vector(std::size_t m, std::size_t n,
                                                         const std::vector<double>& weights,
                                                         const std::vector<double>& hidden);

// Combine read vectors and direct controller output.
// projection[p,h,n], reads[h,n], direct[p,d], hidden[d] -> result[p].
std::vector<double> ann_modeling_ntm_top_output_vector(std::size_t p, std::size_t h, std::size_t n,
                                                      std::size_t d, const std::vector<double>& projection,
                                                      const std::vector<double>& reads,
                                                      const std::vector<double>& direct,
                                                      const std::vector<double>& hidden);

// Read external memory and project controller output.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d] -> result[p].
std::vector<double> ann_modeling_ntm_top_top(std::size_t h, std::size_t n, std::size_t m, std::size_t p,
                                            std::size_t d, const std::vector<double>& keys,
                                            const std::vector<double>& memory,
                                            const std::vector<double>& projection,
                                            const std::vector<double>& direct,
                                            const std::vector<double>& hidden);

// Read external memory and project controller output with learned bias.
// keys[h,n], memory[m,n], projection[p,h,n], direct[p,d], hidden[d], bias[p] -> result[p].
std::vector<double> ann_modeling_ntm_trained_trained_top(
    std::size_t h, std::size_t n, std::size_t m, std::size_t p, std::size_t d,
    const std::vector<double>& keys, const std::vector<double>& memory, const std::vector<double>& projection,
    const std::vector<double>& direct, const std::vector<double>& hidden, const std::vector<double>& bias);

// Apply independent erase masks from all heads.
// memory[m,n], weights[h,m], erase[h,n] -> result[m,n].
std::vector<double> ann_modeling_ntm_write_heads_erasing(std::size_t m, std::size_t n, std::size_t h,
                                                        const std::vector<double>& memory,
                                                        const std::vector<double>& weights,
                                                        const std::vector<double>& erase);

// Add the write vectors from all heads.
// memory[m,n], weights[h,m], value[h,n] -> result[m,n].
std::vector<double> ann_modeling_ntm_write_heads_writing(std::size_t m, std::size_t n, std::size_t h,
                                                        const std::vector<double>& memory,
                                                        const std::vector<double>& weights,
                                                        const std::vector<double>& value);

bool check_intelligence_modeling_ntm_memory();
