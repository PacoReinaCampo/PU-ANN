-- Select the ANN controller and the standard model_fnn and model_lstm variants.
-- Compile the DUT, procedures/vhdl/library/ann_model_vectors.vhd,
-- procedures/vhdl/application/intelligence/ann_model_intelligence_design.vhd
-- and types/application/intelligence/ann_model_intelligence_types_design.vhd first.

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_model_vectors_pkg.all;
  use work.ann_model_intelligence_data_pkg.all;

-- Check intelligence types responses in vector order after releasing reset.

entity ann_model_intelligence_types_testbench is
end entity ann_model_intelligence_types_testbench;

-- Drive requests in vector order and compare the completed transactions.

architecture sim of ann_model_intelligence_types_testbench is

  -- Synchronize requests and responses with the fixture clock.
  signal clk      : std_logic := '0';
  signal rst_n    : std_logic := '0';
  signal start    : std_logic := '0';
  signal ready    : std_logic;
  signal request  : request_t := IDLE;
  signal actual   : sample_t;
  signal finished : boolean   := false;

begin

  clk <= not clk after 5 ns when not finished else '0';

  -- Route the stimulus and observed response through the suite adapter.
  u_binding : entity work.ann_model_intelligence_types_design
    port map (clk, rst_n, start, request, ready, actual);

  -- Apply the test sequence and sample the response for comparison.
  p_stimulus : process
  begin

    for cycle in 1 to 3 loop

      wait until falling_edge(clk);

    end loop;

    -- Reject a completion while reset is asserted.
    a_ready_during_reset : assert ready = '0' report "READY during reset" severity failure;
    rst_n <= '1';
    wait until falling_edge(clk);

    for i in VECTORS'range loop

      transact(clk, start, ready, request, VECTORS(i).request);
      check_sample(i, VECTORS(i).expected, actual, TOLERANCE);
      retire(clk, ready);

    end loop;

    report "PASS ann_model_intelligence_types " & integer'image(VECTORS'length) & " vectors";
    finished <= true;
    wait;

  end process p_stimulus;

end architecture sim;
