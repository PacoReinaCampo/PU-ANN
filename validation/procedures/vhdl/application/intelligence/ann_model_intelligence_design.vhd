library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.ann_model_vectors_pkg.all;

-- Pair intelligence requests with their expected data and status.
package ann_model_intelligence_data_pkg is

  -- A is the first input and the query. B and !OP form the bias and mask.
  -- A two-position frame exercises full, partial and empty masks.
  -- The external scoreboard checks the final controller word. The fixture
  -- checks both words from every unit, including completions at different times.
  constant TOLERANCE : natural := 4;

  -- Apply requests in order and compare each response against its paired sample.
  constant VECTORS : vector_array_t := ((('0', x"0000000000000000", x"0000000000000000"), (x"3FE1FD5992BC4B83", '0')), (('1', x"3FE0000000000000", x"0000000000000000"), (x"3FD444F23AA91B22", '0')), (('0', x"3FF0000000000000", x"3FD0000000000000"), (x"3FE10B7DBD92D05C", '0')), (('1', x"BFF0000000000000", x"3FE0000000000000"), (x"3FD63AA6DF94146F", '0')), (('0', x"3FE8000000000000", x"BFD0000000000000"), (x"3FE1892D9E382259", '0')), (('1', x"BFD0000000000000", x"BFE8000000000000"), (x"3FD49169158AE99F", '0')), (('0', x"C000000000000000", x"0000000000000000"), (x"3FE5DBD54DC458D0", '0')), (('1', x"4000000000000000", x"BFF0000000000000"), (x"3FCC1BEC8F10BED0", '0')), (('0', x"BFE0000000000000", x"3FC0000000000000"), (x"3FE2237EF96E4C1F", '0')), (('1', x"3FC0000000000000", x"3FF0000000000000"), (x"3FD4872E6E4CD1C9", '0')));

end package ann_model_intelligence_data_pkg;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use ieee.math_real.all;
  use ieee.float_pkg.all;
  use work.ann_model_vectors_pkg.all;

-- Adapt the intelligence interface to the shared transaction driver.

entity ann_model_intelligence_design is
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
end entity ann_model_intelligence_design;

-- Translate the vector fields into input samples for the unit under test.

