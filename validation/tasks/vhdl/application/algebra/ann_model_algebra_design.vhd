library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_model_vectors.all;

package ann_model_algebra_data is
  -- Row-major 2 x 2 matrices, most significant 16-bit element first.
  -- OP=1 checks the running dot product for [a,1,a] and [1,b,b].
  constant tolerance : natural := 0;
  constant vectors : vector_array_t := (
    (('0', x"0001000200030004", x"0000000000000000"), (x"0001000300020004", '0')),
    (('0', x"DEADBEEF12345678", x"0000000000000000"), (x"DEAD1234BEEF5678", '0')),
    (('0', x"FFFF0000AAAA5555", x"0000000000000000"), (x"FFFFAAAA00005555", '0')),
    (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"0001000000000001", x"0000000000000000"), (x"0001000000000001", '0')),
    (('0', x"0000000080000000", x"0000000000000000"), (x"0000800000000000", '0')),
    (('0', x"0000800000000000", x"0000000000000000"), (x"0000000080000000", '0')),
    (('0', x"7FFF8000FFFF0000", x"0000000000000000"), (x"7FFFFFFF80000000", '0')),
    (('1', x"3FF0000000000000", x"3FF0000000000000"), (x"4008000000000000", '0')),
    (('1', x"BFF0000000000000", x"3FF0000000000000"), (x"BFF0000000000000", '0')),
    (('1', x"3FE0000000000000", x"3FD0000000000000"), (x"3FEC000000000000", '0')),
    (('1', x"BFD0000000000000", x"BFE0000000000000"), (x"BFE4000000000000", '0')),
    (('1', x"4000000000000000", x"BFF0000000000000"), (x"BFF0000000000000", '0')),
    (('1', x"3FF8000000000000", x"3FD0000000000000"), (x"4001000000000000", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.float_pkg.all;

entity ann_model_algebra_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ann_model_algebra_design is
  signal request_i, request_j, valid_i, valid_j, complete : std_logic;
  signal data_in, data_out : std_logic_vector(63 downto 0);
  signal sent, received : natural range 0 to 4 := 0;
  signal dot_valid, dot_ready : std_logic;
  signal feed : std_logic;
  signal dot_a, dot_b, dot_result : std_logic_vector(63 downto 0);
begin
  dot_a <= x"3FF0000000000000" when received = 1 else a;
  dot_b <= x"3FF0000000000000" when received = 0 else b;
  feed <= op and not dot_valid;
  dot : entity work.model_dot_product
    port map (CLK => clk, RST => rst_n, START => start and op, READY => dot_ready,
              DATA_A_IN_ENABLE => feed, DATA_B_IN_ENABLE => feed, DATA_OUT_ENABLE => dot_valid,
              LENGTH_IN => x"3", DATA_A_IN => dot_a, DATA_B_IN => dot_b, DATA_OUT => dot_result);

  transpose : entity work.model_matrix_transpose
    port map (CLK => clk, RST => rst_n, START => start and not op, READY => complete,
              DATA_IN_I_ENABLE => request_i, DATA_IN_J_ENABLE => request_j,
              DATA_I_ENABLE => request_i, DATA_J_ENABLE => request_j,
              DATA_OUT_I_ENABLE => valid_i, DATA_OUT_J_ENABLE => valid_j,
              SIZE_I_IN => x"2", SIZE_J_IN => x"2", DATA_IN => data_in, DATA_OUT => data_out);

  flag <= '0';
  data_in <= x"000000000000" & a(63 - 16*(sent mod 4) downto 48 - 16*(sent mod 4));

  collect : process (clk)
  begin
    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' or start = '1' then
        sent <= 0;
        received <= 0;
        result <= (others => '0');
      elsif op = '1' then
        if dot_valid = '1' then
          assert (dot_ready = '1') = (received = 2) report "Invalid dot product length" severity failure;
          received <= received + 1;
          assert (received /= 0 or dot_result = a) and
                 (received /= 1 or dot_result = to_slv(to_float(a, 11, 52) + to_float(b, 11, 52)))
            report "Invalid partial sum" severity failure;
          result <= dot_result;
          ready <= dot_ready;
        else
          assert dot_ready = '0' report "Missing dot product sample" severity failure;
        end if;
      else
        if request_j = '1' then
          sent <= sent + 1;
        end if;
        if valid_j = '1' then
          assert unsigned(data_out(63 downto 16)) = 0 and valid_i = to_unsigned(received, 3)(0)
            report "Invalid transpose element or row boundary" severity failure;
          result <= result(47 downto 0) & data_out(15 downto 0);
          received <= received + 1;
        end if;
        if complete = '1' then
          assert valid_j = '1' and received = 3 and sent = 4 report "Invalid transpose length" severity failure;
          ready <= '1';
        end if;
      end if;
    end if;
  end process;
end architecture;
