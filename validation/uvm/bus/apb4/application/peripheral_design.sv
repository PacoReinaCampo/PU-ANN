// Separate APB setup, write access and read access using a three-state controller.
module peripheral_design (
  // Clock and reset for the APB peripheral.
  input wire pclk,
  input wire presetn,

  // Address and write controls of the peripheral access.
  input  wire [15:0] paddr,
  input  wire [ 1:0] pstrb,
  input  wire        pwrite,
  output reg         pready,
  input  wire        psel,
  input  wire [ 7:0] pwdata,
  output reg  [ 7:0] prdata,
  input  wire        penable,
  output reg         pslverr
);

  // Initial address phase of the peripheral transfer.
  const logic [1:0] STATE_SETUP = 0;
  // State encoding for an enabled write.
  const logic [1:0] STATE_WRITE_ENABLE = 1;
  // State encoding for an enabled read.
  const logic [1:0] STATE_READ_ENABLE = 2;

  // RAM Memory

  logic [7:0] memory[0:255];

  // Track setup and access phases for the peripheral.
  logic [1:0] apb4_state;

  // Perform qualified memory reads and writes.
  always @(posedge pclk or negedge presetn) begin : p_access_memory
    if (presetn == 0) begin
      prdata <= 0;
      pready <= 1;

      for (int i = 0; i < 256; i++) begin
        memory[i] = 0;
      end

      apb4_state <= 0;
    end else begin
      case (apb4_state)
        STATE_SETUP: begin
          prdata <= 0;

          if (psel && !penable) begin
            if (pwrite) begin
              apb4_state <= STATE_WRITE_ENABLE;
            end else begin
              apb4_state <= STATE_READ_ENABLE;
              prdata     <= memory[paddr];
            end
          end
        end
        STATE_WRITE_ENABLE: begin
          if (psel && penable && pwrite) begin
            memory[paddr] <= pwdata;
          end
          apb4_state <= STATE_SETUP;
        end
        STATE_READ_ENABLE: begin
          apb4_state <= STATE_SETUP;
        end
      endcase
    end
  end

endmodule
