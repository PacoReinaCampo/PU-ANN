library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_accelerator_vectors_pkg.all;
  use work.ann_accelerator_mpsoc_steps_pkg.all;

-- Pair MPSoC TL requests with their expected data and status.
package ann_accelerator_mpsoc_tl_data_pkg is

  -- A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16.
  -- A[35:32] overrides the full mask for PutPartial or Get. A[36] injects corruption.
  constant TOLERANCE : natural := 0;

  -- Exercise the register map before the shared ANN and multi-bank transactions.
  constant REG_OPS : vector_array_t := ((('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000000", x"0000000000000013"), (x"0000000000000000", '0')), (('1', x"0000000000000004", x"0000000000000017"), (x"0000000000000000", '0')), (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000013", '0')), (('0', x"0000000000000004", x"0000000000000000"), (x"0000000000000017", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000002A", '0')), (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('0', x"0000000000000020", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000030", x"0000000000001357"), (x"0000000000000000", '0')), (('1', x"0000000000000034", x"0000000000002468"), (x"0000000000000000", '0')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')), (('0', x"0000000000000034", x"0000000000000000"), (x"0000000000002468", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000007FF", '0')), (('1', x"0000000000000018", x"00000000000007FF"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')), (('1', x"0000000000000018", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"0000000000000008", x"0000000000000000"), (x"0000000000000000", '1')), (('1', x"0000000000000010", x"000000000000007B"), (x"0000000000000000", '1')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '1')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '1')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000007FF", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000001111", '0')), (('1', x"0000000000000070", x"0000000011223344"), (x"0000000000000000", '0')), (('1', x"0000000000000074", x"0000000055667788"), (x"0000000000000000", '0')), (('1', x"0000000500000070", x"00000000DEADBEEF"), (x"0000000000000000", '0')), (('1', x"0000000000000071", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000070", x"0000000000000000"), (x"0000000011AD33EF", '0')), (('0', x"0000000000000074", x"0000000000000000"), (x"0000000055667788", '0')), (('1', x"0000001000000070", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000070", x"0000000000000000"), (x"0000000011AD33EF", '0')), (('0', x"0000000300000070", x"0000000000000000"), (x"0000000000000000", '1')), (('1', x"0000000000000088", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"0000000000000088", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')));

  -- Apply requests in array order with their expected responses.
  constant VECTORS : vector_array_t := REG_OPS & ann_steps(false) & arch_steps(false);

end package ann_accelerator_mpsoc_tl_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Adapt the MPSoC TL interface to the shared transaction driver.

entity ann_accelerator_mpsoc_tl_design is
  port (
    -- Synchronize requests and responses with the fixture clock.
    clk    : in    std_logic;
    rst_n  : in    std_logic;
    start  : in    std_logic;
    op     : in    std_logic;
    a      : in    std_logic_vector(63 downto 0);
    b      : in    std_logic_vector(63 downto 0);
    ready  : out   std_logic;
    result : out   std_logic_vector(63 downto 0);
    flag   : out   std_logic
  );
end entity ann_accelerator_mpsoc_tl_design;

-- Translate each test vector into a bus transfer and capture its response.

architecture sim of ann_accelerator_mpsoc_tl_design is

  -- Track TileLink request acceptance and D channel responses.
  signal a_ready       : std_logic;
  signal d_valid       : std_logic;
  signal d_opcode      : std_logic_vector(2 downto 0);
  signal d_param       : std_logic_vector(1 downto 0);
  signal d_size        : std_logic_vector(2 downto 0);
  signal d_source      : std_logic_vector(3 downto 0);
  signal d_sink        : std_logic;
  signal d_denied      : std_logic;
  signal d_data        : std_logic_vector(31 downto 0);
  signal d_corrupt     : std_logic;
  signal irq           : std_logic;
  signal launch        : std_logic;
  signal phase         : natural range 0 to 4 := 0;
  signal request_valid : std_logic;
  signal accept        : std_logic;
  signal opcode        : std_logic_vector(2 downto 0);
  signal lanes         : std_logic_vector(3 downto 0);
  signal held          : std_logic_vector(46 downto 0);
  signal response      : std_logic_vector(46 downto 0);

begin

  -- Observe the settled response while reset is asserted.
  p_check_reset : process (clk)
  begin

    if falling_edge(clk) and rst_n = '0' then
      -- Check the TL outputs before releasing reset.
      a_tl_reset_state_failed : assert d_valid = '0' and a_ready = '0' and irq = '0'
        report "TL reset state failed" severity failure;
    end if;

  end process p_check_reset;

  -- Qualify the launch request with the interrupt condition.
  u_command : entity work.ann_accelerator_launch
    port map (clk, rst_n, start, a(63), irq, launch);

  response      <= d_opcode & d_param & d_size & d_source & d_sink & d_denied & d_data & d_corrupt;
  lanes         <= x"F" when a(35 downto 32) = x"0" else a(35 downto 32);
  request_valid <= '1' when phase = 1 else '0';
  accept        <= '1' when phase = 3 else '0';
  opcode        <= "100" when op = '0' else "000" when lanes = x"F" else "001";

  -- Drive accelerator MPSOC TL from the test fixture and observe its outputs.
  u_dut : entity work.accelerator_mpsoc_tl
    port map (
      clk       => clk,
      rst       => not rst_n,
      a_valid   => request_valid,
      a_opcode  => opcode,
      a_param   => "000",
      a_size    => "010",
      a_source  => x"3",
      a_address => a(31 downto 0),
      a_mask    => lanes,
      a_data    => b(31 downto 0),
      a_corrupt => a(36),
      a_ready   => a_ready,
      d_valid   => d_valid,
      d_opcode  => d_opcode,
      d_param   => d_param,
      d_size    => d_size,
      d_source  => d_source,
      d_sink    => d_sink,
      d_denied  => d_denied,
      d_data    => d_data,
      d_corrupt => d_corrupt,
      irq       => irq,
      d_ready   => accept
    );

  -- Advance the bus transaction and capture its terminal response.
  p_transfer : process (clk)
  begin

    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' then
        phase  <= 0;
        result <= (others => '0');
        flag   <= '0';
      else
        if ready = '1' and op = '0' and a(31 downto 0) = x"0000000C" then
          -- Compare the interrupt with the reported completion state.
          a_irq_disagrees_with_done : assert
            irq = (result(0) or a(62)) report "IRQ disagrees with DONE" severity failure;
        end if;
        if launch = '1' then
          phase <= 1;
        elsif phase = 1 and a_ready = '1' then
          phase <= 2;
        elsif phase = 2 and d_valid = '1' then
          held  <= response;
          phase <= 3;
        elsif phase = 3 then
          -- Check the held D channel while acceptance is delayed.
          a_invalid_or_unstable_tilelink_d_channel : assert
            d_valid = '1' and response = held and d_param = "00" and d_sink = '0'
            report "Invalid or unstable TileLink D channel" severity failure;
          -- Validate the TileLink response to the current request.
          a_invalid_tilelink_response : assert
            d_source = x"3" and d_opcode = ("00" & not op) and d_size = "010" and d_corrupt = (d_denied and not op)
            report "Invalid TileLink response" severity failure;
          flag   <= d_denied;
          result <= x"00000000" & d_data;
          ready  <= '1';
          phase  <= 0;
        end if;
      end if;
    end if;

  end process p_transfer;

end architecture sim;
