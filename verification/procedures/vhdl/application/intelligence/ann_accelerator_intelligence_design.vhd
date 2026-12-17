library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.ann_accelerator_vectors.all;

package ann_accelerator_intelligence_data is
  -- A is the first input and the query. B and !OP form the bias and mask.
  -- A two-position frame exercises full, partial and empty masks.
  -- The external scoreboard checks the final controller word. The fixture
  -- checks both words from every unit, including completions at different times.
  constant tolerance : natural := 32;
  constant vectors : vector_array_t := (
    (('0', x"0000000000000000", x"0000000000000000"), (x"3FE1FD5992BC4B83", '0')),
    (('1', x"3FE0000000000000", x"0000000000000000"), (x"3FD444F23AA91B22", '0')),
    (('0', x"3FF0000000000000", x"3FD0000000000000"), (x"3FE10B7DBD92D05C", '0')),
    (('1', x"BFF0000000000000", x"3FE0000000000000"), (x"3FD63AA6DF94146F", '0')),
    (('0', x"3FE8000000000000", x"BFD0000000000000"), (x"3FE1892D9E382259", '0')),
    (('1', x"BFD0000000000000", x"BFE8000000000000"), (x"3FD49169158AE99F", '0')),
    (('0', x"C000000000000000", x"0000000000000000"), (x"3FE5DBD54DC458D0", '0')),
    (('1', x"4000000000000000", x"BFF0000000000000"), (x"3FCC1BEC8F10BED0", '0')),
    (('0', x"BFE0000000000000", x"3FC0000000000000"), (x"3FE2237EF96E4C1F", '0')),
    (('1', x"3FC0000000000000", x"3FF0000000000000"), (x"3FD4872E6E4CD1C9", '0'))
  );
end package;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use ieee.math_real.all;
use ieee.float_pkg.all;
use work.ann_accelerator_vectors.all;

entity ann_accelerator_intelligence_design is
  port (
    clk, rst_n, start, op : in std_logic;
    a, b : in std_logic_vector(63 downto 0);
    ready : out std_logic;
    result : out std_logic_vector(63 downto 0);
    flag : out std_logic
  );
end entity;

architecture sim of ann_accelerator_intelligence_design is

  type unit_t is (CTRL, ENC, DEC, DOT, MASKED_DOT, HEAD, MASKED_HEAD, EMBED,
                  KEY_PROJ, QUERY_PROJ, VALUE_PROJ, POS_ENC, NORM, FNN, LSTM);
  type words_t is array (unit_t) of word_t;
  type flags_t is array (unit_t) of std_logic;
  type counts_t is array (unit_t) of natural range 0 to 2;
  signal valid, complete, done : flags_t;
  signal value : words_t;
  signal received : counts_t;
  signal beat : natural range 0 to 8 := 8;
  signal launch, core_reset_n, send_four, send_pair, send_one : std_logic;
  signal mask_bias, w_data, d_data, k_data, u_data, v_data, b_data : word_t;
  signal x_data, r_data, rho_data, xi_data, h_data : word_t;

  signal active : std_logic;

  -- Evaluate the two-token equations independently of the RTL arithmetic.
  -- W = [[1, .5], [-.5, 1]], K = [1, -1], D = identity, RHO = [1, -1].
  impure function reference(id : unit_t; pos : natural) return real is
    variable x, bias, first, second, m0, m1, p, q, wx, uh, vx, h, z, gate : real;
    function select_word(left_word, right_word : real) return real is
    begin
      if pos = 0 then return left_word; else return right_word; end if;
    end function;
  begin
    x := to_real(to_float(a, 11, 52));
    first := to_real(to_float(b, 11, 52));
    second := to_real(to_float(mask_bias, 11, 52));
    p := 1.0 / (1.0 + exp(-2.0*x));
    q := 1.0 - p;
    m0 := p;
    m1 := q;
    if first = 0.0 then m0 := 0.0; m1 := 1.0; end if;
    if op = '1' then
      m1 := 0.0;
      if first /= 0.0 then m0 := 1.0; end if;
    end if;
    bias := select_word(first, second);
    wx := select_word(x - 0.125, -0.5*x - 0.25);
    uh := select_word(-0.5, 0.25);
    vx := select_word(0.5, -0.25);
    h := select_word(0.25, -0.5);
    z := wx + uh + vx;
    case id is
      when CTRL => return 1.0 / (1.0 + exp(-(z + bias + select_word(p, -q))));
      when ENC => return tanh(z + bias + select_word(p, -q));
      when DEC => return 1.0 / (1.0 + exp(-(z + select_word(m0, -m1))));
      when DOT => return select_word(p, q);
      when MASKED_DOT => return select_word(m0, m1);
      when HEAD => return select_word(p + 0.5*q, q - 0.5*p);
      when MASKED_HEAD => return select_word(m0 + 0.5*m1, m1 - 0.5*m0);
      when EMBED => return wx + bias;
      when KEY_PROJ => return wx;
      when QUERY_PROJ => return uh;
      when VALUE_PROJ => return vx;
      when POS_ENC => return h + bias;
      when NORM => return bias + 0.375 / sqrt(0.375*0.375 + 1.0e-5);
      when FNN | LSTM =>
        -- Standard FNN and one LSTM step with a cleared cell and shared weights.
        z := z + bias + select_word(x + 1.0, -x - 1.0);
        gate := 1.0 / (1.0 + exp(-z));
        if id = FNN then return gate; end if;
        return gate * tanh(gate * tanh(z));
    end case;
  end function;

