library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_accelerator_vectors.all;

package ann_accelerator_math_data is
  -- RTL series for cosh(x), sum of x^(2k)/(2k)! for k = 0..4. Allow two ULPs for rounding.
  -- OP=1 selects the odd series for sinh(x) through x^9/9!.
  constant tolerance : natural := 2;
  constant vectors : vector_array_t := (
    (('0', x"0000000000000000", x"0000000000000000"), (x"3FF0000000000000", '0')),
    (('0', x"3FF0000000000000", x"0000000000000000"), (x"3FF8B07507507508", '0')),
    (('0', x"3FE0000000000000", x"0000000000000000"), (x"3FF20AC186186186", '0')),
    (('0', x"BFF0000000000000", x"0000000000000000"), (x"3FF8B07507507508", '0')),
    (('0', x"4000000000000000", x"0000000000000000"), (x"400E186186186186", '0')),
    (('0', x"C000000000000000", x"0000000000000000"), (x"400E186186186186", '0')),
    (('0', x"3FD0000000000000", x"0000000000000000"), (x"3FF080AB05CA5CA6", '0')),
    (('0', x"BFD0000000000000", x"0000000000000000"), (x"3FF080AB05CA5CA6", '0')),
    (('0', x"3FF8000000000000", x"0000000000000000"), (x"4002D1B3A83A83A8", '0')),
    (('0', x"BFF8000000000000", x"0000000000000000"), (x"4002D1B3A83A83A8", '0')),
    (('1', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')),
    (('1', x"3FF0000000000000", x"0000000000000000"), (x"3FF2CD9FBD8A1185", '0')),
    (('1', x"3FE0000000000000", x"0000000000000000"), (x"3FE0ACD00FE48C82", '0')),
    (('1', x"BFF0000000000000", x"0000000000000000"), (x"BFF2CD9FBD8A1185", '0')),
    (('1', x"4000000000000000", x"0000000000000000"), (x"400D03B3C9757AE5", '0')),
    (('1', x"C000000000000000", x"0000000000000000"), (x"C00D03B3C9757AE5", '0')),
    (('1', x"3FD0000000000000", x"0000000000000000"), (x"3FD02ACCD9D08096", '0')),
    (('1', x"BFD0000000000000", x"0000000000000000"), (x"BFD02ACCD9D08096", '0')),
    (('1', x"3FF8000000000000", x"0000000000000000"), (x"400108C283A83A84", '0')),
    (('1', x"BFF8000000000000", x"0000000000000000"), (x"C00108C283A83A84", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ann_accelerator_math_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ann_accelerator_math_design is
  signal cosh_ready, sinh_ready : std_logic;
  signal cosh_result, sinh_result : std_logic_vector(63 downto 0);
begin
  flag <= '0';
  ready <= sinh_ready when op = '1' else cosh_ready;
  result <= sinh_result when op = '1' else cosh_result;

  even_series : entity work.accelerator_scalar_cosh_function
    port map (CLK => clk, RST => rst_n, START => start and not op, READY => cosh_ready,
              DATA_IN => a, DATA_OUT => cosh_result);
  odd_series : entity work.accelerator_scalar_sinh_function
    port map (CLK => clk, RST => rst_n, START => start and op, READY => sinh_ready,
              DATA_IN => a, DATA_OUT => sinh_result);
end architecture;
