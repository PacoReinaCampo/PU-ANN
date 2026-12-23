library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Shared transactions for the procedures, types and OSVVM suites.
package ann_model_vectors_pkg is

  -- Carry operand and register encodings without numeric conversion.

  subtype word_t is std_logic_vector(63 downto 0);

  -- Keep both operands with the operation selector through dispatch.

  type request_t is record
    -- Operation selector and the two payload words.
    op : std_logic;
    a  : word_t;
    b  : word_t;
  end record;

  -- Pair the result bits with the status returned for that transaction.

  type sample_t is record
    -- The flag travels with its corresponding result.
    result : word_t;
    flag   : std_logic;
  end record;

  -- Match each request with the response used by the scoreboard.

  type vector_t is record
    -- Keep expected data alongside the stimulus for indexed comparisons.
    request  : request_t;
    expected : sample_t;
  end record;

  -- Keep vector bounds unconstrained so suites can concatenate sequences.

  type vector_array_t is array(natural range <>) of vector_t;

  -- Use a cleared request before issuing the first transaction.
  constant IDLE : request_t := ('0', (others => '0'), (others => '0'));

  -- Build the ANN register sequence for the selected access width.

  function ann_steps (
    -- Select halfword addressing for the narrower register interface.
    halfword : boolean
  ) return vector_array_t;

  -- Select the allowed response deviation for the current access.

  function bus_tolerance (
    -- Inspect the transaction fields that select the comparison tolerance.
    v : vector_t
  ) return natural;

  -- Wait for completion to clear before starting the next transfer.

  procedure retire (
    -- Synchronize requests and responses with the fixture clock.
    signal clk   : in std_logic;
    signal ready : in std_logic
  );

  -- Compare status and data with the permitted numeric tolerance.

  procedure check_sample (
    -- Associate the expected and observed samples with their vector number.
    index     : natural;
    expected  : sample_t;
    actual    : sample_t;
    tolerance : natural
  );

  -- Present a request and wait for its completion indication.

  procedure transact (
    -- Synchronize requests and responses with the fixture clock.
    signal clk     : in std_logic;
    signal start   : out std_logic;
    signal ready   : in std_logic;
    signal request : out request_t;
    -- Supply the request fields for a single transaction.
    constant STIMULUS : request_t
  );

end package ann_model_vectors_pkg;

