library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_model_vectors_pkg.all;

-- Pair math requests with their expected data and status.
package ann_model_math_data_pkg is

  -- Binary64 references from 80-digit exp(+x) and exp(-x). OP selects cosh or sinh.
  -- IEEE math_real deviates by up to five ULPs for sinh(+/-0.25).
  constant TOLERANCE : natural := 5;

  -- Apply requests in order and compare each response against its paired sample.
  constant VECTORS : vector_array_t := ((('0', x"0000000000000000", x"0000000000000000"), (x"3FF0000000000000", '0')), (('0', x"3FF0000000000000", x"0000000000000000"), (x"3FF8B07551D9F550", '0')), (('0', x"3FE0000000000000", x"0000000000000000"), (x"3FF20AC1862AE8D0", '0')), (('0', x"BFF0000000000000", x"0000000000000000"), (x"3FF8B07551D9F550", '0')), (('0', x"4000000000000000", x"0000000000000000"), (x"400E18FA0DF2D9BC", '0')), (('0', x"C000000000000000", x"0000000000000000"), (x"400E18FA0DF2D9BC", '0')), (('0', x"3FD0000000000000", x"0000000000000000"), (x"3FF080AB05CA6146", '0')), (('0', x"BFD0000000000000", x"0000000000000000"), (x"3FF080AB05CA6146", '0')), (('0', x"3FF8000000000000", x"0000000000000000"), (x"4002D1BC21E22022", '0')), (('0', x"BFF8000000000000", x"0000000000000000"), (x"4002D1BC21E22022", '0')), (('0', x"4010000000000000", x"0000000000000000"), (x"403B4EE858DE3E80", '0')), (('0', x"C010000000000000", x"0000000000000000"), (x"403B4EE858DE3E80", '0')), (('0', x"401A000000000000", x"0000000000000000"), (x"4074C92524BD9DDC", '0')), (('0', x"C01A000000000000", x"0000000000000000"), (x"4074C92524BD9DDC", '0')), (('1', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')), (('1', x"3FF0000000000000", x"0000000000000000"), (x"3FF2CD9FC44EB982", '0')), (('1', x"3FE0000000000000", x"0000000000000000"), (x"3FE0ACD00FE63B97", '0')), (('1', x"BFF0000000000000", x"0000000000000000"), (x"BFF2CD9FC44EB982", '0')), (('1', x"4000000000000000", x"0000000000000000"), (x"400D03CF63B6E19F", '0')), (('1', x"C000000000000000", x"0000000000000000"), (x"C00D03CF63B6E19F", '0')), (('1', x"3FD0000000000000", x"0000000000000000"), (x"3FD02ACCD9D08102", '0')), (('1', x"BFD0000000000000", x"0000000000000000"), (x"BFD02ACCD9D08102", '0')), (('1', x"3FF8000000000000", x"0000000000000000"), (x"400108C3AABD6A60", '0')), (('1', x"BFF8000000000000", x"0000000000000000"), (x"C00108C3AABD6A60", '0')), (('1', x"4010000000000000", x"0000000000000000"), (x"403B4A3803703631", '0')), (('1', x"C010000000000000", x"0000000000000000"), (x"C03B4A3803703631", '0')), (('1', x"401A000000000000", x"0000000000000000"), (x"4074C91EFC453B37", '0')), (('1', x"C01A000000000000", x"0000000000000000"), (x"C074C91EFC453B37", '0')));

end package ann_model_math_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Adapt the math interface to the shared transaction driver.

entity ann_model_math_design is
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
end entity ann_model_math_design;

-- Translate the vector fields into input samples for the unit under test.

architecture sim of ann_model_math_design is

  -- Observe completion of the hyperbolic cosine path.
  signal cosh_ready  : std_logic;
  signal sinh_ready  : std_logic;
  signal cosh_result : std_logic_vector(63 downto 0);
  signal sinh_result : std_logic_vector(63 downto 0);

begin

  flag   <= '0';
  ready  <= sinh_ready when op = '1' else cosh_ready;
  result <= sinh_result when op = '1' else cosh_result;

  -- Connect the cosh path to its stimulus and response signals.
  u_cosh_dut : entity work.model_scalar_cosh_function
    port map (
      clk      => clk,
      rst      => rst_n,
      start    => start and not op,
      ready    => cosh_ready,
      data_in  => a,
      data_out => cosh_result
    );

  -- Connect the sinh path to its stimulus and response signals.
  u_sinh_dut : entity work.model_scalar_sinh_function
    port map (
      clk      => clk,
      rst      => rst_n,
      start    => start and op,
      ready    => sinh_ready,
      data_in  => a,
      data_out => sinh_result
    );

end architecture sim;
