library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_model_vectors.all;

package ann_model_arithmetic_data is
  -- Unsigned carry / borrow, including wraparound at 64 bits.
  constant tolerance : natural := 0;
  constant vectors : vector_array_t := (
    (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')),
    (('0', x"0000000000000013", x"0000000000000017"), (x"000000000000002A", '0')),
    (('1', x"0000000000000017", x"0000000000000013"), (x"0000000000000004", '0')),
    (('1', x"0000000000000000", x"0000000000000001"), (x"FFFFFFFFFFFFFFFF", '1')),
    (('0', x"FFFFFFFFFFFFFFFF", x"0000000000000001"), (x"0000000000000000", '1')),
    (('0', x"7FFFFFFFFFFFFFFF", x"0000000000000001"), (x"8000000000000000", '0')),
    (('1', x"FFFFFFFFFFFFFFFF", x"FFFFFFFFFFFFFFFF"), (x"0000000000000000", '0')),
    (('0', x"FFFFFFFFFFFFFFFF", x"FFFFFFFFFFFFFFFF"), (x"FFFFFFFFFFFFFFFE", '1')),
    (('1', x"8000000000000000", x"0000000000000001"), (x"7FFFFFFFFFFFFFFF", '0')),
    (('1', x"0000000000000000", x"FFFFFFFFFFFFFFFF"), (x"0000000000000001", '1')),
    (('0', x"AAAAAAAAAAAAAAAA", x"5555555555555555"), (x"FFFFFFFFFFFFFFFF", '0')),
    (('0', x"8000000000000000", x"8000000000000000"), (x"0000000000000000", '1')),
    (('1', x"8000000000000000", x"FFFFFFFFFFFFFFFF"), (x"8000000000000001", '1')),
    (('0', x"7FFFFFFFFFFFFFFF", x"7FFFFFFFFFFFFFFF"), (x"FFFFFFFFFFFFFFFE", '0')),
    (('1', x"12345678ABCDEF01", x"DA00001A00000031"), (x"3834565EABCDEED0", '1'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ann_model_arithmetic_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ann_model_arithmetic_design is
  -- Check the signed 128-bit product alongside the unsigned carry or borrow.
  signal add_ready, mul_ready, added : std_logic;
  signal high_word, low_word : std_logic_vector(63 downto 0);
  signal product : signed(127 downto 0);
begin
  product <= signed(a) * signed(b);
  adder : entity work.model_scalar_integer_adder
    port map (CLK => clk, RST => rst_n, START => start, READY => add_ready, OPERATION => op,
              DATA_A_IN => a, DATA_B_IN => b, DATA_OUT => result, OVERFLOW_OUT => flag);
  multiplier : entity work.model_scalar_integer_multiplier
    port map (CLK => clk, RST => rst_n, START => start, READY => mul_ready,
              DATA_A_IN => a, DATA_B_IN => b, DATA_OUT => low_word, OVERFLOW_OUT => high_word);

  ready <= mul_ready;
  collect : process(clk)
  begin
    if rising_edge(clk) then
      if rst_n = '0' or start = '1' then
        added <= '0';
      else
        assert not (add_ready = '1' and added = '1') report "Duplicate adder completion" severity failure;
        if add_ready = '1' then added <= '1'; end if;
        if mul_ready = '1' then
          assert (added or add_ready) = '1' and (high_word & low_word) = std_logic_vector(product)
            report "Missing sum or invalid 128-bit product" severity failure;
        end if;
      end if;
    end if;
  end process;
end architecture;
