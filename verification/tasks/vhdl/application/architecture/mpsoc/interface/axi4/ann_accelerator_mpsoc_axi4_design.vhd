library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_accelerator_vectors_pkg.all;
  use work.ann_accelerator_mpsoc_steps_pkg.all;

-- Pair MPSoC AXI4 requests with their expected data and status.
package ann_accelerator_mpsoc_axi4_data_pkg is

  -- A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16.
  -- A[35:32] overrides WSTRB. Bits 36, 37 and 38 select W before AW, two beats and WRAP.
  constant TOLERANCE : natural := 0;

  -- Exercise the register map before the shared ANN and multi-bank transactions.
  constant REG_OPS : vector_array_t := ((('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000000", x"0000000000000013"), (x"0000000000000000", '0')), (('1', x"0000000000000004", x"0000000000000017"), (x"0000000000000000", '0')), (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000013", '0')), (('0', x"0000000000000004", x"0000000000000000"), (x"0000000000000017", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000002A", '0')), (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('0', x"0000000000000020", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000030", x"0000000000001357"), (x"0000000000000000", '0')), (('1', x"0000000000000034", x"0000000000002468"), (x"0000000000000000", '0')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')), (('0', x"0000000000000034", x"0000000000000000"), (x"0000000000002468", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000007FF", '0')), (('1', x"0000000000000018", x"00000000000007FF"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')), (('1', x"0000000000000018", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"0000000000000008", x"0000000000000000"), (x"0000000000000000", '1')), (('1', x"0000000000000010", x"000000000000007B"), (x"0000000000000000", '1')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '1')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '1')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000007FF", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000001111", '0')), (('1', x"0000000000000070", x"0000000011223344"), (x"0000000000000000", '0')), (('1', x"0000000000000074", x"0000000055667788"), (x"0000000000000000", '0')), (('1', x"0000000500000070", x"00000000DEADBEEF"), (x"0000000000000000", '0')), (('1', x"0000000000000071", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000070", x"0000000000000000"), (x"0000000011AD33EF", '0')), (('0', x"0000000000000074", x"0000000000000000"), (x"0000000055667788", '0')), (('1', x"0000003000000070", x"8877665544332211"), (x"0000000000000000", '0')), (('0', x"0000002000000070", x"0000000000000000"), (x"8877665544332211", '0')), (('0', x"0000006000000070", x"0000000000000000"), (x"0000000000000000", '1')), (('1', x"0000004000000070", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000070", x"0000000000000000"), (x"0000000044332211", '0')), (('0', x"0000000000000074", x"0000000000000000"), (x"0000000088776655", '0')), (('1', x"0000000000000088", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"0000000000000088", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')));

  -- Apply requests in array order with their expected responses.
  constant VECTORS : vector_array_t := REG_OPS & ann_steps(false) & arch_steps(false);

end package ann_accelerator_mpsoc_axi4_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Adapt the MPSoC AXI4 interface to the shared transaction driver.

entity ann_accelerator_mpsoc_axi4_design is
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
end entity ann_accelerator_mpsoc_axi4_design;

-- Translate each test vector into a bus transfer and capture its response.

architecture sim of ann_accelerator_mpsoc_axi4_design is

  -- Track the transfer phase across clock edges.

  type phase_t is (STATE_IDLE, STATE_SEND_AW, STATE_SEND_W, STATE_SEND_AR, STATE_STALL_RSP, STATE_ACCEPT_RSP);

  -- Track bus responses and transfer progress across clock edges.
  signal awready    : std_logic;
  signal wready     : std_logic;
  signal bid        : std_logic_vector(3 downto 0);
  signal bresp      : std_logic_vector(1 downto 0);
  signal bvalid     : std_logic;
  signal arready    : std_logic;
  signal rid        : std_logic_vector(3 downto 0);
  signal rdata      : std_logic_vector(31 downto 0);
  signal rresp      : std_logic_vector(1 downto 0);
  signal rlast      : std_logic;
  signal rvalid     : std_logic;
  signal irq        : std_logic;
  signal launch     : std_logic;
  signal phase      : phase_t := STATE_IDLE;
  signal aw         : std_logic;
  signal ar         : std_logic;
  signal wd         : std_logic;
  signal accept_b   : std_logic;
  signal accept_r   : std_logic;
  signal second     : std_logic;
  signal last       : std_logic;
  signal data_first : std_logic;
  signal two_beats  : std_logic;
  signal burst      : std_logic_vector(1 downto 0);
  signal lanes      : std_logic_vector(3 downto 0);
  signal payload    : std_logic_vector(31 downto 0);
  signal response   : std_logic_vector(38 downto 0);
  signal held       : std_logic_vector(38 downto 0);

begin

  -- Observe the settled response while reset is asserted.
  p_check_reset : process (clk)
  begin

    if falling_edge(clk) and rst_n = '0' then
      -- Check the AXI4 outputs before releasing reset.
      a_axi4_reset_state_failed : assert bvalid = '0' and rvalid = '0' and irq = '0'
        report "AXI4 reset state failed" severity failure;
    end if;

  end process p_check_reset;

  -- Qualify the launch request with the interrupt condition.
  u_command : entity work.ann_accelerator_launch
    port map (clk, rst_n, start, a(63), irq, launch);

  lanes      <= x"F" when a(35 downto 32) = x"0" else a(35 downto 32);
  data_first <= a(36);
  two_beats  <= a(37);
  burst      <= "10" when a(38) = '1' else "01";
  last       <= not two_beats or second;
  payload    <= b(63 downto 32) when second = '1' else b(31 downto 0);
  response   <= bid & bresp & '0' & x"00000000" when op = '1' else rid & rresp & rlast & rdata;
  aw         <= '1' when phase = STATE_SEND_AW else '0';
  ar         <= '1' when phase = STATE_SEND_AR else '0';
  wd         <= '1' when phase = STATE_SEND_W else '0';
  accept_b   <= op when phase = STATE_ACCEPT_RSP else '0';
  accept_r   <= not op when phase = STATE_ACCEPT_RSP else '0';

  -- Drive accelerator MPSOC AXI4 from the test fixture and observe its outputs.
  u_dut : entity work.accelerator_mpsoc_axi4
    port map (
      aclk     => clk,
      aresetn  => rst_n,
      awid     => x"5",
      awaddr   => a(31 downto 0),
      awlen    => "0000000" & two_beats,
      awsize   => "010",
      awburst  => burst,
      awlock   => '0',
      awcache  => "0000",
      awprot   => "000",
      awqos    => "0000",
      awregion => "0000",
      awvalid  => aw,
      awready  => awready,
      wdata    => payload,
      wstrb    => lanes,
      wlast    => last,
      wvalid   => wd,
      wready   => wready,
      bid      => bid,
      bresp    => bresp,
      bvalid   => bvalid,
      bready   => accept_b,
      arid     => x"7",
      araddr   => a(31 downto 0),
      arlen    => "0000000" & two_beats,
      arsize   => "010",
      arburst  => burst,
      arlock   => '0',
      arcache  => "0000",
      arprot   => "000",
      arqos    => "0000",
      arregion => "0000",
      arvalid  => ar,
      arready  => arready,
      rid      => rid,
      rdata    => rdata,
      rresp    => rresp,
      rlast    => rlast,
      rvalid   => rvalid,
      rready   => accept_r,
      irq      => irq
    );

  -- Advance the bus transaction and capture its terminal response.
  p_transfer : process (clk)
  begin

    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' then
        phase  <= STATE_IDLE;
        second <= '0';
        result <= (others => '0');
        flag   <= '0';
      else
        if ready = '1' and op = '0' and a(31 downto 0) = x"0000000C" then
          -- Compare the interrupt with the reported completion state.
          a_irq_disagrees_with_done : assert
            irq = (result(0) or a(62)) report "IRQ disagrees with DONE" severity failure;
        end if;

        case phase is

          when STATE_IDLE =>

            if launch = '1' then
              second <= '0';
              result <= (others => '0');
              flag   <= '0';
              if op = '0' then
                phase <= STATE_SEND_AR;
              elsif data_first = '1' then
                phase <= STATE_SEND_W;
              else
                phase <= STATE_SEND_AW;
              end if;
            end if;

          when STATE_SEND_AW =>

            if awready = '1' then
              if data_first = '0' then
                phase <= STATE_SEND_W;
              elsif two_beats = '1' then
                second <= '1';
                phase  <= STATE_SEND_W;
              else
                phase <= STATE_STALL_RSP;
              end if;
            end if;

          when STATE_SEND_W =>

            if wready = '1' then
              if data_first = '1' and second = '0' then
                phase <= STATE_SEND_AW;
              elsif last = '0' then
                second <= '1';
              else
                phase <= STATE_STALL_RSP;
              end if;
            end if;

          when STATE_SEND_AR =>

            if arready = '1' then
              phase <= STATE_STALL_RSP;
            end if;

          when STATE_STALL_RSP =>

            if (op = '1' and bvalid = '1') or (op = '0' and rvalid = '1') then
              held  <= response;
              phase <= STATE_ACCEPT_RSP;
            end if;

          when STATE_ACCEPT_RSP =>

            -- Keep response fields stable until the stalled transfer is accepted.
            a_unstable_axi_response_under_backpressure : assert
              response = held report "Unstable AXI response under backpressure" severity failure;
            if op = '1' then
              -- Match the AXI write response to the issued transaction.
              a_invalid_axi_write_response : assert bvalid = '1' and bid = x"5" and bresp(0) = '0'
                report "Invalid AXI write response" severity failure;
              flag <= bresp(1);
            else
              -- Validate the AXI read response for the outstanding address.
              a_invalid_axi_read_response : assert rvalid = '1' and rid = x"7" and rresp(0) = '0' and rlast = last
                report "Invalid AXI read response" severity failure;
              -- Check burst status against the expected AXI error response.
              a_unexpected_axi_burst_error : assert
                second = '0' or flag = rresp(1) report "Unexpected AXI burst error" severity failure;
              flag <= rresp(1);
              if second = '1' then
                result(63 downto 32) <= rdata;
              else
                result(31 downto 0) <= rdata;
              end if;
            end if;
            if op = '1' or last = '1' then
              ready <= '1';
              phase <= STATE_IDLE;
            else
              second <= '1';
              phase  <= STATE_STALL_RSP;
            end if;

        end case;

      end if;
    end if;

  end process p_transfer;

end architecture sim;