architecture sim of ann_model_intelligence_design is

  -- Select the arithmetic path associated with a request.

  type unit_t is (CTRL, ENC, DEC, DOT, MASKED_DOT, HEAD, MASKED_HEAD, EMBED,
    KEY_PROJ, QUERY_PROJ, VALUE_PROJ, POS_ENC, NORM, FNN, LSTM);

  -- Store each payload separately for indexed selection.

  type words_t is array(unit_t) of word_t;

  -- Track individual status bits by index.

  type flags_t is array(unit_t) of std_logic;

  -- Keep separate counts for indexed checks.

  type counts_t is array(unit_t) of natural range 0 to 2;

  -- Indicate when the current sample can be consumed.
  signal valid        : flags_t;
  signal complete     : flags_t;
  signal done         : flags_t;
  signal value        : words_t;
  signal received     : counts_t;
  signal beat         : natural range 0 to 8 := 8;
  signal launch       : std_logic;
  signal core_reset_n : std_logic;
  signal send_four    : std_logic;
  signal send_pair    : std_logic;
  signal send_one     : std_logic;
  signal mask_bias    : word_t;
  signal w_data       : word_t;
  signal d_data       : word_t;
  signal k_data       : word_t;
  signal u_data       : word_t;
  signal v_data       : word_t;
  signal b_data       : word_t;
  signal x_data       : word_t;
  signal r_data       : word_t;
  signal rho_data     : word_t;
  signal xi_data      : word_t;
  signal h_data       : word_t;

  -- Track progress while the current request is active.
  signal active : std_logic;

  -- Evaluate the two-token equations independently of the model arithmetic.
  -- W = [[1, .5], [-.5, 1]], K = [1, -1], D = identity, RHO = [1, -1].

  impure function reference (
    -- Associate these samples with their coverage model.
    id : unit_t;
    pos : natural
  ) return real is

    -- Hold intermediate values for the reference computation.
    variable x      : real;
    variable bias   : real;
    variable first  : real;
    variable second : real;
    variable m0     : real;
    variable m1     : real;
    variable p      : real;
    variable q      : real;
    variable wx     : real;
    variable uh     : real;
    variable vx     : real;
    variable h      : real;
    variable z      : real;
    variable gate   : real;

    -- Select the requested word from the packed payload.

    function select_word (
      -- Provide the pair of words to be checked.
      left_word : real;
      right_word : real
    ) return real is
    begin

      if pos = 0 then return left_word; else return right_word; end if;

    end function;

  begin

    x      := to_real(to_float(a, 11, 52));
    first  := to_real(to_float(b, 11, 52));
    second := to_real(to_float(mask_bias, 11, 52));
    p      := 1.0 / (1.0 + exp(-2.0 * x));
    q      := 1.0 - p;
    m0     := p;
    m1     := q;

    if first = 0.0 then m0 := 0.0; m1 := 1.0; end if;

    if op = '1' then
      m1 := 0.0;
      if first /= 0.0 then m0 := 1.0; end if;
    end if;

    bias := select_word(first, second);
    wx   := select_word(x - 0.125, -0.5 * x - 0.25);
    uh   := select_word(-0.5, 0.25);
    vx   := select_word(0.5, -0.25);
    h    := select_word(0.25, -0.5);
    z    := wx + uh + vx;

    case id is

      when CTRL => return 1.0 / (1.0 + exp(-(z + bias + select_word(p, -q))));

      when ENC => return tanh(z + bias + select_word(p, -q));

      when DEC => return 1.0 / (1.0 + exp(-(z + select_word(m0, -m1))));

      when DOT => return select_word(p, q);

      when MASKED_DOT => return select_word(m0, m1);

      when HEAD => return select_word(p + 0.5 * q, q - 0.5 * p);

      when MASKED_HEAD => return select_word(m0 + 0.5 * m1, m1 - 0.5 * m0);

      when EMBED => return wx + bias;

      when KEY_PROJ => return wx;

      when QUERY_PROJ => return uh;

      when VALUE_PROJ => return vx;

      when POS_ENC => return h + bias;

      when NORM => return bias + 0.375 / sqrt(0.375 * 0.375 + 1.0e-5);

      when FNN | LSTM =>

        -- Standard FNN and one LSTM step with a cleared cell and shared weights.
        z    := z + bias + select_word(x + 1.0, -x - 1.0);
        gate := 1.0 / (1.0 + exp(-z));

        if id = FNN then return gate; end if;

        return gate * tanh(gate * tanh(z));

    end case;

  end function;

