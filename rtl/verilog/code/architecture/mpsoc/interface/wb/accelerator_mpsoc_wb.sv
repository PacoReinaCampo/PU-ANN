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


// Wishbone classic, byte addresses. ACK and ERR are mutually exclusive.
// Adapt Wishbone transactions to the independent MIMD register banks.
module accelerator_mpsoc_wb #(
  // Select the neural datapath and the base address for register decoding.
  parameter        ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter [31:0] BASE_ADDR              = 32'h00000000
) (
  // Wishbone byte selection, cycle qualification and transfer termination.
  input  wire        clk_i,
  input  wire        rst_i,
  input  wire [31:0] adr_i,
  input  wire [31:0] dat_i,
  input  wire [ 3:0] sel_i,
  input  wire        we_i,
  input  wire        cyc_i,
  input  wire        stb_i,
  output wire [31:0] dat_o,
  output wire        ack_o,
  output wire        err_o,
  output wire        irq
);
  // Register address, byte strobes and data returned by the register bank.
  wire [31:0] addr;
  wire [31:0] wdata;
  wire [31:0] rdata;
  wire [ 3:0] strb;
  wire        access_en;
  wire        wr;
  wire        error;
  wire        rst_n = ~rst_i;

  assign addr      = adr_i - BASE_ADDR;
  assign wdata     = dat_i;
  assign wr        = we_i;
  assign strb      = sel_i;
  assign access_en = rst_n && cyc_i && stb_i;
  assign ack_o     = access_en && !error;
  assign err_o     = access_en && error;
  assign dat_o     = ack_o && !we_i ? rdata : 0;

  // Route accepted accesses to the accelerator register bank.
  accelerator_mpsoc #(
    .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP)
  ) u_registers (
    .clk      (clk_i),
    .rst_n    (rst_n),
    .access_en(access_en),
    .wr       (wr),
    .addr     (addr),
    .wdata    (wdata),
    .strb     (strb),
    .rdata    (rdata),
    .error    (error),
    .irq      (irq)
  );

endmodule : accelerator_mpsoc_wb
