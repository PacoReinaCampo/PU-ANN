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
//              Peripheral-ANN for MPSoC                                      //
//              Artificial Neural Network for MPSoC                           //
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

// SIMD: both lanes accept commands, dimensions and sample strobes together.
// A rejected broadcast must not commit on either lane. IRQ means both are done.
// Byte address bit 8 selects the bank (0x000 or 0x100). Keep upper bits for range checks.
// Broadcast commands to both SIMD lanes and require joint completion.
module accelerator_soc #(
  // Include the neural datapath when enabled.
  parameter ENABLE_ACCELERATOR_TOP = 1'b1
) (
  // Register access with byte strobes, error indication and completion interrupt.
  input  wire        clk,
  input  wire        rst_n,
  input  wire        access_en,
  input  wire        wr,
  input  wire [31:0] addr,
  input  wire [31:0] wdata,
  input  wire [ 3:0] strb,
  output wire [31:0] rdata,
  output wire        error,
  output wire        irq
);
  // Remove the lane select bit from the local register address.
  wire [31:0] offset = addr & 32'hfffffeff;
  wire [31:0] data                         [0:1];
  wire [ 1:0] fault;
  wire [ 1:0] done;

  assign rdata = data[addr[8]];
  // Distribute shared commands to both SIMD lanes.
  wire broadcast = wr && (offset == 32'h08 || offset == 32'h14 || offset == 32'h18);
  assign error = broadcast ? |fault : fault[addr[8]];
  assign irq   = &done;

  // Give each lane its own register bank and completion signal.
  for (genvar lane = 0; lane < 2; lane = lane + 1) begin : gen_lanes
    // Qualify access to this lane with address selection and error status.
    wire enable = access_en && (broadcast || addr[8] == lane) && !error;
    // Route accepted accesses to the accelerator register bank.
    accelerator_pu_registers #(
      .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP)
    ) u_registers (
      .clk      (clk),
      .rst_n    (rst_n),
      .access_en(enable),
      .wr       (wr),
      .addr     (offset),
      .wdata    (wdata),
      .strb     (strb),
      .rdata    (data[lane]),
      .error    (fault[lane]),
      .irq      (done[lane])
    );
  end
endmodule : accelerator_soc
