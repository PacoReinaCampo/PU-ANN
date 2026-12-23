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
// Copyright (c) 2022-2025 by the author(s)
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

`include "accelerator_interface.sv"
`include "accelerator_test.sv"

// Generate reset and connect the class-based test to the registered adder.
module accelerator_testbench;
  // Clock and reset for the current test.
  bit clk;
  bit rst;

  // Share signal values between the fixture and the test driver.
  peripheral_design_if u_vif (
    .clk(clk),
    .rst(rst)
  );

  // Connect the design under test to the stimulus and response signals.
  accelerator_design u_dut (
    .clk(u_vif.clk),
    .rst(u_vif.rst),

    .in1(u_vif.ip1),
    .in2(u_vif.ip2),

    .out(u_vif.out)
  );

  // Run the test program against the shared interface.
  accelerator_test u_test (.vif(u_vif));

  // Generate the reset sequence before applying stimulus.
  initial begin : p_reset
    clk = 0;
    rst = 1;
    #5;

    rst = 0;
  end

  // Record waveforms for post-simulation inspection.
  initial begin : p_wave_dump
    // Dump waves
    $dumpfile("dump.vcd");
    $dumpvars(0);
  end

  // Keep the named clock after the test program to preserve its XSim random stream.
  always begin : p_clock
    #2 clk = ~clk;
  end
endmodule
