library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_accelerator_vectors_pkg.all;

-- Bind the shared procedures fixture to typed transactions.

entity ann_accelerator_mpsoc_ahb4_types_design is
  port (
    -- Synchronize requests and responses with the fixture clock.
    clk     : in    std_logic;
    rst_n   : in    std_logic;
    start   : in    std_logic;
    request : in    request_t;
    ready   : out   std_logic;
    actual  : out   sample_t
  );
end entity ann_accelerator_mpsoc_ahb4_types_design;

-- Adapt the suite interface to the shared transaction fixture.

architecture sim of ann_accelerator_mpsoc_ahb4_types_design is

begin

  -- Check request and response ordering independently of payload data.
  u_monitor : entity work.ann_accelerator_mpsoc_types_monitor port map (clk, rst_n, start, ready);

  -- Connect the transaction driver to the design under test.
  u_fixture : entity work.ann_accelerator_mpsoc_ahb4_design
    port map (clk, rst_n, start, request.op, request.a, request.b, ready, actual.result, actual.flag);

end architecture sim;
