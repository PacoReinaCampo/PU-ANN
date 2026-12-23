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


// AMBA APB4. Zero wait states. Writes commit only in the access phase.
// Adapt APB4 transactions to the single processing unit.
module accelerator_pu_apb4 #(
  // Select the neural datapath and the base address for register decoding.
  parameter        ENABLE_ACCELERATOR_TOP = 1'b1,
  parameter [31:0] BASE_ADDR              = 32'h00000000
) (
  // APB setup and access phases with byte strobes and error reporting.
  input  wire        pclk,
  input  wire        presetn,
  input  wire        psel,
  input  wire        penable,
  input  wire [31:0] paddr,
  input  wire        pwrite,
  input  wire [ 2:0] pprot,
  input  wire [31:0] pwdata,
  input  wire [ 3:0] pstrb,
  output wire [31:0] prdata,
  output wire        pready,
  output wire        pslverr,
  output wire        irq
);
  // Select the local register offset.
  reg  [31:0] addr;
  // Register write and read paths with access and error qualifiers.
  wire [31:0] wdata;
  wire [31:0] rdata;
  wire [ 3:0] strb;
  wire        access_en;
  wire        wr;
  wire        error;
  wire        rst_n = presetn;

  // Capture the setup address before the zero-wait access phase.
  always @(posedge pclk or negedge presetn) begin : p_setup
    if (!presetn) addr <= 0;
    else if (psel && !penable) addr <= paddr - BASE_ADDR;
  end
  assign wdata     = pwdata;
  assign wr        = pwrite;
  assign strb      = pstrb;
  assign pready    = rst_n;
  assign access_en = psel && penable && pready;
  assign pslverr   = access_en && error;
  assign prdata    = access_en && !pwrite && !error ? rdata : 0;

  // Route accepted accesses to the accelerator register bank.
  accelerator_top #(
    .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP)
  ) u_registers (
    .clk      (pclk),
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

endmodule : accelerator_pu_apb4
