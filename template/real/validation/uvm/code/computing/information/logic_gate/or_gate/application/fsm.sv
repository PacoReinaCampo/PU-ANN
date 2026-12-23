// Detect the serial sequence 1011. A low reset on a rising edge returns the detector to idle.
module fsm (
  // Clocked request and completion interface for the test driver.
  input  clk,
  input  rst,
  input  in,
  output out
);

  // Controller state encodings including the initial idle state.
  parameter STATE_IDLE = 0;
  parameter STATE_SEEN_1 = 1;
  parameter STATE_SEEN_10 = 2;
  parameter STATE_SEEN_101 = 3;
  parameter STATE_MATCH = 4;

  // Current and next state of the controller.
  reg [2:0] current_state;
  reg [2:0] next_state;

  assign out = current_state == STATE_MATCH ? 1 : 0;

  // Retain the current controller state between clock edges.
  always @(posedge clk) begin : p_register_state
    if (!rst) begin
      current_state <= STATE_IDLE;
    end else begin
      current_state <= next_state;
    end
  end

  // Select the next state from the active inputs.
  always @(current_state or in) begin : p_next_state
    case (current_state)
      STATE_IDLE: begin
        if (in) begin
          next_state = STATE_SEEN_1;
        end else begin
          next_state = STATE_IDLE;
        end
      end

      STATE_SEEN_1: begin
        if (in) begin
          next_state = STATE_IDLE;
        end else begin
          next_state = STATE_SEEN_10;
        end
      end

      STATE_SEEN_10: begin
        if (in) begin
          next_state = STATE_SEEN_101;
        end else begin
          next_state = STATE_IDLE;
        end
      end

      STATE_SEEN_101: begin
        if (in) begin
          next_state = STATE_MATCH;
        end else begin
          next_state = STATE_IDLE;
        end
      end

      STATE_MATCH: begin
        next_state = STATE_IDLE;
      end
    endcase
  end
endmodule
