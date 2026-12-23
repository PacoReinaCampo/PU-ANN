-- Select the ANN controller and the standard model_fnn and model_lstm variants.
-- Compile the DUT, procedures/vhdl/library/ann_model_vectors.vhd,
-- procedures/vhdl/application/intelligence/ann_model_intelligence_design.vhd first.

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_model_vectors_pkg.all;
  use work.ann_model_intelligence_data_pkg.all;

-- Check intelligence procedures responses in vector order after releasing reset.

entity ann_model_intelligence_procedures_testbench is
end entity ann_model_intelligence_procedures_testbench;

-- Drive requests in vector order and compare the completed transactions.

architecture sim of ann_model_intelligence_procedures_testbench is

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

  -- Connect the transaction driver to the design under test.
  u_fixture : entity work.ann_model_intelligence_design
    port map (clk, rst_n, start, request.op, request.a, request.b, ready, actual.result, actual.flag);

  -- Apply the test sequence and sample the response for comparison.
  p_stimulus : process

    -- Submit one indexed request and check its response.

    procedure run_vector (
      -- Index into the ordered table of stimulus and expected samples.
      i : natural
    ) is
    begin

      transact(clk, start, ready, request, VECTORS(i).request);
      check_sample(i, VECTORS(i).expected, actual, TOLERANCE);

    end procedure;

  begin

    for cycle in 1 to 3 loop

      wait until falling_edge(clk);

    end loop;

    -- Reject a completion while reset is asserted.
    a_ready_during_reset : assert ready = '0' report "READY during reset" severity failure;
    rst_n <= '1';
    wait until falling_edge(clk);

    for i in VECTORS'range loop

      run_vector(i);
      retire(clk, ready);

    end loop;

    report "PASS ann_model_intelligence_procedures " & integer'image(VECTORS'length) & " vectors";
    finished <= true;
    wait;

  end process p_stimulus;

end architecture sim;
