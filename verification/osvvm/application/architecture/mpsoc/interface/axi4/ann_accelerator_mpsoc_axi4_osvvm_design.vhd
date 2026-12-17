library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_accelerator_vectors.all;

-- Bind the shared procedures fixture to typed transactions.
entity ann_accelerator_mpsoc_axi4_osvvm_design is
  port (
    clk, rst_n, start : in std_logic;
    request : in request_t;
    ready : out std_logic;
    actual : out sample_t
  );
end entity;

architecture sim of ann_accelerator_mpsoc_axi4_osvvm_design is
begin
  monitor_i : entity work.ann_accelerator_mpsoc_osvvm_monitor port map (clk, rst_n, start, ready);
  fixture : entity work.ann_accelerator_mpsoc_axi4_design
    port map (clk, rst_n, start, request.op, request.a, request.b, ready, actual.result, actual.flag);
end architecture;
