// Route valid transfers to output A up to ADDR_DIV and to B above it. Reset is sampled low.
module switch #(
  // Address, data and alignment settings for the memory model.
  parameter ADDR_WIDTH = 8,
  parameter DATA_WIDTH = 16,
  parameter ADDR_DIV   = 8'h3F
) (
  // Clocked request and completion interface for the test driver.
  input clk,
  input rstn,
  input vld,

  // Address and transaction metadata for the bus access.
  input [ADDR_WIDTH-1:0] addr,
  input [DATA_WIDTH-1:0] data,

  // Address and data for the first access port.
  output reg [ADDR_WIDTH-1:0] addr_a,
  output reg [DATA_WIDTH-1:0] data_a,

  // Address and data for the second access port.
  output reg [ADDR_WIDTH-1:0] addr_b,
  output reg [DATA_WIDTH-1:0] data_b
);

  // Select the output port for the current transaction.
  always @(posedge clk) begin : p_route_transfer
    if (!rstn) begin
      addr_a <= 0;
      data_a <= 0;
      addr_b <= 0;
      data_b <= 0;
    end else begin
      if (vld) begin
        if (addr >= 0 & addr <= ADDR_DIV) begin
          addr_a <= addr;
          data_a <= data;
          addr_b <= 0;
          data_b <= 0;
        end else begin
          addr_a <= 0;
          data_a <= 0;
          addr_b <= addr;
          data_b <= data;
        end
      end
    end
  end
endmodule
