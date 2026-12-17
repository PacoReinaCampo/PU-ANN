library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_model_vectors.all;

package ann_model_math_data is
  -- Binary64 references from 80-digit exp(+x) and exp(-x). OP selects cosh or sinh.
  -- IEEE math_real deviates by up to five ULPs for sinh(+/-0.25).
  constant tolerance : natural := 5;
  constant vectors : vector_array_t := (
    (('0', x"0000000000000000", x"0000000000000000"), (x"3FF0000000000000", '0')),
    (('0', x"3FF0000000000000", x"0000000000000000"), (x"3FF8B07551D9F550", '0')),
    (('0', x"3FE0000000000000", x"0000000000000000"), (x"3FF20AC1862AE8D0", '0')),
    (('0', x"BFF0000000000000", x"0000000000000000"), (x"3FF8B07551D9F550", '0')),
    (('0', x"4000000000000000", x"0000000000000000"), (x"400E18FA0DF2D9BC", '0')),
    (('0', x"C000000000000000", x"0000000000000000"), (x"400E18FA0DF2D9BC", '0')),
    (('0', x"3FD0000000000000", x"0000000000000000"), (x"3FF080AB05CA6146", '0')),
    (('0', x"BFD0000000000000", x"0000000000000000"), (x"3FF080AB05CA6146", '0')),
    (('0', x"3FF8000000000000", x"0000000000000000"), (x"4002D1BC21E22022", '0')),
    (('0', x"BFF8000000000000", x"0000000000000000"), (x"4002D1BC21E22022", '0')),
    (('0', x"4010000000000000", x"0000000000000000"), (x"403B4EE858DE3E80", '0')),
    (('0', x"C010000000000000", x"0000000000000000"), (x"403B4EE858DE3E80", '0')),
    (('0', x"401A000000000000", x"0000000000000000"), (x"4074C92524BD9DDC", '0')),
    (('0', x"C01A000000000000", x"0000000000000000"), (x"4074C92524BD9DDC", '0')),
    (('1', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')),
    (('1', x"3FF0000000000000", x"0000000000000000"), (x"3FF2CD9FC44EB982", '0')),
    (('1', x"3FE0000000000000", x"0000000000000000"), (x"3FE0ACD00FE63B97", '0')),
    (('1', x"BFF0000000000000", x"0000000000000000"), (x"BFF2CD9FC44EB982", '0')),
    (('1', x"4000000000000000", x"0000000000000000"), (x"400D03CF63B6E19F", '0')),
    (('1', x"C000000000000000", x"0000000000000000"), (x"C00D03CF63B6E19F", '0')),
    (('1', x"3FD0000000000000", x"0000000000000000"), (x"3FD02ACCD9D08102", '0')),
    (('1', x"BFD0000000000000", x"0000000000000000"), (x"BFD02ACCD9D08102", '0')),
    (('1', x"3FF8000000000000", x"0000000000000000"), (x"400108C3AABD6A60", '0')),
    (('1', x"BFF8000000000000", x"0000000000000000"), (x"C00108C3AABD6A60", '0')),
    (('1', x"4010000000000000", x"0000000000000000"), (x"403B4A3803703631", '0')),
    (('1', x"C010000000000000", x"0000000000000000"), (x"C03B4A3803703631", '0')),
    (('1', x"401A000000000000", x"0000000000000000"), (x"4074C91EFC453B37", '0')),
    (('1', x"C01A000000000000", x"0000000000000000"), (x"C074C91EFC453B37", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ann_model_math_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ann_model_math_design is
  signal cosh_ready, sinh_ready : std_logic;
  signal cosh_result, sinh_result : std_logic_vector(63 downto 0);
begin
  flag <= '0';
  ready <= sinh_ready when op = '1' else cosh_ready;
  result <= sinh_result when op = '1' else cosh_result;

  cosh_dut : entity work.model_scalar_cosh_function
    port map (CLK => clk, RST => rst_n, START => start and not op, READY => cosh_ready,
              DATA_IN => a, DATA_OUT => cosh_result);
  sinh_dut : entity work.model_scalar_sinh_function
    port map (CLK => clk, RST => rst_n, START => start and op, READY => sinh_ready,
              DATA_IN => a, DATA_OUT => sinh_result);
end architecture;
