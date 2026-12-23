library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_accelerator_vectors_pkg.all;

-- Pair math requests with their expected data and status.
package ann_accelerator_math_data_pkg is

  -- RTL series for cosh(x), sum of x^(2k)/(2k)! for k = 0..4. Allow two ULPs for rounding.
  -- OP=1 selects the odd series for sinh(x) through x^9/9!.
  constant TOLERANCE : natural := 2;

  -- Apply requests in order and compare each response against its paired sample.
  constant VECTORS : vector_array_t := ((('0', x"0000000000000000", x"0000000000000000"), (x"3FF0000000000000", '0')), (('0', x"3FF0000000000000", x"0000000000000000"), (x"3FF8B07507507508", '0')), (('0', x"3FE0000000000000", x"0000000000000000"), (x"3FF20AC186186186", '0')), (('0', x"BFF0000000000000", x"0000000000000000"), (x"3FF8B07507507508", '0')), (('0', x"4000000000000000", x"0000000000000000"), (x"400E186186186186", '0')), (('0', x"C000000000000000", x"0000000000000000"), (x"400E186186186186", '0')), (('0', x"3FD0000000000000", x"0000000000000000"), (x"3FF080AB05CA5CA6", '0')), (('0', x"BFD0000000000000", x"0000000000000000"), (x"3FF080AB05CA5CA6", '0')), (('0', x"3FF8000000000000", x"0000000000000000"), (x"4002D1B3A83A83A8", '0')), (('0', x"BFF8000000000000", x"0000000000000000"), (x"4002D1B3A83A83A8", '0')), (('1', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"3FF0000000000000", x"0000000000000000"), (x"3FF2CD9FBD8A1185", '0')), (('1', x"3FE0000000000000", x"0000000000000000"), (x"3FE0ACD00FE48C82", '0')), (('1', x"BFF0000000000000", x"0000000000000000"), (x"BFF2CD9FBD8A1185", '0')), (('1', x"4000000000000000", x"0000000000000000"), (x"400D03B3C9757AE5", '0')), (('1', x"C000000000000000", x"0000000000000000"), (x"C00D03B3C9757AE5", '0')), (('1', x"3FD0000000000000", x"0000000000000000"), (x"3FD02ACCD9D08096", '0')), (('1', x"BFD0000000000000", x"0000000000000000"), (x"BFD02ACCD9D08096", '0')), (('1', x"3FF8000000000000", x"0000000000000000"), (x"400108C283A83A84", '0')), (('1', x"BFF8000000000000", x"0000000000000000"), (x"C00108C283A83A84", '0')));

end package ann_accelerator_math_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Adapt the math interface to the shared transaction driver.

entity ann_accelerator_math_design is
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
end entity ann_accelerator_math_design;

-- Translate the vector fields into input samples for the unit under test.

architecture sim of ann_accelerator_math_design is

  -- Observe completion of the hyperbolic cosine path.
  signal cosh_ready  : std_logic;
  signal sinh_ready  : std_logic;
  signal cosh_result : std_logic_vector(63 downto 0);
  signal sinh_result : std_logic_vector(63 downto 0);

begin

  flag   <= '0';
  ready  <= sinh_ready when op = '1' else cosh_ready;
  result <= sinh_result when op = '1' else cosh_result;

  -- Compute the even terms for the series check.
  u_even_series : entity work.accelerator_scalar_cosh_function
    port map (
      clk      => clk,
      rst      => rst_n,
      start    => start and not op,
      ready    => cosh_ready,
      data_in  => a,
      data_out => cosh_result
    );

  -- Compute the odd terms for the series check.
  u_odd_series : entity work.accelerator_scalar_sinh_function
    port map (
      clk      => clk,
      rst      => rst_n,
      start    => start and op,
      ready    => sinh_ready,
      data_in  => a,
      data_out => sinh_result
    );

end architecture sim;
