library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_accelerator_vectors.all;
use work.ann_accelerator_pu_steps.all;

package ann_accelerator_pu_wb_data is
  -- A, B, command (start / subtract), done, result at byte offsets 0, 4, 8, 12, 16.
  -- A[35:32] overrides the full byte enables when nonzero.
  constant tolerance : natural := 0;
  constant vectors : vector_array_t := vector_array_t'(
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('1', x"0000000000000000", x"0000000000000013"), (x"0000000000000000", '0')),
    (('1', x"0000000000000004", x"0000000000000017"), (x"0000000000000000", '0')),
    (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000013", '0')),
    (('0', x"0000000000000004", x"0000000000000000"), (x"0000000000000017", '0')),
    (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')),
    (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000002A", '0')),
    (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')),
    (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')),
    (('0', x"0000000000000020", x"0000000000000000"), (x"0000000000000000", '1')),
    (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')),
    (('1', x"0000000000000030", x"0000000000001357"), (x"0000000000000000", '0')),
    (('1', x"0000000000000034", x"0000000000002468"), (x"0000000000000000", '0')),
    (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0')),
    (('0', x"0000000000000034", x"0000000000000000"), (x"0000000000002468", '0')),
    (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')),
    (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000007FF", '0')),
    (('1', x"0000000000000018", x"00000000000007FF"), (x"0000000000000000", '0')),
    (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')),
    (('1', x"0000000000000018", x"0000000000000001"), (x"0000000000000000", '1')),
    (('0', x"0000000000000008", x"0000000000000000"), (x"0000000000000000", '1')),
    (('1', x"0000000000000010", x"000000000000007B"), (x"0000000000000000", '1')),
    (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000FFFC", '0')),
    -- A[36] schedules an acknowledgement on the ALU completion edge.
    (('1', x"0000001000000008", x"0000000000000001"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')),
    (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')),
    (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '1')),
    (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '1')),
    (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000222222", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000002", '0')),
    (('0', x"000000000000001C", x"0000000000000000"), (x"00000000000007FF", '0')),
    (('1', x"0000000000000008", x"0000000000000010"), (x"0000000000000000", '0')),
    (('0', x"000000000000001C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
    (('1', x"0000000000000014", x"0000000000001111"), (x"0000000000000000", '0')),
    (('0', x"0000000000000014", x"0000000000000000"), (x"0000000000001111", '0')),
    (('1', x"0000000000000070", x"0000000011223344"), (x"0000000000000000", '0')),
    (('1', x"0000000000000074", x"0000000055667788"), (x"0000000000000000", '0')),
    (('1', x"0000000500000070", x"00000000DEADBEEF"), (x"0000000000000000", '0')),
    (('1', x"0000000000000071", x"0000000000000000"), (x"0000000000000000", '1')),
    (('0', x"0000000000000070", x"0000000000000000"), (x"0000000011AD33EF", '0')),
    (('0', x"0000000000000074", x"0000000000000000"), (x"0000000055667788", '0')),
    (('1', x"0000000000000088", x"0000000000000001"), (x"0000000000000000", '1')),
    (('0', x"0000000000000088", x"0000000000000000"), (x"0000000000000000", '1')),
    (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000001357", '0'))
  ) & ann_steps(false) & arch_steps(false);
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ann_accelerator_pu_wb_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ann_accelerator_pu_wb_design is
  signal dat_o : std_logic_vector(31 downto 0);
  signal ack_o : std_logic;
  signal err_o : std_logic;
  signal irq, launch : std_logic;
  signal phase : natural range 0 to 4 := 0;
  signal active : std_logic;
  signal write_data : std_logic_vector(31 downto 0);
  signal lanes : std_logic_vector(3 downto 0);
begin
  -- Observe the settled response while reset is asserted.
  check_reset : process(clk)
  begin
    if falling_edge(clk) and rst_n = '0' then
      assert ack_o = '0' and err_o = '0' and irq = '0'
        report "WB reset state failed" severity failure;
    end if;
  end process;

  command : entity work.ann_accelerator_launch
    port map (clk, rst_n, start, a(63), irq, launch);
  lanes <= x"F" when a(35 downto 32) = x"0" else a(35 downto 32);
  active <= '1' when phase = 1 or phase = 4 else '0';
  write_data <= x"00000008" when phase = 4 else b(31 downto 0);

  dut : entity work.accelerator_pu_wb
    port map (
      clk_i => clk,
      rst_i => not rst_n,
      adr_i => a(31 downto 0),
      dat_i => write_data,
      sel_i => lanes,
      we_i => op,
      cyc_i => active,
      stb_i => active,
      dat_o => dat_o,
      ack_o => ack_o,
      err_o => err_o,
      irq => irq
      );

  transfer : process(clk)
  begin
    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' then
        phase <= 0;
        result <= (others => '0');
        flag <= '0';
      else
        if ready = '1' and op = '0' and a(31 downto 0) = x"0000000C" then
          assert irq = result(0) report "IRQ disagrees with DONE" severity failure;
        end if;
        assert (ack_o = '0' and err_o = '0') or (active = '1' and (ack_o xor err_o) = '1')
          report "Invalid Wishbone termination" severity failure;
        if launch = '1' then
          phase <= 1;
        elsif phase = 1 and ack_o = '1' and a(36) = '1' then
          phase <= 2;
        elsif phase = 2 or phase = 3 then
          phase <= phase + 1;
        elsif ack_o = '1' or err_o = '1' then
          if op = '1' then
            result <= (others => '0');
          else
            result <= std_logic_vector(resize(unsigned(dat_o), 64));
          end if;
          flag <= err_o;
          ready <= '1';
          phase <= 0;
        end if;
      end if;
    end if;
  end process;
end architecture;
