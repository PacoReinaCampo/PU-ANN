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

package memory

import "math"

// Interpolate, circularly shift and sharpen content weights.
// keys[n], strength, gate, shift[m], gamma, memory[m,n], previous[m] -> result[m].
func AcceleratorAddressing(n int, m int, keys []float64, strength float64, gate float64, shift []float64, gamma float64, memory []float64, previous []float64) []float64 {
	if n <= 0 || m <= 0 || len(keys) != n || len(shift) != m || len(memory) != m*n || len(previous) != m {
		panic("Invalid addressing dimensions")
	}
	scores := make([]float64, m)
	lookup := make([]float64, m)
	result := make([]float64, m)
	var peak float64
	var total float64
	var dot float64
	var aa float64
	var bb float64
	var shifted float64
	for i := 0; i < m; i++ {
		dot = 0.0
		aa = 0.0
		bb = 0.0
		for j := 0; j < n; j++ {
			dot = dot + (keys[j] * memory[i*n+j])
			aa = aa + (keys[j] * keys[j])
			bb = bb + (memory[i*n+j] * memory[i*n+j])
		}
		scores[i] = ((strength * dot) / (math.Sqrt((aa * bb)) + 1e-08))
	}
	peak = scores[0]
	for i := 0; i < m; i++ {
		if scores[i] > peak {
			peak = scores[i]
		}
	}
	total = 0.0
	for i := 0; i < m; i++ {
		scores[i] = math.Exp((scores[i] - peak))
		total = total + scores[i]
	}
	for i := 0; i < m; i++ {
		lookup[i] = (((gate * scores[i]) / total) + ((1.0 - gate) * previous[i]))
	}
	if !(gamma >= 1.0) {
		panic("addressing")
	}
	total = 0.0
	for i := 0; i < m; i++ {
		shifted = 0.0
		for j := 0; j < m; j++ {
			shifted = shifted + (lookup[(((i+m)-j)%m)] * shift[j])
		}
		if !(shifted >= 0.0) {
			panic("addressing")
		}
		if shifted > 0.0 {
			result[i] = math.Exp((gamma * math.Log(shifted)))
		}
		total = total + result[i]
	}
	if !(total > 0.0) {
		panic("addressing")
	}
	for i := 0; i < m; i++ {
		result[i] = result[i] / total
	}
	return result
}
