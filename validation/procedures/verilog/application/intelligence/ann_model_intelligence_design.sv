`timescale 1ns / 1ps

// Pair intelligence requests with their expected data and status.
package ann_model_intelligence_data_pkg;
  import ann_model_vectors_pkg::*;
  // A is the first input and the query. B and !OP form the bias and mask.
  // A two-position frame exercises full, partial and empty masks.
  // The external scoreboard checks the final controller word. The fixture
  // checks both words from every unit, including completions at different times.
  localparam int COUNT = 10;
  localparam int TOLERANCE = 4;

  // Select the request and expected response by transaction index.
  function automatic vector_t get_vector(  /* Test vector number. */ input int index);
    case (index)
      0:       return {1'b0, 64'h0000000000000000, 64'h0000000000000000, 64'h3fe1fd5992bc4b83, 1'b0};
      1:       return {1'b1, 64'h3fe0000000000000, 64'h0000000000000000, 64'h3fd444f23aa91b22, 1'b0};
      2:       return {1'b0, 64'h3ff0000000000000, 64'h3fd0000000000000, 64'h3fe10b7dbd92d05c, 1'b0};
      3:       return {1'b1, 64'hbff0000000000000, 64'h3fe0000000000000, 64'h3fd63aa6df94146f, 1'b0};
      4:       return {1'b0, 64'h3fe8000000000000, 64'hbfd0000000000000, 64'h3fe1892d9e382259, 1'b0};
      5:       return {1'b1, 64'hbfd0000000000000, 64'hbfe8000000000000, 64'h3fd49169158ae99f, 1'b0};
      6:       return {1'b0, 64'hc000000000000000, 64'h0000000000000000, 64'h3fe5dbd54dc458d0, 1'b0};
      7:       return {1'b1, 64'h4000000000000000, 64'hbff0000000000000, 64'h3fcc1bec8f10bed0, 1'b0};
      8:       return {1'b0, 64'hbfe0000000000000, 64'h3fc0000000000000, 64'h3fe2237ef96e4c1f, 1'b0};
      9:       return {1'b1, 64'h3fc0000000000000, 64'h3ff0000000000000, 64'h3fd4872e6e4cd1c9, 1'b0};
      default: $fatal(1, "Invalid intelligence vector %0d", index);
    endcase
  endfunction
endpackage

// Adapt the intelligence interface to the shared transaction driver.
module ann_model_intelligence_design (
  // Clocked request and completion interface for the test driver.
  input  logic        clk,
  input  logic        rst_n,
  input  logic        start,
  input  logic        op,
  input  logic [63:0] a,
  input  logic [63:0] b,
  output logic        ready,
  output logic [63:0] result,
  output logic        flag
);

  // Assign a stable result index to each independently checked unit.
  localparam int UNITS = 15;
  localparam int CTRL = 0;
  localparam int ENC = 1;
  localparam int DEC = 2;
  localparam int DOT = 3;
  localparam int MASKED_DOT = 4;
  localparam int HEAD = 5;
  localparam int MASKED_HEAD = 6;
  localparam int EMBED = 7;
  localparam int KEY_PROJ = 8;
  localparam int QUERY_PROJ = 9;
  localparam int VALUE_PROJ = 10;
  localparam int POS_ENC = 11;
  localparam int NORM = 12;
  localparam int FNN = 13;
  localparam int LSTM = 14;

  // Transfer qualification and response tracking.
  wire  [UNITS-1:0] valid;
  wire  [UNITS-1:0] complete;
  wire  [     63:0] value                                     [0:UNITS-1];
  // Track per-unit completion and sample counts.
  bit   [UNITS-1:0] done;
  int               received                                  [0:UNITS-1];
  bit               active;
  int               beat;
  logic             launch;
  // Reset the core between input frames.
  wire              core_reset_n = rst_n && !start;
  wire  [     63:0] mask_bias = op ? 0 : 64'h3ff0000000000000;

  // Allow one idle cycle between samples. Stop driving each stream at its own length.
  wire        send_four = beat < 8 && !beat[0];
  wire        send_pair = beat < 4 && !beat[0];
  wire        send_one = beat == 0;
  wire [63:0] w_data;
  assign w_data = beat == 0 ? 64'h3ff0000000000000 :
    beat == 2 ? 64'h3fe0000000000000 : beat == 4 ? 64'hbfe0000000000000 : 64'h3ff0000000000000;
  // Input operand words for this transaction.
  wire [63:0] d_data;
  assign d_data = beat == 0 ? 64'h3ff0000000000000 :
    beat == 2 ? 64'h0000000000000000 : beat == 4 ? 64'h0000000000000000 : 64'h3ff0000000000000;
  // Input operand words for this transaction.
  wire [63:0] k_data = beat == 0 ? 64'h3ff0000000000000 : 64'hbff0000000000000;
  wire [63:0] u_data;
  assign u_data = beat == 0 ? 64'h0000000000000000 :
    beat == 2 ? 64'h3ff0000000000000 : beat == 4 ? 64'h3ff0000000000000 : 64'h0000000000000000;
  // Input operand words for this transaction.
  wire [63:0] v_data;
  assign v_data = beat == 0 ? 64'h3fe0000000000000 :
    beat == 2 ? 64'h0000000000000000 : beat == 4 ? 64'h0000000000000000 : 64'h3fd0000000000000;
  // Input operand words for this transaction.
  wire [63:0] b_data = beat == 0 ? b : mask_bias;
  wire [63:0] x_data = beat == 0 ? a : 64'hbfd0000000000000;
  wire [63:0] r_data = a;
  wire [63:0] rho_data = beat == 0 ? 64'h3ff0000000000000 : 64'hbff0000000000000;
  wire [63:0] xi_data = beat == 0 ? 64'h3ff0000000000000 : 64'hbff0000000000000;
  wire [63:0] h_data = beat == 0 ? 64'h3fd0000000000000 : 64'hbfe0000000000000;

  // Evaluate the two-token equations independently of the model arithmetic.
  // W = [[1, .5], [-.5, 1]], K = [1, -1], D = identity, RHO = [1, -1].
  function automatic real reference(input int id,  // Reference operation selector.
                                    input int pos);
    // Working values used to calculate the expected result.
    real x;
    real bias;
    real first;
    real second;
    real m0;
    real m1;
    real p;
    real q;
    real wx;
    real uh;
    real vx;
    real h;
    real z;
    real gate;
    x      = $bitstoreal(a);
    first  = $bitstoreal(b);
    second = op ? 0.0 : 1.0;
    p      = 1.0 / (1.0 + $exp(-2.0 * x));
    q      = 1.0 - p;
    m0     = first == 0.0 ? 0.0 : (op ? 1.0 : p);
    m1     = op ? 0.0 : (first == 0.0 ? 1.0 : q);
    bias   = pos == 0 ? first : second;
    wx     = pos == 0 ? x - 0.125 : -0.5 * x - 0.25;
    uh     = pos == 0 ? -0.5 : 0.25;
    vx     = pos == 0 ? 0.5 : -0.25;
    h      = pos == 0 ? 0.25 : -0.5;
    z      = wx + uh + vx;
    case (id)
      CTRL:        return 1.0 / (1.0 + $exp(-(z + bias + (pos == 0 ? p : -q))));
      ENC:         return $tanh(z + bias + (pos == 0 ? p : -q));
      DEC:         return 1.0 / (1.0 + $exp(-(z + (pos == 0 ? m0 : -m1))));
      DOT:         return pos == 0 ? p : q;
      MASKED_DOT:  return pos == 0 ? m0 : m1;
      HEAD:        return pos == 0 ? p + 0.5 * q : q - 0.5 * p;
      MASKED_HEAD: return pos == 0 ? m0 + 0.5 * m1 : m1 - 0.5 * m0;
      EMBED:       return wx + bias;
      KEY_PROJ:    return wx;
      QUERY_PROJ:  return uh;
      VALUE_PROJ:  return vx;
      POS_ENC:     return h + bias;
      NORM:        return bias + 0.375 / $sqrt(0.375 * 0.375 + 1.0e-5);
      default: begin
        // Standard FNN and one LSTM step with a cleared cell and shared weights.
        z    = z + bias + (pos == 0 ? x + 1.0 : -x - 1.0);
        gate = 1.0 / (1.0 + $exp(-z));
        if (id == FNN) return gate;
        return gate * $tanh(gate * $tanh(z));
      end
    endcase
  endfunction

  // Compute absolute error for the tolerance check.
  function automatic real magnitude(  /* Signed difference. */ input real delta);
    return delta < 0.0 ? -delta : delta;
  endfunction

  // Reset the cell before each frame and collect exactly two samples per unit.
  always @(posedge clk) begin : p_collect_inference
    launch <= rst_n && start;
    ready  <= 0;
    if (!rst_n || start) begin
      beat   <= 8;
      active <= rst_n && start;
      done   <= 0;
      result <= 0;
      flag   <= 0;
      for (int i = 0; i < UNITS; i++) received[i] <= 0;
    end else begin
      if (launch) beat <= 0;
      else if (beat < 8) beat <= beat + 1;
      for (int i = 0; i < UNITS; i++) begin
        if ($isunknown(valid[i]) || $isunknown(complete[i])) $fatal(1, "Unknown ANN handshake at unit %0d", i);
        if (valid[i]) begin
          if (done[i] || received[i] >= 2 || $isunknown(value[i]) || &value[i][62:52])
            $fatal(1, "Invalid ANN output at unit %0d", i);
          if (magnitude($bitstoreal(value[i]) - reference(i, received[i])) > 1.0e-12)
            $fatal(1, "Unit %0d word %0d got %h expected %f", i, received[i], value[i], reference(i, received[i]));
          if (i == CTRL) result <= value[i];
          received[i] <= received[i] + 1;
        end
        if (complete[i]) begin
          if (done[i] || received[i] + valid[i] != 2) $fatal(1, "Incorrect ANN frame length at unit %0d", i);
          done[i] <= 1;
        end
      end
      if (&done && active) begin
        ready  <= 1;
        active <= 0;
      end
    end
  end

  // Connect the controller unit to the shared stimulus and result checks.
  model_controller u_controller_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[CTRL]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[CTRL]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[CTRL])
  );

  // Connect the encoder unit to the shared stimulus and result checks.
  model_encoder u_encoder_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[ENC]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[ENC]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[ENC])
  );

  // Connect the decoder unit to the shared stimulus and result checks.
  model_decoder u_decoder_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[DEC]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[DEC]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[DEC])
  );

  // Connect the scaled dot product attention unit to the shared stimulus and result checks.
  model_scaled_dot_product_attention u_scaled_dot_product_attention_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[DOT]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[DOT]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[DOT])
  );

  // Connect the masked scaled dot product attention unit to the shared stimulus and result checks.
  model_masked_scaled_dot_product_attention u_masked_scaled_dot_product_attention_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[MASKED_DOT]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[MASKED_DOT]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[MASKED_DOT])
  );

  // Connect the multi head attention unit to the shared stimulus and result checks.
  model_multi_head_attention u_multi_head_attention_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[HEAD]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[HEAD]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[HEAD])
  );

  // Connect the masked multi head attention unit to the shared stimulus and result checks.
  model_masked_multi_head_attention u_masked_multi_head_attention_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[MASKED_HEAD]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[MASKED_HEAD]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[MASKED_HEAD])
  );

  // Connect the inputs vector unit to the shared stimulus and result checks.
  model_inputs_vector u_inputs_vector_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[EMBED]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[EMBED]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[EMBED])
  );

  // Connect the keys vector unit to the shared stimulus and result checks.
  model_keys_vector u_keys_vector_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[KEY_PROJ]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[KEY_PROJ]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[KEY_PROJ])
  );

  // Connect the queries vector unit to the shared stimulus and result checks.
  model_queries_vector u_queries_vector_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[QUERY_PROJ]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[QUERY_PROJ]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[QUERY_PROJ])
  );

  // Connect the values vector unit to the shared stimulus and result checks.
  model_values_vector u_values_vector_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[VALUE_PROJ]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[VALUE_PROJ]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[VALUE_PROJ])
  );

  // Connect the positional encoding unit to the shared stimulus and result checks.
  model_positional_encoding u_positional_encoding_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[POS_ENC]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[POS_ENC]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[POS_ENC])
  );

  // Connect the layer norm unit to the shared stimulus and result checks.
  model_layer_norm u_layer_norm_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[NORM]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[NORM]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[NORM])
  );

  // Connect the FNN unit to the shared stimulus and result checks.
  model_fnn u_fnn_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[FNN]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[FNN]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[FNN])
  );

  // Connect the LSTM unit to the shared stimulus and result checks.
  model_lstm u_lstm_dut (
    .CLK             (clk),
    .RST             (core_reset_n),
    .START           (launch),
    .READY           (complete[LSTM]),
    .W_IN_L_ENABLE   (send_four),
    .W_IN_X_ENABLE   (send_four),
    .W_OUT_L_ENABLE  (),
    .W_OUT_X_ENABLE  (),
    .K_IN_I_ENABLE   (send_pair),
    .K_IN_L_ENABLE   (send_pair),
    .K_IN_K_ENABLE   (send_pair),
    .K_OUT_I_ENABLE  (),
    .K_OUT_L_ENABLE  (),
    .K_OUT_K_ENABLE  (),
    .D_IN_I_ENABLE   (send_four),
    .D_IN_L_ENABLE   (send_four),
    .D_IN_M_ENABLE   (send_four),
    .D_OUT_I_ENABLE  (),
    .D_OUT_L_ENABLE  (),
    .D_OUT_M_ENABLE  (),
    .U_IN_L_ENABLE   (send_four),
    .U_IN_P_ENABLE   (send_four),
    .U_OUT_L_ENABLE  (),
    .U_OUT_P_ENABLE  (),
    .V_IN_L_ENABLE   (send_four),
    .V_IN_S_ENABLE   (send_four),
    .V_OUT_L_ENABLE  (),
    .V_OUT_S_ENABLE  (),
    .B_IN_ENABLE     (send_pair),
    .B_OUT_ENABLE    (),
    .X_IN_ENABLE     (send_pair),
    .X_OUT_ENABLE    (),
    .R_IN_I_ENABLE   (send_one),
    .R_IN_K_ENABLE   (send_one),
    .R_OUT_I_ENABLE  (),
    .R_OUT_K_ENABLE  (),
    .RHO_IN_I_ENABLE (send_pair),
    .RHO_IN_M_ENABLE (send_pair),
    .RHO_OUT_I_ENABLE(),
    .RHO_OUT_M_ENABLE(),
    .XI_IN_ENABLE    (send_pair),
    .XI_OUT_ENABLE   (),
    .H_IN_ENABLE     (send_pair),
    .H_OUT_ENABLE    (valid[LSTM]),
    .SIZE_X_IN       (4'd2),
    .SIZE_W_IN       (4'd1),
    .SIZE_L_IN       (4'd2),
    .SIZE_R_IN       (4'd1),
    .SIZE_S_IN       (4'd2),
    .SIZE_M_IN       (4'd2),
    .W_IN            (w_data),
    .D_IN            (d_data),
    .K_IN            (k_data),
    .U_IN            (u_data),
    .V_IN            (v_data),
    .B_IN            (b_data),
    .X_IN            (x_data),
    .R_IN            (r_data),
    .RHO_IN          (rho_data),
    .XI_IN           (xi_data),
    .H_IN            (h_data),
    .W_OUT           (),
    .D_OUT           (),
    .K_OUT           (),
    .U_OUT           (),
    .V_OUT           (),
    .B_OUT           (),
    .H_OUT           (value[LSTM])
  );
endmodule
