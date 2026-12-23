library ieee;
  use ieee.std_logic_1164.all;

-- One bus request must retire exactly once before the next request.

entity ann_accelerator_mpsoc_osvvm_monitor is
  port (
    -- Synchronize requests and responses with the fixture clock.
    clk   : in    std_logic;
    rst_n : in    std_logic;
    start : in    std_logic;
    ready : in    std_logic
  );
end entity ann_accelerator_mpsoc_osvvm_monitor;

-- Check the request lifecycle independently of the response data.

architecture sim of ann_accelerator_mpsoc_osvvm_monitor is

begin

  -- Track outstanding requests across rising clock edges.
  p_monitor_requests : process (clk)

    -- Remember whether a request still needs a response.
    variable pending : boolean := false;

  begin

    if rising_edge(clk) then
      if rst_n = '0' then
        pending := false;
      elsif start = '1' then
        -- Allow only one outstanding transfer at a time.
        a_overlapping_bus_request : assert not pending report "Overlapping bus request" severity failure;
        pending := true;
      elsif ready = '1' then
        -- Require an outstanding request for each completion.
        a_unexpected_bus_response : assert pending report "Unexpected bus response" severity failure;
        pending := false;
      end if;
    end if;

  end process p_monitor_requests;

end architecture sim;
