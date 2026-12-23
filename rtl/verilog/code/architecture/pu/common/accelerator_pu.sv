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

// Expose start and completion control for one neuron when the accelerator is enabled.
// CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.
module accelerator_pu #(
  // Sample width, dimension width and optional neural datapath.
  parameter DATA_SIZE              = 64,
  parameter CONTROL_SIZE           = 4,
  parameter ENABLE_ACCELERATOR_TOP = 1'b0
) (
  // Rising-edge clock and active-low reset.
  input CLK,
  input RST,

  // START requests an operation and READY indicates completion.
  input       START,
  output wire READY
);

  // Control-only entry point. Run one zero-input neuron when enabled.
  generate
    // Instantiate the controller with fixed stimulus for the standalone processing unit.
    if (ENABLE_ACCELERATOR_TOP) begin : gen_enabled
      // Run the controller with unit dimensions and zero-valued samples.
      accelerator_controller #(
        .DATA_SIZE   (DATA_SIZE),
        .CONTROL_SIZE(CONTROL_SIZE)
      ) u_core (
        .CLK             (CLK),
        .RST             (RST),
        .START           (START),
        .READY           (READY),
        .W_IN_L_ENABLE   (1'b1),
        .W_IN_X_ENABLE   (1'b1),
        .W_OUT_L_ENABLE  (),
        .W_OUT_X_ENABLE  (),
        .K_IN_I_ENABLE   (1'b1),
        .K_IN_L_ENABLE   (1'b1),
        .K_IN_K_ENABLE   (1'b1),
        .K_OUT_I_ENABLE  (),
        .K_OUT_L_ENABLE  (),
        .K_OUT_K_ENABLE  (),
        .D_IN_I_ENABLE   (1'b1),
        .D_IN_L_ENABLE   (1'b1),
        .D_IN_M_ENABLE   (1'b1),
        .D_OUT_I_ENABLE  (),
        .D_OUT_L_ENABLE  (),
        .D_OUT_M_ENABLE  (),
        .U_IN_L_ENABLE   (1'b1),
        .U_IN_P_ENABLE   (1'b1),
        .U_OUT_L_ENABLE  (),
        .U_OUT_P_ENABLE  (),
        .V_IN_L_ENABLE   (1'b1),
        .V_IN_S_ENABLE   (1'b1),
        .V_OUT_L_ENABLE  (),
        .V_OUT_S_ENABLE  (),
        .B_IN_ENABLE     (1'b1),
        .B_OUT_ENABLE    (),
        .X_IN_ENABLE     (1'b1),
        .X_OUT_ENABLE    (),
        .R_IN_I_ENABLE   (1'b1),
        .R_IN_K_ENABLE   (1'b1),
        .R_OUT_I_ENABLE  (),
        .R_OUT_K_ENABLE  (),
        .RHO_IN_I_ENABLE (1'b1),
        .RHO_IN_M_ENABLE (1'b1),
        .RHO_OUT_I_ENABLE(),
        .RHO_OUT_M_ENABLE(),
        .XI_IN_ENABLE    (1'b1),
        .XI_OUT_ENABLE   (),
        .H_IN_ENABLE     (1'b1),
        .H_OUT_ENABLE    (),
        .SIZE_X_IN       (CONTROL_SIZE'(1)),
        .SIZE_W_IN       (CONTROL_SIZE'(1)),
        .SIZE_L_IN       (CONTROL_SIZE'(1)),
        .SIZE_R_IN       (CONTROL_SIZE'(1)),
        .SIZE_S_IN       (CONTROL_SIZE'(1)),
        .SIZE_M_IN       (CONTROL_SIZE'(1)),
        .W_IN            ({DATA_SIZE{1'b0}}),
        .D_IN            ({DATA_SIZE{1'b0}}),
        .K_IN            ({DATA_SIZE{1'b0}}),
        .U_IN            ({DATA_SIZE{1'b0}}),
        .V_IN            ({DATA_SIZE{1'b0}}),
        .B_IN            ({DATA_SIZE{1'b0}}),
        .X_IN            ({DATA_SIZE{1'b0}}),
        .R_IN            ({DATA_SIZE{1'b0}}),
        .RHO_IN          ({DATA_SIZE{1'b0}}),
        .XI_IN           ({DATA_SIZE{1'b0}}),
        .H_IN            ({DATA_SIZE{1'b0}}),
        .W_OUT           (),
        .D_OUT           (),
        .K_OUT           (),
        .U_OUT           (),
        .V_OUT           (),
        .B_OUT           (),
        .H_OUT           ()
      );
    end else begin : gen_disabled  // Tie off the controller outputs when the neural datapath is absent.
      assign READY = 1'b0;
    end
  endgenerate

endmodule : accelerator_pu

// Route register accesses to arithmetic and neural operations and retain their completion status.
module accelerator_pu_registers #(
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
  output reg  [31:0] rdata,
  output reg         error,
  output wire        irq
);

  // Compatibility entry point for SoC and MPSoC register banks.
  accelerator_top #(
    .ENABLE_ACCELERATOR_TOP(ENABLE_ACCELERATOR_TOP)
  ) u_pu (
    .clk      (clk),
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
endmodule : accelerator_pu_registers
