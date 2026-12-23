library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_accelerator_vectors_pkg.all;
  use work.ann_accelerator_mpsoc_steps_pkg.all;

-- Pair MPSoC APB4 requests with their expected data and status.
package ann_accelerator_mpsoc_apb4_data_pkg is

  -- A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16.
  -- A[35:32] overrides the full byte enables when nonzero.
  constant TOLERANCE : natural := 0;

  -- Exercise the register map before the shared ANN and multi-bank transactions.
  constant REG_OPS : vector_array_t := ((('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000000", x"0000000000000013"), (x"0000000000000000", '0')), (('1', x"0000000000000004", x"0000000000000017"), (x"0000000000000000", '0')), (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000013", '0')), (('0', x"0000000000000004", x"0000000000000000"), (x"0000000000000017", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000002A", '0')), (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('0', x"0000000000000020", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000030", x"0000000000001357"), (x"0000000000000000", '0')), (('1', x"0000000000000034", x"0000000000002468"), (x"0000000000000000", '0')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')), (('0', x"0000000000000034", x"0000000000000000"), (x"0000000000002468", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000007FF", '0')), (('1', x"0000000000000018", x"00000000000007FF"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')), (('1', x"0000000000000018", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"0000000000000008", x"0000000000000000"), (x"0000000000000000", '1')), (('1', x"0000000000000010", x"000000000000007B"), (x"0000000000000000", '1')), (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')), (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')), (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '1')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '1')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000007FF", '0')), (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')), (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '0')), (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000001111", '0')), (('1', x"0000000000000070", x"0000000011223344"), (x"0000000000000000", '0')), (('1', x"0000000000000074", x"0000000055667788"), (x"0000000000000000", '0')), (('1', x"0000000500000070", x"00000000DEADBEEF"), (x"0000000000000000", '0')), (('1', x"0000000000000071", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000070", x"0000000000000000"), (x"0000000011AD33EF", '0')), (('0', x"0000000000000074", x"0000000000000000"), (x"0000000055667788", '0')), (('1', x"0000000000000088", x"0000000000000001"), (x"0000000000000000", '1')), (('0', x"0000000000000088", x"0000000000000000"), (x"0000000000000000", '1')), (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')));

  -- Apply requests in array order with their expected responses.
  constant VECTORS : vector_array_t := REG_OPS & ann_steps(false) & arch_steps(false);

end package ann_accelerator_mpsoc_apb4_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Adapt the MPSoC APB4 interface to the shared transaction driver.

entity ann_accelerator_mpsoc_apb4_design is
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
end entity ann_accelerator_mpsoc_apb4_design;

-- Translate each test vector into a bus transfer and capture its response.

architecture sim of ann_accelerator_mpsoc_apb4_design is

  -- Track bus responses and transfer progress across clock edges.
  signal prdata  : std_logic_vector(31 downto 0);
  signal pready  : std_logic;
  signal pslverr : std_logic;
  signal irq     : std_logic;
  signal launch  : std_logic;
  signal phase   : natural range 0 to 4 := 0;
  signal sel     : std_logic;
  signal enable  : std_logic;
  signal strobes : std_logic_vector(3 downto 0);
  signal lanes   : std_logic_vector(3 downto 0);

begin

  -- Observe the settled response while reset is asserted.
  p_check_reset : process (clk)
  begin

    if falling_edge(clk) and rst_n = '0' then
      -- Check the APB4 outputs before releasing reset.
      a_apb4_reset_state_failed : assert pready = '0' and pslverr = '0' and irq = '0'
        report "APB4 reset state failed" severity failure;
    end if;

  end process p_check_reset;

  -- Qualify the launch request with the interrupt condition.
  u_command : entity work.ann_accelerator_launch
    port map (clk, rst_n, start, a(63), irq, launch);

  strobes <= lanes when op = '1' else x"0";
  lanes   <= x"F" when a(35 downto 32) = x"0" else a(35 downto 32);
  sel     <= '1' when phase /= 0 else '0';
  enable  <= '1' when phase = 2 else '0';

  -- Drive accelerator MPSOC APB4 from the test fixture and observe its outputs.
  u_dut : entity work.accelerator_mpsoc_apb4
    port map (
      pclk    => clk,
      presetn => rst_n,
      psel    => sel,
      penable => enable,
      paddr   => a(31 downto 0),
      pwrite  => op,
      pprot   => "000",
      pwdata  => b(31 downto 0),
      pstrb   => strobes,
      prdata  => prdata,
      pready  => pready,
      pslverr => pslverr,
      irq     => irq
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
        -- Restrict the error indication to the APB access phase.
        a_pslverr_outside_access_phase : assert
          enable = '1' or pslverr = '0' report "PSLVERR outside access phase" severity failure;
        if launch = '1' then
          phase <= 1;
        elsif phase = 1 then
          phase <= 2;
        elsif enable = '1' and pready = '1' then
          if op = '1' then
            result <= (others => '0');
          else
            result <= std_logic_vector(resize(unsigned(prdata), 64));
          end if;
          flag  <= pslverr;
          ready <= '1';
          phase <= 0;
        end if;
      end if;
    end if;

  end process p_transfer;

end architecture sim;