begin

  core_reset_n <= rst_n and not start;
  mask_bias    <= x"3FF0000000000000" when op = '0' else x"0000000000000000";

  -- Allow one idle cycle between samples. Stop driving each stream at its own length.
  send_four <= '1' when beat < 8 and beat mod 2 = 0 else '0';
  send_pair <= '1' when beat < 4 and beat mod 2 = 0 else '0';
  send_one  <= '1' when beat = 0 else '0';
  w_data    <= x"3FF0000000000000" when beat = 0 else
               x"3FE0000000000000" when beat = 2 else
               x"BFE0000000000000" when beat = 4 else
               x"3FF0000000000000";
  d_data    <= x"3FF0000000000000" when beat = 0 else
               x"0000000000000000" when beat = 2 else
               x"0000000000000000" when beat = 4 else
               x"3FF0000000000000";
  k_data    <= x"3FF0000000000000" when beat = 0 else
               x"BFF0000000000000";
  u_data    <= x"0000000000000000" when beat = 0 else
               x"3FF0000000000000" when beat = 2 else
               x"3FF0000000000000" when beat = 4 else
               x"0000000000000000";
  v_data    <= x"3FE0000000000000" when beat = 0 else
               x"0000000000000000" when beat = 2 else
               x"0000000000000000" when beat = 4 else
               x"3FD0000000000000";
  b_data    <= b when beat = 0 else
               mask_bias;
  x_data    <= a when beat = 0 else
               x"BFD0000000000000";
  r_data    <= a;
  rho_data  <= x"3FF0000000000000" when beat = 0 else
               x"BFF0000000000000";
  xi_data   <= x"3FF0000000000000" when beat = 0 else
               x"BFF0000000000000";
  h_data    <= x"3FD0000000000000" when beat = 0 else
               x"BFE0000000000000";

  -- Reset the cell before each frame and collect exactly two samples per unit.
  p_collect : process (clk)
  begin

    if rising_edge(clk) then
      launch <= rst_n and start;
      ready  <= '0';
      if rst_n = '0' or start = '1' then
        beat     <= 8;
        active   <= rst_n and start;
        done     <= (others => '0');
        received <= (others => 0);
        result   <= (others => '0');
        flag     <= '0';
      else
        if launch = '1' then beat <= 0;
        elsif beat < 8 then beat <= beat + 1; end if;

        for i in unit_t loop

          -- Require resolved ANN control signals before sampling data.
          a_unknown_ann_handshake_at : assert not is_x(valid(i)) and not is_x(complete(i))
            report "Unknown ANN handshake at " & unit_t'image(i) severity failure;
          if valid(i) = '1' then
            -- Compare the current ANN output with its expected value.
            a_invalid_ann_output_at : assert
              done(i) = '0' and received(i) < 2 and not is_x(value(i)) and value(i)(62 downto 52) /= "11111111111"
              report "Invalid ANN output at " & unit_t'image(i) severity failure;
            -- Bound the error after converting the sample back to real.
            a_abs_to_real_to_float_value : assert
              abs(to_real(to_float(value(i), 11, 52)) - reference(i, received(i))) <= 1.0e-12
              report unit_t'image(i) & " word " & integer'image(received(i)) & " got " & to_hstring(value(i)) &
                     " expected " & real'image(reference(i, received(i))) severity failure;
            if i = CTRL then result <= value(i); end if;
            received(i)             <= received(i) + 1;
          end if;
          if complete(i) = '1' then
            -- Require the expected number of elements per ANN frame.
            a_incorrect_ann_frame_length_at : assert done(i) = '0' and received(i) + boolean'pos(valid(i) = '1') = 2
              report "Incorrect ANN frame length at " & unit_t'image(i) severity failure;
            done(i) <= '1';
          end if;

        end loop;

        if done = (done'range => '1') and active = '1' then
          ready  <= '1';
          active <= '0';
        end if;
      end if;
    end if;

  end process p_collect;

  -- Connect the controller path to its stimulus and response signals.
  u_controller_dut : entity work.model_controller
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(CTRL),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(CTRL),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(CTRL)
    );

  -- Connect the encoder path to its stimulus and response signals.
  u_encoder_dut : entity work.model_encoder
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(ENC),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(ENC),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(ENC)
    );

  -- Connect the decoder path to its stimulus and response signals.
  u_decoder_dut : entity work.model_decoder
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(DEC),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(DEC),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(DEC)
    );

  -- Connect the scaled dot product attention path to its stimulus and response signals.
  u_scaled_dot_product_attention_dut : entity work.model_scaled_dot_product_attention
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(DOT),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(DOT),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(DOT)
    );

  -- Connect the masked scaled dot product attention path to its stimulus and response signals.
  u_masked_scaled_dot_product_attention_dut : entity work.model_masked_scaled_dot_product_attention
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(MASKED_DOT),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(MASKED_DOT),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(MASKED_DOT)
    );

  -- Connect the multi head attention path to its stimulus and response signals.
  u_multi_head_attention_dut : entity work.model_multi_head_attention
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(HEAD),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(HEAD),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(HEAD)
    );

  -- Connect the masked multi head attention path to its stimulus and response signals.
  u_masked_multi_head_attention_dut : entity work.model_masked_multi_head_attention
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(MASKED_HEAD),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(MASKED_HEAD),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(MASKED_HEAD)
    );

  -- Connect the inputs vector path to its stimulus and response signals.
  u_inputs_vector_dut : entity work.model_inputs_vector
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(EMBED),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(EMBED),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(EMBED)
    );

  -- Connect the keys vector path to its stimulus and response signals.
  u_keys_vector_dut : entity work.model_keys_vector
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(KEY_PROJ),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(KEY_PROJ),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(KEY_PROJ)
    );

  -- Connect the queries vector path to its stimulus and response signals.
  u_queries_vector_dut : entity work.model_queries_vector
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(QUERY_PROJ),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(QUERY_PROJ),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(QUERY_PROJ)
    );

  -- Connect the values vector path to its stimulus and response signals.
  u_values_vector_dut : entity work.model_values_vector
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(VALUE_PROJ),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(VALUE_PROJ),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(VALUE_PROJ)
    );

  -- Connect the positional encoding path to its stimulus and response signals.
  u_positional_encoding_dut : entity work.model_positional_encoding
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(POS_ENC),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(POS_ENC),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(POS_ENC)
    );

  -- Connect the layer norm path to its stimulus and response signals.
  u_layer_norm_dut : entity work.model_layer_norm
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(NORM),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(NORM),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(NORM)
    );

  -- Connect the FNN path to its stimulus and response signals.
  u_fnn_dut : entity work.model_fnn
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(FNN),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(FNN),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(FNN)
    );

  -- Connect the LSTM path to its stimulus and response signals.
  u_lstm_dut : entity work.model_lstm
    port map (
      clk              => clk,
      rst              => core_reset_n,
      start            => launch,
      ready            => complete(LSTM),
      w_in_l_enable    => send_four,
      w_in_x_enable    => send_four,
      w_out_l_enable   => open,
      w_out_x_enable   => open,
      k_in_i_enable    => send_pair,
      k_in_l_enable    => send_pair,
      k_in_k_enable    => send_pair,
      k_out_i_enable   => open,
      k_out_l_enable   => open,
      k_out_k_enable   => open,
      d_in_i_enable    => send_four,
      d_in_l_enable    => send_four,
      d_in_m_enable    => send_four,
      d_out_i_enable   => open,
      d_out_l_enable   => open,
      d_out_m_enable   => open,
      u_in_l_enable    => send_four,
      u_in_p_enable    => send_four,
      u_out_l_enable   => open,
      u_out_p_enable   => open,
      v_in_l_enable    => send_four,
      v_in_s_enable    => send_four,
      v_out_l_enable   => open,
      v_out_s_enable   => open,
      b_in_enable      => send_pair,
      b_out_enable     => open,
      x_in_enable      => send_pair,
      x_out_enable     => open,
      r_in_i_enable    => send_one,
      r_in_k_enable    => send_one,
      r_out_i_enable   => open,
      r_out_k_enable   => open,
      rho_in_i_enable  => send_pair,
      rho_in_m_enable  => send_pair,
      rho_out_i_enable => open,
      rho_out_m_enable => open,
      xi_in_enable     => send_pair,
      xi_out_enable    => open,
      h_in_enable      => send_pair,
      h_out_enable     => valid(LSTM),
      size_x_in        => x"2",
      size_w_in        => x"1",
      size_l_in        => x"2",
      size_r_in        => x"1",
      size_s_in        => x"2",
      size_m_in        => x"2",
      w_in             => w_data,
      d_in             => d_data,
      k_in             => k_data,
      u_in             => u_data,
      v_in             => v_data,
      b_in             => b_data,
      x_in             => x_data,
      r_in             => r_data,
      rho_in           => rho_data,
      xi_in            => xi_data,
      h_in             => h_data,
      w_out            => open,
      d_out            => open,
      k_out            => open,
      u_out            => open,
      v_out            => open,
      b_out            => open,
      h_out            => value(LSTM)
    );

end architecture sim;
