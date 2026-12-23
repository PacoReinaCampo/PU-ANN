library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_model_vectors_pkg.all;

-- Pair algebra requests with their expected data and status.
package ann_model_algebra_data_pkg is

  -- Row-major 2 x 2 matrices, most significant 16-bit element first.
  -- OP=1 checks the running dot product for [a,1,a] and [1,b,b].
  constant TOLERANCE : natural := 0;

  -- Apply requests in order and compare each response against its paired sample.
  constant VECTORS : vector_array_t := ((('0', x"0001000200030004", x"0000000000000000"), (x"0001000300020004", '0')), (('0', x"DEADBEEF12345678", x"0000000000000000"), (x"DEAD1234BEEF5678", '0')), (('0', x"FFFF0000AAAA5555", x"0000000000000000"), (x"FFFFAAAA00005555", '0')), (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000000", '0')), (('0', x"0001000000000001", x"0000000000000000"), (x"0001000000000001", '0')), (('0', x"0000000080000000", x"0000000000000000"), (x"0000800000000000", '0')), (('0', x"0000800000000000", x"0000000000000000"), (x"0000000080000000", '0')), (('0', x"7FFF8000FFFF0000", x"0000000000000000"), (x"7FFFFFFF80000000", '0')), (('1', x"3FF0000000000000", x"3FF0000000000000"), (x"4008000000000000", '0')), (('1', x"BFF0000000000000", x"3FF0000000000000"), (x"BFF0000000000000", '0')), (('1', x"3FE0000000000000", x"3FD0000000000000"), (x"3FEC000000000000", '0')), (('1', x"BFD0000000000000", x"BFE0000000000000"), (x"BFE4000000000000", '0')), (('1', x"4000000000000000", x"BFF0000000000000"), (x"BFF0000000000000", '0')), (('1', x"3FF8000000000000", x"3FD0000000000000"), (x"4001000000000000", '0')));

end package ann_model_algebra_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use ieee.float_pkg.all;

-- Adapt the algebra interface to the shared transaction driver.

entity ann_model_algebra_design is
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
end entity ann_model_algebra_design;

-- Translate the vector fields into input samples for the unit under test.

architecture sim of ann_model_algebra_design is

  -- Track row and column requests and count returned elements.
  signal request_i  : std_logic;
  signal request_j  : std_logic;
  signal valid_i    : std_logic;
  signal valid_j    : std_logic;
  signal complete   : std_logic;
  signal data_in    : std_logic_vector(63 downto 0);
  signal data_out   : std_logic_vector(63 downto 0);
  signal sent       : natural range 0 to 4 := 0;
  signal received   : natural range 0 to 4 := 0;
  signal dot_valid  : std_logic;
  signal dot_ready  : std_logic;
  signal feed       : std_logic;
  signal dot_a      : std_logic_vector(63 downto 0);
  signal dot_b      : std_logic_vector(63 downto 0);
  signal dot_result : std_logic_vector(63 downto 0);

begin

  dot_a <= x"3FF0000000000000" when received = 1 else a;
  dot_b <= x"3FF0000000000000" when received = 0 else b;
  feed  <= op and not dot_valid;

  -- Feed the dot product path with the selected operand samples.
  u_dot : entity work.model_dot_product
    port map (
      clk              => clk,
      rst              => rst_n,
      start            => start and op,
      ready            => dot_ready,
      data_a_in_enable => feed,
      data_b_in_enable => feed,
      data_out_enable  => dot_valid,
      length_in        => x"3",
      data_a_in        => dot_a,
      data_b_in        => dot_b,
      data_out         => dot_result
    );

  -- Exercise row and column ordering through the transpose path.
  u_transpose : entity work.model_matrix_transpose
    port map (
      clk               => clk,
      rst               => rst_n,
      start             => start and not op,
      ready             => complete,
      data_in_i_enable  => request_i,
      data_in_j_enable  => request_j,
      data_i_enable     => request_i,
      data_j_enable     => request_j,
      data_out_i_enable => valid_i,
      data_out_j_enable => valid_j,
      size_i_in         => x"2",
      size_j_in         => x"2",
      data_in           => data_in,
      data_out          => data_out
    );

  flag    <= '0';
  data_in <= x"000000000000" & a(63 - 16 * (sent mod 4) downto 48 - 16 * (sent mod 4));

  -- Collect returned elements and check their stream boundaries.
  p_collect : process (clk)
  begin

    if rising_edge(clk) then
      ready <= '0';
      if rst_n = '0' or start = '1' then
        sent     <= 0;
        received <= 0;
        result   <= (others => '0');
      elsif op = '1' then
        if dot_valid = '1' then
          -- Check the element count at dot product completion.
          a_invalid_dot_product_length : assert
            (dot_ready = '1') = (received = 2) report "Invalid dot product length" severity failure;
          received <= received + 1;
          -- Check the accumulated value before accepting further terms.
          a_invalid_partial_sum : assert (received /= 0 or dot_result = a) and
                 (received /= 1 or dot_result = to_slv(to_float(a, 11, 52) + to_float(b, 11, 52)))
            report "Invalid partial sum" severity failure;
          result <= dot_result;
          ready  <= dot_ready;
        else
          -- Require a sample before completing the dot product.
          a_missing_dot_product_sample : assert dot_ready = '0' report "Missing dot product sample" severity failure;
        end if;
      else
        if request_j = '1' then
          sent <= sent + 1;
        end if;
        if valid_j = '1' then
          -- Match both the transposed value and its row position.
          a_invalid_transpose_element_or_row_boundary : assert
            unsigned(data_out(63 downto 16)) = 0 and valid_i = to_unsigned(received, 3)(0)
            report "Invalid transpose element or row boundary" severity failure;
          result   <= result(47 downto 0) & data_out(15 downto 0);
          received <= received + 1;
        end if;
        if complete = '1' then
          -- Check the number of transposed elements on completion.
          a_invalid_transpose_length : assert
            valid_j = '1' and received = 3 and sent = 4 report "Invalid transpose length" severity failure;
          ready <= '1';
        end if;
      end if;
    end if;

  end process p_collect;

end architecture sim;