package body ann_model_vectors_pkg is

  -- First ANN frame. Initialize all eleven binary64 input slots.
  -- D = [1, -1], RHO = 1. Equal key scores give attention weights of 1/2.
  -- Use binary64 exp(-0.5) for both logistic results.

  function write_reg (
    -- Register address, expected data and error indication.
    addr : word_t;
    data : word_t;
    error : std_logic
  ) return vector_t is
  begin

    return (('1', addr, data), (x"0000000000000000", error));

  end function;

  -- Encode a register read with its expected data and error status.

  function read_reg (
    -- Register address, expected data and error indication.
    addr : word_t;
    data : word_t;
    error : std_logic
  ) return vector_t is
  begin

    return (('0', addr, x"0000000000000000"), (data, error));

  end function;

  -- Build the ANN register sequence for the selected access width.

  function ann_steps (
    -- Select halfword addressing for the narrower register interface.
    halfword : boolean
  ) return vector_array_t is

    -- Assemble transactions and track the next register address.
    variable steps : vector_array_t(0 to 100);
    variable words : natural;
    variable stride : natural;
    variable count : natural;
    variable address : natural;
    variable data : word_t;

  begin

    if halfword then
      words  := 44;
      stride := 2;
      count  := 57;
    else
      words  := 22;
      stride := 4;
      count  := 49;
    end if;

    for i in 0 to words - 1 loop

      address := 48 + i * stride;
      data    := (others => '0');

      if halfword and (address = 16#56# or address = 16#76#) then data := x"0000000000003FF0"; end if;

      if not halfword and (address = 16#54# or address = 16#74#) then data := x"000000003FF00000"; end if;

      steps(i) := write_reg(std_logic_vector(to_unsigned(address, 64)), data, '0');

    end loop;

    if not halfword then
      -- Reject an empty shape and check that START did not change status.
      steps(words + 0) := write_reg(x"0000000000000014", x"0000000000000000", '0');
      steps(words + 1) := write_reg(x"0000000000000008", x"0000000000000005", '1');
      steps(words + 2) := read_reg(x"000000000000000C", x"0000000000000000", '0');
      -- X=W=R=S=M=1, L=2. Check both ends of the sample window.
      steps(words + 3) := write_reg(x"0000000000000014", x"0000000000111211", '0');
      steps(words + 4) := read_reg(x"0000000000000084", x"0000000000000000", '0');
      steps(words + 5) := write_reg(x"0000000000000008", x"0000000000000005", '0');
      steps(words + 6) := read_reg(x"000000000000001C", x"00000000000007FF", '0');
      -- Send W, K and D first. Other pending requests must survive a partial push.
      steps(words + 7)  := write_reg(x"0000000000000018", x"0000000000000013", '0');
      steps(words + 8)  := read_reg(x"000000000000001C", x"00000000000007FF", '0');
      steps(words + 9)  := write_reg(x"0000000000000054", x"00000000BFF00000", '0');
      steps(words + 10) := write_reg(x"0000000000000018", x"00000000000007EC", '0');
      steps(words + 11) := read_reg(x"000000000000001C", x"000000000000043F", '0');
      steps(words + 12) := write_reg(x"0000000000000018", x"000000000000043F", '0');
      steps(words + 13) := read_reg(x"000000000000001C", x"0000000000000004", '0');
      steps(words + 14) := write_reg(x"0000000000000018", x"0000000000000004", '0');
      steps(words + 15) := read_reg(x"000000000000001C", x"0000000000000004", '0');
      steps(words + 16) := write_reg(x"0000000000000018", x"0000000000000004", '0');
      steps(words + 17) := read_reg(x"000000000000001C", x"0000000000000000", '0');
      -- Bit 63 waits for IRQ. Read sigmoid(-0.5) first, then sigmoid(+0.5).
      steps(words + 18) := read_reg(x"800000000000000C", x"0000000000000005", '0');
      steps(words + 19) := read_reg(x"0000000000000024", x"0000000000000201", '0');
      steps(words + 20) := read_reg(x"0000000000000028", x"00000000565978DF", '0');
      steps(words + 21) := read_reg(x"000000000000002C", x"000000003FD829A0", '0');
      steps(words + 22) := write_reg(x"0000000000000024", x"0000000000000002", '1');
      steps(words + 23) := read_reg(x"0000000000000024", x"0000000000000201", '0');
      steps(words + 24) := write_reg(x"0000000000000024", x"0000000000000000", '0');
      steps(words + 25) := read_reg(x"0000000000000024", x"0000000000000200", '0');
      steps(words + 26) := read_reg(x"0000000000000028", x"00000000D4D34391", '0');
      steps(words + 27) := read_reg(x"000000000000002C", x"000000003FE3EB2F", '0');
      steps(words + 28) := write_reg(x"0000000000000008", x"0000000000000008", '0');
      steps(words + 29) := read_reg(x"000000000000000C", x"0000000000000000", '0');
      -- Start a fresh one-position frame. Check that the old result count is cleared.
      steps(words + 30) := write_reg(x"0000000000000014", x"0000000000111111", '0');
      steps(words + 31) := write_reg(x"0000000000000054", x"0000000000000000", '0');
      -- U = 0.5, H = 1.25, B = -0.625. The recurrent term cancels the bias.
      steps(words + 32) := write_reg(x"0000000000000044", x"000000003FE00000", '0');
      steps(words + 33) := write_reg(x"0000000000000084", x"000000003FF40000", '0');
      steps(words + 34) := write_reg(x"000000000000005C", x"00000000BFE40000", '0');
      steps(words + 35) := read_reg(x"0000000000000084", x"000000003FF40000", '0');
      steps(words + 36) := write_reg(x"0000000000000008", x"0000000000000005", '0');
      steps(words + 37) := read_reg(x"0000000000000024", x"0000000000000000", '0');
      steps(words + 38) := read_reg(x"000000000000001C", x"00000000000007FF", '0');
      steps(words + 39) := write_reg(x"0000000000000018", x"00000000000003FF", '0');
      steps(words + 40) := read_reg(x"000000000000001C", x"0000000000000400", '0');
      steps(words + 41) := read_reg(x"000000000000000C", x"0000000000000002", '0');
      steps(words + 42) := write_reg(x"0000000000000018", x"0000000000000400", '0');
      steps(words + 43) := read_reg(x"800000000000000C", x"0000000000000005", '0');
      steps(words + 44) := read_reg(x"0000000000000024", x"0000000000000100", '0');
      steps(words + 45) := read_reg(x"0000000000000028", x"0000000000000000", '0');
      steps(words + 46) := read_reg(x"000000000000002C", x"000000003FE00000", '0');
      steps(words + 47) := write_reg(x"0000000000000008", x"0000000000000008", '0');
      steps(words + 48) := read_reg(x"000000000000000C", x"0000000000000000", '0');
    else
      -- Reject an empty shape and check that START did not change status.
      steps(words + 0) := write_reg(x"0000000000000014", x"0000000000000000", '0');
      steps(words + 1) := write_reg(x"0000000000000016", x"0000000000000000", '0');
      steps(words + 2) := write_reg(x"0000000000000008", x"0000000000000005", '0');
      steps(words + 3) := read_reg(x"000000000000000C", x"0000000000000000", '0');
      -- X=W=R=S=M=1, L=2. Check both ends of the sample window.
      steps(words + 4) := write_reg(x"0000000000000014", x"0000000000001211", '0');
      steps(words + 5) := write_reg(x"0000000000000016", x"0000000000000011", '0');
      steps(words + 6) := read_reg(x"0000000000000084", x"0000000000000000", '0');
      steps(words + 7) := write_reg(x"0000000000000008", x"0000000000000005", '0');
      steps(words + 8) := read_reg(x"000000000000001C", x"00000000000007FF", '0');
      -- Send W, K and D first. Other pending requests must survive a partial push.
      steps(words + 9)  := write_reg(x"0000000000000018", x"0000000000000013", '0');
      steps(words + 10) := read_reg(x"000000000000001C", x"00000000000007FF", '0');
      steps(words + 11) := write_reg(x"0000000000000056", x"000000000000BFF0", '0');
      steps(words + 12) := write_reg(x"0000000000000018", x"00000000000007EC", '0');
      steps(words + 13) := read_reg(x"000000000000001C", x"000000000000043F", '0');
      steps(words + 14) := write_reg(x"0000000000000018", x"000000000000043F", '0');
      steps(words + 15) := read_reg(x"000000000000001C", x"0000000000000004", '0');
      steps(words + 16) := write_reg(x"0000000000000018", x"0000000000000004", '0');
      steps(words + 17) := read_reg(x"000000000000001C", x"0000000000000004", '0');
      steps(words + 18) := write_reg(x"0000000000000018", x"0000000000000004", '0');
      steps(words + 19) := read_reg(x"000000000000001C", x"0000000000000000", '0');
      -- Bit 63 waits for IRQ. Read sigmoid(-0.5) first, then sigmoid(+0.5).
      steps(words + 20) := read_reg(x"800000000000000C", x"0000000000000005", '0');
      steps(words + 21) := read_reg(x"0000000000000024", x"0000000000000201", '0');
      steps(words + 22) := read_reg(x"0000000000000028", x"00000000000078DF", '0');
      steps(words + 23) := read_reg(x"000000000000002A", x"0000000000005659", '0');
      steps(words + 24) := read_reg(x"000000000000002C", x"00000000000029A0", '0');
      steps(words + 25) := read_reg(x"000000000000002E", x"0000000000003FD8", '0');
      steps(words + 26) := write_reg(x"0000000000000024", x"0000000000000002", '0');
      steps(words + 27) := read_reg(x"0000000000000024", x"0000000000000201", '0');
      steps(words + 28) := write_reg(x"0000000000000024", x"0000000000000000", '0');
      steps(words + 29) := read_reg(x"0000000000000024", x"0000000000000200", '0');
      steps(words + 30) := read_reg(x"0000000000000028", x"0000000000004391", '0');
      steps(words + 31) := read_reg(x"000000000000002A", x"000000000000D4D3", '0');
      steps(words + 32) := read_reg(x"000000000000002C", x"000000000000EB2F", '0');
      steps(words + 33) := read_reg(x"000000000000002E", x"0000000000003FE3", '0');
      steps(words + 34) := write_reg(x"0000000000000008", x"0000000000000008", '0');
      steps(words + 35) := read_reg(x"000000000000000C", x"0000000000000000", '0');
      -- Start a fresh one-position frame. Check that the old result count is cleared.
      steps(words + 36) := write_reg(x"0000000000000014", x"0000000000001111", '0');
      steps(words + 37) := write_reg(x"0000000000000056", x"0000000000000000", '0');
      -- U = 0.5, H = 1.25, B = -0.625. The recurrent term cancels the bias.
      steps(words + 38) := write_reg(x"0000000000000046", x"0000000000003FE0", '0');
      steps(words + 39) := write_reg(x"0000000000000086", x"0000000000003FF4", '0');
      steps(words + 40) := write_reg(x"000000000000005E", x"000000000000BFE4", '0');
      steps(words + 41) := read_reg(x"0000000000000086", x"0000000000003FF4", '0');
      steps(words + 42) := write_reg(x"0000000000000008", x"0000000000000005", '0');
      steps(words + 43) := read_reg(x"0000000000000024", x"0000000000000000", '0');
      steps(words + 44) := read_reg(x"000000000000001C", x"00000000000007FF", '0');
      steps(words + 45) := write_reg(x"0000000000000018", x"00000000000003FF", '0');
      steps(words + 46) := read_reg(x"000000000000001C", x"0000000000000400", '0');
      steps(words + 47) := read_reg(x"000000000000000C", x"0000000000000002", '0');
      steps(words + 48) := write_reg(x"0000000000000018", x"0000000000000400", '0');
      steps(words + 49) := read_reg(x"800000000000000C", x"0000000000000005", '0');
      steps(words + 50) := read_reg(x"0000000000000024", x"0000000000000100", '0');
      steps(words + 51) := read_reg(x"0000000000000028", x"0000000000000000", '0');
      steps(words + 52) := read_reg(x"000000000000002A", x"0000000000000000", '0');
      steps(words + 53) := read_reg(x"000000000000002C", x"0000000000000000", '0');
      steps(words + 54) := read_reg(x"000000000000002E", x"0000000000003FE0", '0');
      steps(words + 55) := write_reg(x"0000000000000008", x"0000000000000008", '0');
      steps(words + 56) := read_reg(x"000000000000000C", x"0000000000000000", '0');
    end if;

    return steps(0 to words + count - 1);

  end function;

  -- math_real.exp can shift the last bit of sigmoid(+/-0.5). Allow one
  -- ULP only on the low result word. Exact zeros and all other words stay strict.

  function bus_tolerance (
    -- Inspect the transaction fields that select the comparison tolerance.
    v : vector_t
  ) return natural is
  begin

    if v.request.op = '0' and v.request.a = x"0000000000000028" and
       v.expected.flag = '0' and unsigned(v.expected.result) /= 0 then
      return 1;
    end if;

    return 0;

  end function;

  -- Wait for completion to clear before starting the next transfer.

  procedure retire (
    -- Synchronize requests and responses with the fixture clock.
    signal clk   : in std_logic;
    signal ready : in std_logic
  ) is
  begin

    for cycle in 1 to 4 loop

      wait until falling_edge(clk);
      -- Check that completion lasts only for the expected cycle.
      a_unexpected_or_extended_ready : assert ready = '0' report "Unexpected or extended READY" severity failure;

    end loop;

  end procedure;

  -- Compare status and data with the permitted numeric tolerance.

  procedure check_sample (
    -- Associate the expected and observed samples with their vector number.
    index     : natural;
    expected  : sample_t;
    actual    : sample_t;
    tolerance : natural
  ) is

    -- Measure the difference between observed and expected values.
    variable delta : unsigned(63 downto 0);

  begin

    -- Require resolved response data for the current vector.
    a_unknown_data_at_vector : assert
      not is_x(actual.result) report "Unknown data at vector " & integer'image(index) severity failure;

    if unsigned(actual.result) >= unsigned(expected.result) then
      delta := unsigned(actual.result) - unsigned(expected.result);
    else
      delta := unsigned(expected.result) - unsigned(actual.result);
    end if;

    -- Check the response associated with this vector.
    a_vector : assert actual.flag = expected.flag and delta <= tolerance
      report "Vector " & integer'image(index) & " got " & to_hstring(actual.result) & "/" &
             std_logic'image(actual.flag) & ", expected " & to_hstring(expected.result) & "/" &
             std_logic'image(expected.flag) severity failure;

  end procedure;

  -- Present a request and wait for its completion indication.

  procedure transact (
    -- Synchronize requests and responses with the fixture clock.
    signal clk     : in std_logic;
    signal start   : out std_logic;
    signal ready   : in std_logic;
    signal request : out request_t;
    -- Supply the request fields for a single transaction.
    constant STIMULUS : request_t
  ) is
  begin

    -- Reject a stale completion before launching another request.
    a_unexpected_ready_before_start : assert ready = '0' report "Unexpected READY before START" severity failure;
    request <= STIMULUS;
    start   <= '1';
    wait until falling_edge(clk);
    start   <= '0';

    for cycle in 0 to 1024 loop

      -- Require a known completion state at the sampling point.
      a_unknown_ready : assert not is_x(ready) report "Unknown READY" severity failure;

      if ready = '1' then
        return;
      end if;

      exit when cycle = 1024;
      wait until falling_edge(clk);

    end loop;

    -- Bound response latency for the current request.
    a_timeout_for : assert
      false report "Timeout for " & to_hstring(STIMULUS.a) & "/" & to_hstring(STIMULUS.b) severity failure;

  end procedure;

end package body ann_model_vectors_pkg;

library ieee;
  use ieee.std_logic_1164.all;

-- Wait for the interrupt before starting a marked transfer. The driver bounds the wait.

entity ann_model_launch is
  port (
    -- Synchronize requests and responses with the fixture clock.
    clk      : in    std_logic;
    rst_n    : in    std_logic;
    start    : in    std_logic;
    wait_irq : in    std_logic;
    irq      : in    std_logic;
    launch   : out   std_logic
  );
end entity ann_model_launch;

-- Defer interrupt-dependent requests until the completion indication arrives.

architecture sim of ann_model_launch is

  -- Remember whether a request still needs a response.
  signal pending : std_logic;

begin

  launch <= (start and not wait_irq) or ((pending or start) and irq);

  -- Delay the selected transaction until the interrupt is observed.
  p_wait_for_irq : process (clk)
  begin

    if rising_edge(clk) then
      if rst_n = '0' or launch = '1' then
        pending <= '0';
      elsif start = '1' and wait_irq = '1' then
        pending <= '1';
      end if;
    end if;

  end process p_wait_for_irq;

end architecture sim;