begin
  core_reset_n <= rst_n and not start;
  mask_bias <= x"3FF0000000000000" when op = '0' else x"0000000000000000";

  -- Allow one idle cycle between samples. Stop driving each stream at its own length.
  send_four <= '1' when beat < 8 and beat mod 2 = 0 else '0';
  send_pair <= '1' when beat < 4 and beat mod 2 = 0 else '0';
  send_one <= '1' when beat = 0 else '0';
  w_data <= x"3FF0000000000000" when beat = 0 else
            x"3FE0000000000000" when beat = 2 else
            x"BFE0000000000000" when beat = 4 else
            x"3FF0000000000000";
  d_data <= x"3FF0000000000000" when beat = 0 else
            x"0000000000000000" when beat = 2 else
            x"0000000000000000" when beat = 4 else
            x"3FF0000000000000";
  k_data <= x"3FF0000000000000" when beat = 0 else
            x"BFF0000000000000";
  u_data <= x"0000000000000000" when beat = 0 else
            x"3FF0000000000000" when beat = 2 else
            x"3FF0000000000000" when beat = 4 else
            x"0000000000000000";
  v_data <= x"3FE0000000000000" when beat = 0 else
            x"0000000000000000" when beat = 2 else
            x"0000000000000000" when beat = 4 else
            x"3FD0000000000000";
  b_data <= b when beat = 0 else
            mask_bias;
  x_data <= a when beat = 0 else
            x"BFD0000000000000";
  r_data <= a;
  rho_data <= x"3FF0000000000000" when beat = 0 else
              x"BFF0000000000000";
  xi_data <= x"3FF0000000000000" when beat = 0 else
             x"BFF0000000000000";
  h_data <= x"3FD0000000000000" when beat = 0 else
            x"BFE0000000000000";

  -- Reset the cell before each frame and collect exactly two samples per unit.
  collect : process(clk)
  begin
    if rising_edge(clk) then
      launch <= rst_n and start;
      ready <= '0';
      if rst_n = '0' or start = '1' then
        beat <= 8;
        active <= rst_n and start;
        done <= (others => '0');
        received <= (others => 0);
        result <= (others => '0');
        flag <= '0';
      else
        if launch = '1' then beat <= 0;
        elsif beat < 8 then beat <= beat + 1; end if;
        for i in unit_t loop
          assert not is_x(valid(i)) and not is_x(complete(i))
            report "Unknown ANN handshake at " & unit_t'image(i) severity failure;
          if valid(i) = '1' then
            assert done(i) = '0' and received(i) < 2 and not is_x(value(i)) and value(i)(62 downto 52) /= "11111111111"
              report "Invalid ANN output at " & unit_t'image(i) severity failure;
            assert abs(to_real(to_float(value(i), 11, 52)) - reference(i, received(i))) <= 1.0e-12
              report unit_t'image(i) & " word " & integer'image(received(i)) & " got " & to_hstring(value(i)) &
                     " expected " & real'image(reference(i, received(i))) severity failure;
            if i = CTRL then result <= value(i); end if;
            received(i) <= received(i) + 1;
          end if;
          if complete(i) = '1' then
            assert done(i) = '0' and received(i) + boolean'pos(valid(i) = '1') = 2
              report "Incorrect ANN frame length at " & unit_t'image(i) severity failure;
            done(i) <= '1';
          end if;
        end loop;
        if done = (done'range => '1') and active = '1' then
          ready <= '1';
          active <= '0';
        end if;
      end if;
    end if;
  end process;

  controller_dut : entity work.accelerator_controller
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(CTRL),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(CTRL), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(CTRL)
    );

  encoder_dut : entity work.accelerator_encoder
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(ENC), W_IN_L_ENABLE => send_four,
      W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open, W_OUT_X_ENABLE => open,
      K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair, K_IN_K_ENABLE => send_pair,
      K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open, D_IN_I_ENABLE => send_four,
      D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four, D_OUT_I_ENABLE => open,
      D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(ENC), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(ENC)
    );

  decoder_dut : entity work.accelerator_decoder
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(DEC), W_IN_L_ENABLE => send_four,
      W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open, W_OUT_X_ENABLE => open,
      K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair, K_IN_K_ENABLE => send_pair,
      K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open, D_IN_I_ENABLE => send_four,
      D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four, D_OUT_I_ENABLE => open,
      D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(DEC), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(DEC)
    );

  scaled_dot_product_attention_dut : entity work.accelerator_scaled_dot_product_attention
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(DOT), W_IN_L_ENABLE => send_four,
      W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open, W_OUT_X_ENABLE => open,
      K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair, K_IN_K_ENABLE => send_pair,
      K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open, D_IN_I_ENABLE => send_four,
      D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four, D_OUT_I_ENABLE => open,
      D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(DOT), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(DOT)
    );

  masked_scaled_dot_product_attention_dut : entity work.accelerator_masked_scaled_dot_product_attention
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(MASKED_DOT),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(MASKED_DOT), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(MASKED_DOT)
    );

  multi_head_attention_dut : entity work.accelerator_multi_head_attention
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(HEAD),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(HEAD), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(HEAD)
    );

  masked_multi_head_attention_dut : entity work.accelerator_masked_multi_head_attention
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(MASKED_HEAD),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(MASKED_HEAD), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(MASKED_HEAD)
    );

  inputs_vector_dut : entity work.accelerator_inputs_vector
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(EMBED),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(EMBED), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(EMBED)
    );

  keys_vector_dut : entity work.accelerator_keys_vector
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(KEY_PROJ),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(KEY_PROJ), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(KEY_PROJ)
    );

  queries_vector_dut : entity work.accelerator_queries_vector
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(QUERY_PROJ),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(QUERY_PROJ), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(QUERY_PROJ)
    );

  values_vector_dut : entity work.accelerator_values_vector
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(VALUE_PROJ),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(VALUE_PROJ), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(VALUE_PROJ)
    );

  positional_encoding_dut : entity work.accelerator_positional_encoding
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(POS_ENC),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(POS_ENC), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(POS_ENC)
    );

  layer_norm_dut : entity work.accelerator_layer_norm
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(NORM),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(NORM), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(NORM)
    );

  fnn_dut : entity work.accelerator_fnn
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(FNN), W_IN_L_ENABLE => send_four,
      W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open, W_OUT_X_ENABLE => open,
      K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair, K_IN_K_ENABLE => send_pair,
      K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open, D_IN_I_ENABLE => send_four,
      D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four, D_OUT_I_ENABLE => open,
      D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => open, H_ENABLE => valid(FNN), SIZE_X_IN => x"2",
      SIZE_W_IN => x"1", SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2",
      W_IN => w_data, D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data,
      X_IN => x_data, R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data,
      H_OUT => value(FNN)
    );

  lstm_dut : entity work.accelerator_lstm
    port map (
      CLK => clk, RST => core_reset_n, START => launch, READY => complete(LSTM),
      W_IN_L_ENABLE => send_four, W_IN_X_ENABLE => send_four, W_OUT_L_ENABLE => open,
      W_OUT_X_ENABLE => open, K_IN_I_ENABLE => send_pair, K_IN_L_ENABLE => send_pair,
      K_IN_K_ENABLE => send_pair, K_OUT_I_ENABLE => open, K_OUT_L_ENABLE => open, K_OUT_K_ENABLE => open,
      D_IN_I_ENABLE => send_four, D_IN_L_ENABLE => send_four, D_IN_M_ENABLE => send_four,
      D_OUT_I_ENABLE => open, D_OUT_L_ENABLE => open, D_OUT_M_ENABLE => open, U_IN_L_ENABLE => send_four,
      U_IN_P_ENABLE => send_four, U_OUT_L_ENABLE => open, U_OUT_P_ENABLE => open,
      V_IN_L_ENABLE => send_four, V_IN_S_ENABLE => send_four, V_OUT_L_ENABLE => open,
      V_OUT_S_ENABLE => open, B_IN_ENABLE => send_pair, B_OUT_ENABLE => open, X_IN_ENABLE => send_pair,
      X_OUT_ENABLE => open, R_IN_I_ENABLE => send_one, R_IN_K_ENABLE => send_one, R_OUT_I_ENABLE => open,
      R_OUT_K_ENABLE => open, RHO_IN_I_ENABLE => send_pair, RHO_IN_M_ENABLE => send_pair,
      RHO_OUT_I_ENABLE => open, RHO_OUT_M_ENABLE => open, XI_IN_ENABLE => send_pair, XI_OUT_ENABLE => open,
      H_IN_ENABLE => send_pair, H_OUT_ENABLE => valid(LSTM), SIZE_X_IN => x"2", SIZE_W_IN => x"1",
      SIZE_L_IN => x"2", SIZE_R_IN => x"1", SIZE_S_IN => x"2", SIZE_M_IN => x"2", W_IN => w_data,
      D_IN => d_data, K_IN => k_data, U_IN => u_data, V_IN => v_data, B_IN => b_data, X_IN => x_data,
      R_IN => r_data, RHO_IN => rho_data, XI_IN => xi_data, H_IN => h_data, W_OUT => open, D_OUT => open,
      K_OUT => open, U_OUT => open, V_OUT => open, B_OUT => open, H_OUT => value(LSTM)
    );
end architecture;
