library ieee;
  use ieee.std_logic_1164.all;

-- Generate clock edges for the MPSoC procedures bench until the stimulus finishes.

entity ann_accelerator_mpsoc_procedures_clock is
  port (
    -- Stop the clock once the driver has consumed the test sequence.
    finished : in    boolean;
    clk      : out   std_logic := '0'
  );
end entity ann_accelerator_mpsoc_procedures_clock;

-- Gate the simulated clock with test completion and enforce a deadline.

architecture sim of ann_accelerator_mpsoc_procedures_clock is

begin

  clk <= not clk after 5 ns when not finished else '0';

  -- Fail on a clock transition beyond the test deadline.
  p_watchdog : process (clk)
  begin

    -- Bound the time available to complete all transactions.
    a_architecture_test_timed_out : assert finished or now <= 5 ms report "Architecture test timed out" severity failure;

  end process p_watchdog;

end architecture sim;
