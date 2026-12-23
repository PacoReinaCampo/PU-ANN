// Advance through the UBus address and data phases and control bus ownership.
module peripheral_design (
  // Bus clock and reset signals.
  input  wire        ubus_clock,
  input  wire        ubus_reset,
  input  wire [15:0] ubus_addr,
  input  wire [ 1:0] ubus_size,
  output reg         ubus_read,
  output reg         ubus_write,
  output reg         ubus_start,
  input  wire        ubus_bip,
  input  wire [ 7:0] ubus_data_in,
  output reg  [ 7:0] ubus_data_out,
  input  wire        ubus_wait,
  input  wire        ubus_error
);

  // Current and next state of the controller.
  bit [2:0] current_state;

  // Basic arbiter, supports two masters, 0 has priority over 1

  always @(posedge ubus_clock or posedge ubus_reset) begin : p_bus_state
    if (ubus_reset) begin
      ubus_start    <= 1'b0;
      current_state <= 3'h0;
    end else begin
      case (current_state)
        0: begin  // Begin out of Reset
          ubus_start    <= 1'b1;
          current_state <= 3'h3;
        end
        3: begin  // Start state
          ubus_start    <= 1'b0;
          current_state <= 3'h1;
        end
        4: begin  // No-op state
          ubus_start    <= 1'b1;
          current_state <= 3'h3;
        end
        1: begin  // Addr state
          ubus_start    <= 1'b0;
          current_state <= 3'h2;
        end
        2: begin  // Data state
          if ((ubus_error == 1) || ((ubus_bip == 0) && (ubus_wait == 0))) begin
            ubus_start    <= 1'b1;
            current_state <= 3'h3;
          end else begin
            ubus_start    <= 1'b0;
            current_state <= 3'h2;
          end
        end
      endcase
    end
  end

  // Select the active driver of the shared data bus.
  always @(posedge ubus_clock or posedge ubus_reset) begin : p_bus_direction
    if (ubus_reset) begin
      ubus_read  <= 1'bZ;
      ubus_write <= 1'bZ;
    end else if (ubus_start) begin
      ubus_read  <= 1'b0;
      ubus_write <= 1'b0;
    end else begin
      ubus_read  <= 1'bZ;
      ubus_write <= 1'bZ;
    end
  end

endmodule
