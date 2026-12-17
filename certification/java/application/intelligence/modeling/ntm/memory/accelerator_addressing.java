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

package ann.application.intelligence.modeling.ntm.memory;

public final class accelerator_addressing {
  public static void main(String[] args) {
    {
      double[] actual =
          ann.library.intelligence.modeling.ntm.memory.accelerator_vector_content_based_addressing
              .accelerator_vector_content_based_addressing(
                  2, 2, new double[] {0.375, 0.75}, 0.5, new double[] {0.625, 0.125, 0.5, 0.875});
      double[] expected = new double[] {0.4520825428991534, 0.5479174571008466};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("vector_content_based_addressing");
    }
    {
      double[] actual =
          ann.library.intelligence.modeling.ntm.memory.accelerator_matrix_content_based_addressing
              .accelerator_matrix_content_based_addressing(2, 2, 2, new double[] {0.5, 0.875, 0.375, 0.75},
                  new double[] {0.625, 0.125}, new double[] {0.75, 0.25, 0.625, 0.125});
      double[] expected =
          new double[] {0.5138184442206989, 0.4861815557793012, 0.5029114098607035, 0.4970885901392965};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("matrix_content_based_addressing");
    }
    {
      double[] actual =
          ann.library.intelligence.modeling.ntm.memory.accelerator_addressing.accelerator_addressing(2, 2,
              new double[] {0.375, 0.75}, 0.5, 0.5, new double[] {0.75, 0.25}, 1.25,
              new double[] {0.125, 0.5, 0.875, 0.375}, new double[] {0.25, 0.625});
      double[] expected = new double[] {0.44643241733089095, 0.5535675826691091};
      if (actual.length != expected.length)
        throw new AssertionError("Output size");
      for (int i = 0; i < expected.length; ++i)
        if (!(Math.abs(actual[i] - expected[i]) < 1e-10))
          throw new AssertionError("addressing");
    }
  }
}
