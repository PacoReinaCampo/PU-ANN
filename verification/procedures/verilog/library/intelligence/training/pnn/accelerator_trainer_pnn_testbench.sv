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

// Connect the trainer PNN stimulus to the selected test instances.
module accelerator_trainer_pnn_testbench;

  //////////////////////////////////////////////////////////////////////////////
  // Constants
  //////////////////////////////////////////////////////////////////////////////

  // SYSTEM-SIZE
  parameter DATA_SIZE = 64;
  parameter CONTROL_SIZE = 4;

  // Dimension limits used to construct the stimulus sequences.
  parameter X = 64;
  parameter Y = 64;
  parameter N = 64;
  parameter W = 64;
  parameter L = 64;
  parameter R = 64;

  //////////////////////////////////////////////////////////////////////////////
  // Signals
  //////////////////////////////////////////////////////////////////////////////

  // Clock and reset for the current test.
  wire clk;
  wire rst;

  // CONTROLLER
  // Start and completion handshake for the controller test.
  wire start_controller;
  wire ready_controller;

  // Qualify incoming samples on the W stream.
  wire w_in_l_enable_controller;
  wire w_in_x_enable_controller;

  // Qualify incoming samples on the K stream.
  wire k_in_i_enable_controller;
  wire k_in_l_enable_controller;
  wire k_in_k_enable_controller;

  // Qualify incoming samples on the U stream.
  wire u_in_l_enable_controller;
  wire u_in_p_enable_controller;

  // Qualify incoming samples on the B stream.
  wire b_in_enable_controller;

  // Qualify incoming samples on the X stream.
  wire x_in_enable_controller;

  // Coordinate sample requests and responses on the X stream.
  wire x_out_enable_controller;

  // Qualify incoming samples on the R stream.
  wire r_in_i_enable_controller;
  wire r_in_k_enable_controller;

  // Coordinate sample requests and responses on the R stream.
  wire r_out_i_enable_controller;
  wire r_out_k_enable_controller;

  // Qualify incoming samples on the H stream.
  wire h_in_enable_controller;

  // Coordinate sample requests and responses on the W stream.
  wire w_out_l_enable_controller;
  wire w_out_x_enable_controller;

  // Coordinate sample requests and responses on the K stream.
  wire k_out_i_enable_controller;
  wire k_out_l_enable_controller;
  wire k_out_k_enable_controller;

  // Coordinate sample requests and responses on the U stream.
  wire u_out_l_enable_controller;
  wire u_out_p_enable_controller;

  // Coordinate sample requests and responses on the B stream.
  wire b_out_enable_controller;

  // Coordinate sample requests and responses on the H stream.
  wire h_out_enable_controller;

  // Active dimensions and sample words for the test operands.
  wire [DATA_SIZE-1:0] size_x_in_controller;
  wire [DATA_SIZE-1:0] size_w_in_controller;
  wire [DATA_SIZE-1:0] size_l_in_controller;
  wire [DATA_SIZE-1:0] size_r_in_controller;

  // Input samples driven by the stimulus source.
  wire [DATA_SIZE-1:0] w_in_controller;
  wire [DATA_SIZE-1:0] k_in_controller;
  wire [DATA_SIZE-1:0] u_in_controller;
  wire [DATA_SIZE-1:0] b_in_controller;

  // Input samples driven by the stimulus source.
  wire [DATA_SIZE-1:0] x_in_controller;
  wire [DATA_SIZE-1:0] r_in_controller;
  wire [DATA_SIZE-1:0] h_in_controller;

  // Response samples returned to the test fixture.
  wire [DATA_SIZE-1:0] w_out_controller;
  wire [DATA_SIZE-1:0] k_out_controller;
  wire [DATA_SIZE-1:0] u_out_controller;
  wire [DATA_SIZE-1:0] b_out_controller;

  // Response samples returned to the test fixture.
  wire [DATA_SIZE-1:0] h_out_controller;

  //////////////////////////////////////////////////////////////////////////////
  // Body
  //////////////////////////////////////////////////////////////////////////////

  // STIMULUS
  // Generate trainer pnn test vectors and coordinate their transfer.
  accelerator_trainer_pnn_stimulus #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_trainer_pnn_stimulus (
    // GLOBAL
    .clk(clk),
    .rst(rst),

    // CONTROL
    .accelerator_trainer_linear_start(start_controller),
    .accelerator_trainer_linear_ready(ready_controller),

    .accelerator_trainer_linear_w_in_l_enable(w_in_l_enable_controller),
    .accelerator_trainer_linear_w_in_x_enable(w_in_x_enable_controller),

    .accelerator_trainer_linear_k_in_i_enable(k_in_i_enable_controller),
    .accelerator_trainer_linear_k_in_l_enable(k_in_l_enable_controller),
    .accelerator_trainer_linear_k_in_k_enable(k_in_k_enable_controller),

    .accelerator_trainer_linear_u_in_l_enable(u_in_l_enable_controller),
    .accelerator_trainer_linear_u_in_p_enable(u_in_p_enable_controller),

    .accelerator_trainer_linear_b_in_enable(b_in_enable_controller),

    .accelerator_trainer_linear_x_in_enable(x_in_enable_controller),

    .accelerator_trainer_linear_x_out_enable(x_out_enable_controller),

    .accelerator_trainer_linear_r_in_i_enable(r_in_i_enable_controller),
    .accelerator_trainer_linear_r_in_k_enable(r_in_k_enable_controller),

    .accelerator_trainer_linear_r_out_i_enable(r_out_i_enable_controller),
    .accelerator_trainer_linear_r_out_k_enable(r_out_k_enable_controller),

    .accelerator_trainer_linear_h_in_enable(h_in_enable_controller),

    .accelerator_trainer_linear_w_out_l_enable(w_out_l_enable_controller),
    .accelerator_trainer_linear_w_out_x_enable(w_out_x_enable_controller),

    .accelerator_trainer_linear_k_out_i_enable(k_out_i_enable_controller),
    .accelerator_trainer_linear_k_out_l_enable(k_out_l_enable_controller),
    .accelerator_trainer_linear_k_out_k_enable(k_out_k_enable_controller),

    .accelerator_trainer_linear_u_out_l_enable(u_out_l_enable_controller),
    .accelerator_trainer_linear_u_out_p_enable(u_out_p_enable_controller),

    .accelerator_trainer_linear_b_out_enable(b_out_enable_controller),

    .accelerator_trainer_linear_h_out_enable(h_out_enable_controller),

    // DATA
    .accelerator_trainer_linear_size_x_in(size_x_in_controller),
    .accelerator_trainer_linear_size_w_in(size_w_in_controller),
    .accelerator_trainer_linear_size_l_in(size_l_in_controller),
    .accelerator_trainer_linear_size_r_in(size_r_in_controller),

    .accelerator_trainer_linear_w_in(w_in_controller),
    .accelerator_trainer_linear_k_in(k_in_controller),
    .accelerator_trainer_linear_u_in(u_in_controller),
    .accelerator_trainer_linear_b_in(b_in_controller),

    .accelerator_trainer_linear_x_in(x_in_controller),
    .accelerator_trainer_linear_r_in(r_in_controller),
    .accelerator_trainer_linear_h_in(h_in_controller),

    .accelerator_trainer_linear_w_out(w_out_controller),
    .accelerator_trainer_linear_k_out(k_out_controller),
    .accelerator_trainer_linear_u_out(u_out_controller),
    .accelerator_trainer_linear_b_out(b_out_controller),

    .accelerator_trainer_linear_h_out(h_out_controller)
  );

  // CONTROLLER
  // Exercise the hardware controller through its stream handshakes.
  accelerator_controller #(
    .DATA_SIZE   (DATA_SIZE),
    .CONTROL_SIZE(CONTROL_SIZE)
  ) u_accelerator_controller (
    // GLOBAL
    .CLK(clk),
    .RST(rst),

    // CONTROL
    .START(start_controller),
    .READY(ready_controller),

    .W_IN_L_ENABLE(w_in_l_enable_controller),
    .W_IN_X_ENABLE(w_in_x_enable_controller),

    .K_IN_I_ENABLE(k_in_i_enable_controller),
    .K_IN_L_ENABLE(k_in_l_enable_controller),
    .K_IN_K_ENABLE(k_in_k_enable_controller),

    .U_IN_L_ENABLE(u_in_l_enable_controller),
    .U_IN_P_ENABLE(u_in_p_enable_controller),

    .B_IN_ENABLE(b_in_enable_controller),

    .X_IN_ENABLE(x_in_enable_controller),

    .X_OUT_ENABLE(x_out_enable_controller),

    .R_IN_I_ENABLE(r_in_i_enable_controller),
    .R_IN_K_ENABLE(r_in_k_enable_controller),

    .R_OUT_I_ENABLE(r_out_i_enable_controller),
    .R_OUT_K_ENABLE(r_out_k_enable_controller),

    .H_IN_ENABLE(h_in_enable_controller),

    .W_OUT_L_ENABLE(w_out_l_enable_controller),
    .W_OUT_X_ENABLE(w_out_x_enable_controller),

    .K_OUT_I_ENABLE(k_out_i_enable_controller),
    .K_OUT_L_ENABLE(k_out_l_enable_controller),
    .K_OUT_K_ENABLE(k_out_k_enable_controller),

    .U_OUT_L_ENABLE(u_out_l_enable_controller),
    .U_OUT_P_ENABLE(u_out_p_enable_controller),

    .B_OUT_ENABLE(b_out_enable_controller),

    .H_OUT_ENABLE(h_out_enable_controller),

    // DATA
    .SIZE_X_IN(size_x_in_controller),
    .SIZE_W_IN(size_w_in_controller),
    .SIZE_L_IN(size_l_in_controller),
    .SIZE_R_IN(size_r_in_controller),

    .W_IN(w_in_controller),
    .K_IN(k_in_controller),
    .U_IN(u_in_controller),
    .B_IN(b_in_controller),

    .X_IN(x_in_controller),
    .R_IN(r_in_controller),
    .H_IN(h_in_controller),

    .W_OUT(w_out_controller),
    .K_OUT(k_out_controller),
    .U_OUT(u_out_controller),
    .B_OUT(b_out_controller),

    .H_OUT(h_out_controller)
  );

endmodule
