// Carry the address, payload and both switch responses on the same clock.
interface switch_if (
  // Start the simulation clock at the low level.
  input bit clk
);
  // Reset level for the switch test.
  logic rstn;
  logic vld;

  // Address and transaction metadata for the bus access.
  logic [ 7:0] addr;
  logic [15:0] data;

  // Address and data for the first access port.
  logic [ 7:0] addr_a;
  logic [15:0] data_a;

  // Address and data for the second access port.
  logic [ 7:0] addr_b;
  logic [15:0] data_b;
endinterface
