--------------------------------------------------------------------------------
--                                            __ _      _     _               --
--                                           / _(_)    | |   | |              --
--                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              --
--               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              --
--              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              --
--               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              --
--                  | |                                                       --
--                  |_|                                                       --
--                                                                            --
--                                                                            --
--              Peripheral-NTM for MPSoC                                      --
--              Neural Turing Machine for MPSoC                               --
--                                                                            --
--------------------------------------------------------------------------------

-- Copyright (c) 2020-2021 by the author(s)
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.
--
--------------------------------------------------------------------------------
-- Author(s):
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.accelerator_arithmetic_vhdl_pkg.all;
  use work.accelerator_core_vhdl_pkg.all;

-- Shared finite binary64 unit. The caller holds operands until READY.
-- Normalize, divide and rotate one digit at a time instead of unrolling the loops.
-- Sequence one binary64 operation per request. Keep the operands stable until completion.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.

entity accelerator_ann_arithmetic is
  port (
    -- Clock, reset and operation handshake.
    clk    : in    std_logic;
    rst    : in    std_logic;
    start  : in    std_logic;
    op     : in    std_logic_vector(2 downto 0);
    a      : in    ann_word_t;
    b      : in    ann_word_t;
    result : out   ann_word_t;
    ready  : out   std_logic
  );
end entity accelerator_ann_arithmetic;

-- Share iterative binary64 arithmetic across controller operations.

architecture rtl of accelerator_ann_arithmetic is

  -- Arithmetic phases from operand alignment to final rounding.

  type phase_t is (
    STATE_IDLE, STATE_ORDER_ADD, STATE_ALIGN_ADD, STATE_ADD_DIGITS, STATE_PRODUCT, STATE_PRODUCT_END,
    STATE_DIVIDE, STATE_DIVIDE_END, STATE_ROOT, STATE_ROOT_END, STATE_DECAY_SCALE, STATE_DECAY_SHIFT,
    STATE_DECAY_TEST, STATE_DECAY_ROTATE, STATE_DECAY_APPLY, STATE_NORMALIZE, STATE_ROUND_DIGITS, STATE_PACK
  );

  -- Arithmetic control, aligned operands and iterative workspace.
  signal phase      : phase_t;
  signal hi         : ann_word_t;
  signal lo         : ann_word_t;
  signal mant       : magnitude_t;
  signal aligned    : magnitude_t;
  signal residual   : magnitude_t;
  signal divisor    : magnitude_t;
  signal digits     : magnitude_t;
  signal step_value : magnitude_t;
  signal delta      : magnitude_t;

  -- Radix 256. Seven bytes cover the zero-extended 53-bit significand.
  signal product_q     : unsigned(108 downto 0);
  signal digit_product : unsigned(60 downto 0);
  signal radicand      : unsigned(111 downto 0);
  signal power         : integer range -4096 to 4095;
  signal sign_q        : std_logic;
  signal second        : std_logic;
  signal count         : natural range 0 to 55;

begin

  -- Only the handshake needs reset. Each operation initializes its own scratch registers.
  p_arithmetic_step : process (clk)

    -- Intermediate digit, shift and rounding values for the current phase.
    variable addend        : ann_word_t;
    variable digit         : unsigned(7 downto 0);
    variable partial       : unsigned(60 downto 0);
    variable shifted       : magnitude_t;
    variable trial         : magnitude_t;
    variable pair_in       : magnitude_t;
    variable rounded_power : integer;

  begin

    if rising_edge(clk) then
      -- Compute the next byte product in parallel with the current accumulation.
      if phase = STATE_IDLE then digit := unsigned(b(7 downto 0));
      else digit := product_q(15 downto 8);
      end if;
      if (phase = STATE_IDLE and start = '1' and op = "010") or phase = STATE_PRODUCT then
        digit_product <= fraction(a) * digit;
      end if;
      ready <= '0';
      if rst = '0' then
        phase <= STATE_IDLE;
      else

        case phase is

          when STATE_IDLE =>

            if start = '1' then
              result   <= (others => '0');
              sign_q   <= a(63) xor b(63);
              count    <= 55;
              residual <= (others => '0');
              digits   <= (others => '0');

              case op is

                when "000" | "001" =>

                  addend := b;
                  if op = "001" then addend(63) := not b(63); end if;
                  if unsigned(a(62 downto 0)) >= unsigned(b(62 downto 0)) then
                    hi <= a;
                    lo <= addend;
                  else
                    hi <= addend;
                    lo <= a;
                  end if;
                  phase <= STATE_ORDER_ADD;

                when "010" =>

                  if exponent(a) = 0 or exponent(b) = 0 then
                    ready <= '1';
                  else
                    power     <= exponent(a) + exponent(b) - 1023;
                    product_q <= resize(fraction(b), 109);
                    count     <= 6;
                    phase     <= STATE_PRODUCT;
                  end if;

                when "011" =>

                  if exponent(a) = 0 or exponent(b) = 0 then
                    ready <= '1';
                  else
                    power    <= exponent(a) - exponent(b) + 1023;
                    residual <= resize(fraction(a), 64);
                    divisor  <= resize(fraction(b), 64);
                    phase    <= STATE_DIVIDE;
                  end if;

                when "100" =>

                  if exponent(a) = 0 or a(63) = '1' then
                    ready <= '1';
                  else
                    sign_q <= '0';
                    power  <= (exponent(a) + 1023) / 2;
                    if a(52) = '1' then
                      radicand <= shift_left(resize(fraction(a), 112), 58);
                    else
                      radicand <= shift_left(resize(fraction(a), 112), 59);
                    end if;
                    phase <= STATE_ROOT;
                  end if;

                when others =>

                  if exponent(a) >= 1033 then
                    ready <= '1';
                  else
                    sign_q   <= '0';
                    power    <= 1024;
                    residual <= shift_right(shift_left(resize(fraction(a), 64), 11), 1032 - exponent(a));
                    mant     <= unit_q;
                    count    <= 10;
                    phase    <= STATE_DECAY_SCALE;
                  end if;

              end case;

            end if;

          when STATE_ORDER_ADD =>

            if exponent(hi) = 0 then
              ready <= '1';
              phase <= STATE_IDLE;
            elsif exponent(lo) = 0 or exponent(hi) - exponent(lo) > 55 then
              result <= hi;
              ready  <= '1';
              phase  <= STATE_IDLE;
            else
              count   <= exponent(hi) - exponent(lo);
              power   <= exponent(hi);
              sign_q  <= hi(63);
              aligned <= shift_left(resize(fraction(lo), 64), 3);
              phase   <= STATE_ALIGN_ADD;
            end if;

          when STATE_ALIGN_ADD =>

            shifted := shift_right(aligned, count);
            if shift_left(shifted, count) /= aligned then shifted(0) := '1'; end if;
            aligned                                                  <= shifted;
            mant                                                     <= shift_left(resize(fraction(hi), 64), 3);
            phase                                                    <= STATE_ADD_DIGITS;

          when STATE_ADD_DIGITS =>

            if hi(63) = lo(63) then mant <= mant + aligned;
            else mant <= mant - aligned;
            end if;
            phase <= STATE_NORMALIZE;

          when STATE_PRODUCT =>

            partial   := resize(product_q(108 downto 56), 61) + digit_product;
            product_q <= partial & product_q(55 downto 8);
            if count = 0 then phase <= STATE_PRODUCT_END;
            else count <= count - 1;
            end if;

          when STATE_PRODUCT_END =>

            mant  <= resize(product_q(105 downto 50) & (or product_q(49 downto 0)), 64);
            phase <= STATE_NORMALIZE;

          when STATE_DIVIDE =>

            if residual >= divisor then
              digits   <= digits(62 downto 0) & '1';
              residual <= shift_left(residual - divisor, 1);
            else
              digits   <= digits(62 downto 0) & '0';
              residual <= shift_left(residual, 1);
            end if;
            if count = 0 then phase <= STATE_DIVIDE_END;
            else count <= count - 1;
            end if;

          when STATE_DIVIDE_END | STATE_ROOT_END =>

            mant <= digits;
            if residual /= 0 then mant(0) <= '1'; end if;
            phase                         <= STATE_NORMALIZE;

          when STATE_ROOT =>

            trial    := digits(61 downto 0) & "01";
            pair_in  := residual(61 downto 0) & radicand(111 downto 110);
            radicand <= shift_left(radicand, 2);
            if pair_in >= trial then
              residual <= pair_in - trial;
              digits   <= digits(62 downto 0) & '1';
            else
              residual <= pair_in;
              digits   <= digits(62 downto 0) & '0';
            end if;
            if count = 0 then phase <= STATE_ROOT_END;
            else count <= count - 1;
            end if;

          -- Keep the binary scale in the exponent so small sigmoid tails survive.
          -- Only the reduced argument and significand use Q10.54.
          when STATE_DECAY_SCALE =>

            step_value <= shift_left(step_q(1), count);
            if residual = 0 then phase <= STATE_NORMALIZE;
            else phase <= STATE_DECAY_SHIFT;
            end if;

          when STATE_DECAY_SHIFT =>

            if residual >= step_value then
              residual <= residual - step_value;
              power    <= power - to_integer(shift_left(to_unsigned(1, 11), count));
            end if;
            if count /= 0 then
              count <= count - 1;
              phase <= STATE_DECAY_SCALE;
            else
              count  <= 2;
              second <= '0';
              phase  <= STATE_DECAY_TEST;
            end if;

          when STATE_DECAY_TEST =>

            step_value <= step_q(count);
            if residual = 0 then phase <= STATE_NORMALIZE;
            else phase <= STATE_DECAY_ROTATE;
            end if;

          when STATE_DECAY_ROTATE =>

            delta <= shift_right(mant, count);
            phase <= STATE_DECAY_APPLY;

          when STATE_DECAY_APPLY =>

            if residual >= step_value then
              residual <= residual - step_value;
              mant     <= mant - delta;
            end if;
            second <= not second;
            if second = '0' then phase <= STATE_DECAY_ROTATE;
            elsif count = 54 then phase <= STATE_NORMALIZE;
            else
              count <= count + 1;
              phase <= STATE_DECAY_TEST;
            end if;

          when STATE_NORMALIZE =>

            if mant = 0 then
              ready <= '1';
              phase <= STATE_IDLE;
            elsif mant(56) = '1' then
              mant  <= '0' & mant(63 downto 2) & (mant(1) or mant(0));
              power <= power + 1;
            elsif mant(55) = '0' then
              mant  <= shift_left(mant, 1);
              power <= power - 1;
            else
              phase <= STATE_ROUND_DIGITS;
            end if;

          when STATE_ROUND_DIGITS =>

            if mant(2) = '1' and (mant(3) = '1' or mant(1 downto 0) /= 0) then
              mant <= mant + 8;
            end if;
            phase <= STATE_PACK;

          when STATE_PACK =>

            rounded_power := power;
            if mant(56) = '1' then rounded_power := rounded_power + 1; end if;
            if rounded_power > 2046 then
              result <= sign_q & "11111111110" & x"FFFFFFFFFFFFF";
            elsif rounded_power >= 1 then
              result <= sign_q & std_logic_vector(to_unsigned(rounded_power, 11)) & std_logic_vector(mant(54 downto 3));
            end if;
            ready <= '1';
            phase <= STATE_IDLE;

        end case;

      end if;
    end if;

  end process p_arithmetic_step;

end architecture rtl;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.accelerator_arithmetic_vhdl_pkg.all;
  use work.accelerator_core_vhdl_pkg.all;

-- Combine scaled attention, recurrent state and input projections to produce the hidden vector.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_controller is
  generic (
    -- Word and control widths in bits.
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
  );
  port (
    -- Processing clock and reset.
    clk : in    std_logic;
    rst : in    std_logic;

    -- Request an operation and indicate completion.
    start : in    std_logic;
    ready : out   std_logic;

    w_in_l_enable : in    std_logic; -- for l in 0 to L-1
    w_in_x_enable : in    std_logic; -- for x in 0 to X-1

    w_out_l_enable : out   std_logic; -- for l in 0 to L-1
    w_out_x_enable : out   std_logic; -- for x in 0 to X-1

    k_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    k_in_l_enable : in    std_logic; -- for l in 0 to L-1
    k_in_k_enable : in    std_logic; -- for k in 0 to W-1

    k_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    k_out_l_enable : out   std_logic; -- for l in 0 to L-1
    k_out_k_enable : out   std_logic; -- for k in 0 to W-1

    d_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    d_in_l_enable : in    std_logic; -- for l in 0 to L-1
    d_in_m_enable : in    std_logic; -- for m in 0 to M-1

    d_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    d_out_l_enable : out   std_logic; -- for l in 0 to L-1
    d_out_m_enable : out   std_logic; -- for m in 0 to M-1

    u_in_l_enable : in    std_logic; -- for l in 0 to L-1
    u_in_p_enable : in    std_logic; -- for p in 0 to L-1

    u_out_l_enable : out   std_logic; -- for l in 0 to L-1
    u_out_p_enable : out   std_logic; -- for p in 0 to L-1

    v_in_l_enable : in    std_logic; -- for l in 0 to L-1
    v_in_s_enable : in    std_logic; -- for s in 0 to S-1

    v_out_l_enable : out   std_logic; -- for l in 0 to L-1
    v_out_s_enable : out   std_logic; -- for s in 0 to S-1

    b_in_enable : in    std_logic; -- for l in 0 to L-1

    b_out_enable : out   std_logic; -- for l in 0 to L-1

    x_in_enable : in    std_logic; -- for x in 0 to X-1

    x_out_enable : out   std_logic; -- for x in 0 to X-1

    r_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    r_in_k_enable : in    std_logic; -- for k in 0 to W-1

    r_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    r_out_k_enable : out   std_logic; -- for k in 0 to W-1

    rho_in_i_enable : in    std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_in_m_enable : in    std_logic; -- for m in 0 to M-1

    rho_out_i_enable : out   std_logic; -- for i in 0 to R-1 (read heads flow)
    rho_out_m_enable : out   std_logic; -- for m in 0 to M-1

    xi_in_enable : in    std_logic; -- for s in 0 to S-1

    xi_out_enable : out   std_logic; -- for s in 0 to S-1

    h_in_enable : in    std_logic; -- for l in 0 to L-1

    h_out_enable : out   std_logic; -- for l in 0 to L-1

    -- Active dimension lengths.
    size_x_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_w_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_s_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_m_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Incoming weight and parameter words.
    w_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    v_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input sample and associated state words.
    x_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    r_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    rho_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    xi_in  : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    h_in   : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Updated weight and parameter words.
    w_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    k_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    u_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    v_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);
    b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Hidden state result word.
    h_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_controller;

-- Buffer incoming samples and sequence computation and result transfers.

architecture accelerator_controller_architecture of accelerator_controller is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- K[R,L,W] holds keys and R[R,W] queries. Compute attention over L positions.
  -- Each head gates D[i,l,:] * RHO[i,:] by its normalized score at l.
  -- Add the input, recurrent and interface projections before activation.
  -- B_IN supplies the output bias.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.
  -- Stream L samples on H_IN after START. H_OUT_ENABLE only qualifies results.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Maximum dimension representable by the control field.
  constant MAX_DIM : positive := 2 ** CONTROL_SIZE - 1;

  -- Control phases for accepting requests and producing results.

  type controller_fsm_t is (
    STATE_STARTER,
    STATE_INPUT,
    STATE_ADDRESS,
    STATE_READ,
    STATE_WAIT_MATH,
    STATE_CLEAR,
    STATE_WIDTH,
    STATE_WIDTH_NEXT,
    STATE_ROOT,
    STATE_RECIPROCAL,
    STATE_SCALE,
    STATE_SCORE_INIT,
    STATE_SCORE_TERM,
    STATE_SCORE_ADD,
    STATE_SCORE_NEXT,
    STATE_SCORE_SCALE,
    STATE_SCORE_STORE,
    STATE_SOFTMAX_INIT,
    STATE_SOFTMAX_MAX,
    STATE_SOFTMAX_DIFF,
    STATE_SOFTMAX_EXP,
    STATE_EXP_STORE,
    STATE_SOFTMAX_SUM,
    STATE_SOFTMAX_DIV,
    STATE_WEIGHT_STORE,
    STATE_NEURON_BIAS,
    STATE_INPUT_MUL,
    STATE_INPUT_ADD,
    STATE_INPUT_NEXT,
    STATE_HIDDEN_MUL,
    STATE_HIDDEN_ADD,
    STATE_HIDDEN_NEXT,
    STATE_INTERFACE_MUL,
    STATE_INTERFACE_ADD,
    STATE_INTERFACE_NEXT,
    STATE_CONTEXT_MUL,
    STATE_CONTEXT_WEIGHT,
    STATE_CONTEXT_ADD,
    STATE_CONTEXT_NEXT,
    STATE_ACTIVATE,
    STATE_SIGMOID_SUM,
    STATE_SIGMOID_DIV,
    STATE_OUTPUT
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Current phase, active dimensions and traversal counters.
  signal state     : controller_fsm_t;
  signal len_x     : natural range 0 to MAX_DIM;
  signal len_w     : natural range 0 to MAX_DIM;
  signal len_l     : natural range 0 to MAX_DIM;
  signal len_r     : natural range 0 to MAX_DIM;
  signal len_s     : natural range 0 to MAX_DIM;
  signal len_m     : natural range 0 to MAX_DIM;
  signal idx_i     : natural range 0 to MAX_DIM;
  signal idx_j     : natural range 0 to MAX_DIM;
  signal idx_k     : natural range 0 to MAX_DIM;
  signal idx_l     : natural range 0 to MAX_DIM;
  signal idx_m     : natural range 0 to MAX_DIM;
  signal idx_p     : natural range 0 to MAX_DIM;
  signal idx_s     : natural range 0 to MAX_DIM;
  signal count_w   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_w_1   : natural range 0 to MAX_DIM;
  signal count_k   : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_k_1   : natural range 0 to MAX_DIM;
  signal pos_k_2   : natural range 0 to MAX_DIM;
  signal count_d   : natural range 0 to MAX_DIM * MAX_DIM * MAX_DIM;
  signal pos_d_1   : natural range 0 to MAX_DIM;
  signal pos_d_2   : natural range 0 to MAX_DIM;
  signal count_u   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_u_1   : natural range 0 to MAX_DIM;
  signal count_v   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_v_1   : natural range 0 to MAX_DIM;
  signal count_b   : natural range 0 to MAX_DIM;
  signal count_x   : natural range 0 to MAX_DIM;
  signal count_r   : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_r_1   : natural range 0 to MAX_DIM;
  signal count_rho : natural range 0 to MAX_DIM * MAX_DIM;
  signal pos_rho_1 : natural range 0 to MAX_DIM;
  signal count_xi  : natural range 0 to MAX_DIM;
  signal count_h   : natural range 0 to MAX_DIM;

  -- Attention score accumulation and intermediate values.
  signal numerator    : ann_word_t;
  signal scale_factor : ann_word_t;
  signal max_score    : ann_word_t;
  signal normalizer   : ann_word_t;
  signal acc_score    : ann_word_t;
  signal activation   : ann_word_t;
  signal w_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal k_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);
  signal d_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM * MAX_DIM - 1);
  signal u_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal v_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal b_buf        : ann_buffer_t(0 to MAX_DIM - 1);
  signal x_buf        : ann_buffer_t(0 to MAX_DIM - 1);
  signal r_buf        : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal rho_buf      : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal xi_buf       : ann_buffer_t(0 to MAX_DIM - 1);
  signal h_buf        : ann_buffer_t(0 to MAX_DIM - 1);
  signal scores_buf   : ann_buffer_t(0 to MAX_DIM * MAX_DIM - 1);
  signal limit_k      : natural range 0 to MAX_DIM ** 3;
  signal limit_d      : natural range 0 to MAX_DIM ** 3;
  signal limit_w      : natural range 0 to MAX_DIM ** 2;
  signal limit_u      : natural range 0 to MAX_DIM ** 2;
  signal limit_v      : natural range 0 to MAX_DIM ** 2;
  signal limit_r      : natural range 0 to MAX_DIM ** 2;
  signal limit_rho    : natural range 0 to MAX_DIM ** 2;
  signal resume_state : controller_fsm_t;
  signal after_read   : controller_fsm_t;
  signal operand_a    : ann_word_t;
  signal operand_b    : ann_word_t;
  signal math_result  : ann_word_t;
  signal operation    : std_logic_vector(2 downto 0);
  signal math_start   : std_logic;
  signal math_ready   : std_logic;
  signal head_pos     : natural range 0 to MAX_DIM * MAX_DIM - 1;
  signal w_q          : ann_word_t;
  signal load_w       : boolean;
  signal k_q          : ann_word_t;
  signal load_k       : boolean;
  signal d_q          : ann_word_t;
  signal load_d       : boolean;
  signal u_q          : ann_word_t;
  signal load_u       : boolean;
  signal v_q          : ann_word_t;
  signal load_v       : boolean;
  signal b_q          : ann_word_t;
  signal load_b       : boolean;
  signal x_q          : ann_word_t;
  signal load_x       : boolean;
  signal r_q          : ann_word_t;
  signal load_r       : boolean;
  signal rho_q        : ann_word_t;
  signal load_rho     : boolean;
  signal xi_q         : ann_word_t;
  signal load_xi      : boolean;
  signal h_q          : ann_word_t;
  signal load_h       : boolean;
  signal scores_q     : ann_word_t;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  load_w   <= state = STATE_INPUT and count_w < limit_w and w_in_x_enable = '1' and (w_in_l_enable = '1' or pos_w_1 /= 0);
  load_k   <= state = STATE_INPUT and count_k < limit_k and k_in_k_enable = '1' and (k_in_i_enable = '1' or pos_k_1 /= 0 or pos_k_2 /= 0) and (k_in_l_enable = '1' or pos_k_2 /= 0);
  load_d   <= state = STATE_INPUT and count_d < limit_d and d_in_m_enable = '1' and (d_in_i_enable = '1' or pos_d_1 /= 0 or pos_d_2 /= 0) and (d_in_l_enable = '1' or pos_d_2 /= 0);
  load_u   <= state = STATE_INPUT and count_u < limit_u and u_in_p_enable = '1' and (u_in_l_enable = '1' or pos_u_1 /= 0);
  load_v   <= state = STATE_INPUT and count_v < limit_v and v_in_s_enable = '1' and (v_in_l_enable = '1' or pos_v_1 /= 0);
  load_b   <= state = STATE_INPUT and count_b < len_l and b_in_enable = '1';
  load_x   <= state = STATE_INPUT and count_x < len_x and x_in_enable = '1';
  load_r   <= state = STATE_INPUT and count_r < limit_r and r_in_k_enable = '1' and (r_in_i_enable = '1' or pos_r_1 /= 0);
  load_rho <= state = STATE_INPUT and count_rho < limit_rho and rho_in_m_enable = '1' and (rho_in_i_enable = '1' or pos_rho_1 /= 0);
  load_xi  <= state = STATE_INPUT and count_xi < len_s and xi_in_enable = '1';
  load_h   <= state = STATE_INPUT and count_h < len_l and h_in_enable = '1';

  -- Share one arithmetic datapath across the controller states.
  u_arithmetic : entity work.accelerator_ann_arithmetic
    port map (
      clk    => clk,
      rst    => rst,
      start  => math_start,
      op     => operation,
      a      => operand_a,
      b      => operand_b,
      result => math_result,
      ready  => math_ready
    );

  -- Do not reset RAM contents. INPUT_STATE fills every addressed word before use.
  p_buffers : process (clk)
  begin

    if rising_edge(clk) then
      head_pos <= idx_i * len_l + idx_l;
      if load_w then w_buf(count_w) <= w_in; end if;
      if load_k then k_buf(count_k) <= k_in; end if;
      if load_d then d_buf(count_d) <= d_in; end if;
      if load_u then u_buf(count_u) <= u_in; end if;
      if load_v then v_buf(count_v) <= v_in; end if;
      if load_b then b_buf(count_b) <= b_in; end if;
      if load_x then x_buf(count_x) <= x_in; end if;
      if load_r then r_buf(count_r) <= r_in; end if;
      if load_rho then rho_buf(count_rho) <= rho_in; end if;
      if load_xi then xi_buf(count_xi) <= xi_in; end if;
      if load_h then h_buf(count_h) <= h_in; end if;
      if state = STATE_SCORE_STORE or state = STATE_EXP_STORE or state = STATE_WEIGHT_STORE then scores_buf(head_pos) <= math_result; end if;

      w_q      <= w_buf(idx_l * len_x + idx_j);
      k_q      <= k_buf(head_pos * len_w + idx_k);
      d_q      <= d_buf(head_pos * len_m + idx_m);
      u_q      <= u_buf(idx_l * len_l + idx_p);
      v_q      <= v_buf(idx_l * len_s + idx_s);
      b_q      <= b_buf(idx_l);
      x_q      <= x_buf(idx_j);
      r_q      <= r_buf(idx_i * len_w + idx_k);
      rho_q    <= rho_buf(idx_i * len_m + idx_m);
      xi_q     <= xi_buf(idx_s);
      h_q      <= h_buf(idx_p);
      scores_q <= scores_buf(head_pos);
    end if;

  end process p_buffers;

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      state            <= STATE_STARTER;
      math_start       <= '0';
      ready            <= '0';
      w_out_l_enable   <= '0';
      w_out_x_enable   <= '0';
      k_out_i_enable   <= '0';
      k_out_l_enable   <= '0';
      k_out_k_enable   <= '0';
      d_out_i_enable   <= '0';
      d_out_l_enable   <= '0';
      d_out_m_enable   <= '0';
      u_out_l_enable   <= '0';
      u_out_p_enable   <= '0';
      v_out_l_enable   <= '0';
      v_out_s_enable   <= '0';
      b_out_enable     <= '0';
      x_out_enable     <= '0';
      r_out_i_enable   <= '0';
      r_out_k_enable   <= '0';
      rho_out_i_enable <= '0';
      rho_out_m_enable <= '0';
      xi_out_enable    <= '0';
      h_out_enable     <= '0';
      w_out            <= ZERO_DATA;
      d_out            <= ZERO_DATA;
      k_out            <= ZERO_DATA;
      u_out            <= ZERO_DATA;
      v_out            <= ZERO_DATA;
      b_out            <= ZERO_DATA;
      h_out            <= ZERO_DATA;
      idx_i            <= 0;
      idx_j            <= 0;
      idx_k            <= 0;
      idx_l            <= 0;
      idx_m            <= 0;
      idx_p            <= 0;
      idx_s            <= 0;
      len_x            <= 0;
      len_w            <= 0;
      len_l            <= 0;
      len_r            <= 0;
      len_s            <= 0;
      len_m            <= 0;
      count_w          <= 0;
      pos_w_1          <= 0;
      count_k          <= 0;
      pos_k_1          <= 0;
      pos_k_2          <= 0;
      count_d          <= 0;
      pos_d_1          <= 0;
      pos_d_2          <= 0;
      count_u          <= 0;
      pos_u_1          <= 0;
      count_v          <= 0;
      pos_v_1          <= 0;
      count_b          <= 0;
      count_x          <= 0;
      count_r          <= 0;
      pos_r_1          <= 0;
      count_rho        <= 0;
      pos_rho_1        <= 0;
      count_xi         <= 0;
      count_h          <= 0;
    elsif rising_edge(clk) then
      math_start       <= '0';
      ready            <= '0';
      w_out_l_enable   <= '0';
      w_out_x_enable   <= '0';
      k_out_i_enable   <= '0';
      k_out_l_enable   <= '0';
      k_out_k_enable   <= '0';
      d_out_i_enable   <= '0';
      d_out_l_enable   <= '0';
      d_out_m_enable   <= '0';
      u_out_l_enable   <= '0';
      u_out_p_enable   <= '0';
      v_out_l_enable   <= '0';
      v_out_s_enable   <= '0';
      b_out_enable     <= '0';
      x_out_enable     <= '0';
      r_out_i_enable   <= '0';
      r_out_k_enable   <= '0';
      rho_out_i_enable <= '0';
      rho_out_m_enable <= '0';
      xi_out_enable    <= '0';
      h_out_enable     <= '0';

      case state is

        when STATE_STARTER =>

          if (start = '1') then
            limit_k   <= to_integer(unsigned(size_r_in)) * to_integer(unsigned(size_l_in)) * to_integer(unsigned(size_w_in));
            limit_d   <= to_integer(unsigned(size_r_in)) * to_integer(unsigned(size_l_in)) * to_integer(unsigned(size_m_in));
            limit_w   <= to_integer(unsigned(size_l_in)) * to_integer(unsigned(size_x_in));
            limit_u   <= to_integer(unsigned(size_l_in)) * to_integer(unsigned(size_l_in));
            limit_v   <= to_integer(unsigned(size_l_in)) * to_integer(unsigned(size_s_in));
            limit_r   <= to_integer(unsigned(size_r_in)) * to_integer(unsigned(size_w_in));
            limit_rho <= to_integer(unsigned(size_r_in)) * to_integer(unsigned(size_m_in));
            len_x     <= to_integer(unsigned(size_x_in));
            len_w     <= to_integer(unsigned(size_w_in));
            len_l     <= to_integer(unsigned(size_l_in));
            len_r     <= to_integer(unsigned(size_r_in));
            len_s     <= to_integer(unsigned(size_s_in));
            len_m     <= to_integer(unsigned(size_m_in));
            idx_i     <= 0;
            idx_j     <= 0;
            idx_k     <= 0;
            idx_l     <= 0;
            idx_m     <= 0;
            idx_p     <= 0;
            idx_s     <= 0;
            if (to_integer(unsigned(size_x_in)) = 0 or to_integer(unsigned(size_w_in)) = 0 or to_integer(unsigned(size_l_in)) = 0 or to_integer(unsigned(size_r_in)) = 0 or to_integer(unsigned(size_s_in)) = 0 or to_integer(unsigned(size_m_in)) = 0) then
              ready <= '1';
            else
              count_w          <= 0;
              pos_w_1          <= 0;
              w_out_l_enable   <= '1';
              w_out_x_enable   <= '1';
              count_k          <= 0;
              pos_k_1          <= 0;
              pos_k_2          <= 0;
              k_out_i_enable   <= '1';
              k_out_l_enable   <= '1';
              k_out_k_enable   <= '1';
              count_d          <= 0;
              pos_d_1          <= 0;
              pos_d_2          <= 0;
              d_out_i_enable   <= '1';
              d_out_l_enable   <= '1';
              d_out_m_enable   <= '1';
              count_u          <= 0;
              pos_u_1          <= 0;
              u_out_l_enable   <= '1';
              u_out_p_enable   <= '1';
              count_v          <= 0;
              pos_v_1          <= 0;
              v_out_l_enable   <= '1';
              v_out_s_enable   <= '1';
              count_b          <= 0;
              b_out_enable     <= '1';
              count_x          <= 0;
              x_out_enable     <= '1';
              count_r          <= 0;
              pos_r_1          <= 0;
              r_out_i_enable   <= '1';
              r_out_k_enable   <= '1';
              count_rho        <= 0;
              pos_rho_1        <= 0;
              rho_out_i_enable <= '1';
              rho_out_m_enable <= '1';
              count_xi         <= 0;
              xi_out_enable    <= '1';
              count_h          <= 0;
              state            <= STATE_INPUT;
            end if;
          end if;

        when STATE_INPUT =>

          if load_w then
            count_w <= count_w + 1;
            w_out   <= w_in;
            if (count_w + 1 < limit_w) then
              if (pos_w_1 + 1 = len_x) then
                w_out_l_enable <= '1';
              end if;
              w_out_x_enable <= '1';
            end if;
            if (pos_w_1 + 1 = len_x) then
              pos_w_1 <= 0;
            else
              pos_w_1 <= pos_w_1 + 1;
            end if;
          end if;
          if load_k then
            count_k <= count_k + 1;
            k_out   <= k_in;
            if (count_k + 1 < limit_k) then
              if (pos_k_1 + 1 = len_l and pos_k_2 + 1 = len_w) then
                k_out_i_enable <= '1';
              end if;
              if (pos_k_2 + 1 = len_w) then
                k_out_l_enable <= '1';
              end if;
              k_out_k_enable <= '1';
            end if;
            if (pos_k_2 + 1 = len_w) then
              pos_k_2 <= 0;
              if (pos_k_1 + 1 = len_l) then
                pos_k_1 <= 0;
              else
                pos_k_1 <= pos_k_1 + 1;
              end if;
            else
              pos_k_2 <= pos_k_2 + 1;
            end if;
          end if;
          if load_d then
            count_d <= count_d + 1;
            d_out   <= d_in;
            if (count_d + 1 < limit_d) then
              if (pos_d_1 + 1 = len_l and pos_d_2 + 1 = len_m) then
                d_out_i_enable <= '1';
              end if;
              if (pos_d_2 + 1 = len_m) then
                d_out_l_enable <= '1';
              end if;
              d_out_m_enable <= '1';
            end if;
            if (pos_d_2 + 1 = len_m) then
              pos_d_2 <= 0;
              if (pos_d_1 + 1 = len_l) then
                pos_d_1 <= 0;
              else
                pos_d_1 <= pos_d_1 + 1;
              end if;
            else
              pos_d_2 <= pos_d_2 + 1;
            end if;
          end if;
          if load_u then
            count_u <= count_u + 1;
            u_out   <= u_in;
            if (count_u + 1 < limit_u) then
              if (pos_u_1 + 1 = len_l) then
                u_out_l_enable <= '1';
              end if;
              u_out_p_enable <= '1';
            end if;
            if (pos_u_1 + 1 = len_l) then
              pos_u_1 <= 0;
            else
              pos_u_1 <= pos_u_1 + 1;
            end if;
          end if;
          if load_v then
            count_v <= count_v + 1;
            v_out   <= v_in;
            if (count_v + 1 < limit_v) then
              if (pos_v_1 + 1 = len_s) then
                v_out_l_enable <= '1';
              end if;
              v_out_s_enable <= '1';
            end if;
            if (pos_v_1 + 1 = len_s) then
              pos_v_1 <= 0;
            else
              pos_v_1 <= pos_v_1 + 1;
            end if;
          end if;
          if load_b then
            count_b <= count_b + 1;
            b_out   <= b_in;
            if (count_b + 1 < len_l) then
              b_out_enable <= '1';
            end if;
          end if;
          if load_x then
            count_x <= count_x + 1;
            if (count_x + 1 < len_x) then
              x_out_enable <= '1';
            end if;
          end if;
          if load_r then
            count_r <= count_r + 1;
            if (count_r + 1 < limit_r) then
              if (pos_r_1 + 1 = len_w) then
                r_out_i_enable <= '1';
              end if;
              r_out_k_enable <= '1';
            end if;
            if (pos_r_1 + 1 = len_w) then
              pos_r_1 <= 0;
            else
              pos_r_1 <= pos_r_1 + 1;
            end if;
          end if;
          if load_rho then
            count_rho <= count_rho + 1;
            if (count_rho + 1 < limit_rho) then
              if (pos_rho_1 + 1 = len_m) then
                rho_out_i_enable <= '1';
              end if;
              rho_out_m_enable <= '1';
            end if;
            if (pos_rho_1 + 1 = len_m) then
              pos_rho_1 <= 0;
            else
              pos_rho_1 <= pos_rho_1 + 1;
            end if;
          end if;
          if load_xi then
            count_xi <= count_xi + 1;
            if (count_xi + 1 < len_s) then
              xi_out_enable <= '1';
            end if;
          end if;
          if load_h then
            count_h <= count_h + 1;
          end if;
          if (count_w = limit_w and count_k = limit_k and count_d = limit_d and count_u = limit_u and count_v = limit_v and count_b = len_l and count_x = len_x and count_r = limit_r and count_rho = limit_rho and count_xi = len_s and count_h = len_l) then
            state <= STATE_CLEAR;
          end if;

        -- Register the head offset, then read all operand RAMs synchronously.
        when STATE_ADDRESS =>

          state <= STATE_READ;

        when STATE_READ =>

          state <= after_read;

        -- The arithmetic unit holds the result until the next request.
        when STATE_WAIT_MATH =>

          if (math_ready = '1') then
            state <= resume_state;
          end if;

        -- Build 1 / sqrt(W) once per frame.
        when STATE_CLEAR =>

          acc_score <= ZERO_DATA;
          state     <= STATE_WIDTH;

        when STATE_WIDTH =>

          operand_a    <= acc_score;
          operand_b    <= ONE_DATA;
          operation    <= "000";
          math_start   <= '1';
          resume_state <= STATE_WIDTH_NEXT;
          state        <= STATE_WAIT_MATH;

        when STATE_WIDTH_NEXT =>

          acc_score <= math_result;
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            state <= STATE_ROOT;
          else
            idx_k <= idx_k + 1;
            state <= STATE_WIDTH;
          end if;

        when STATE_ROOT =>

          operand_a    <= math_result;
          operand_b    <= ZERO_DATA;
          operation    <= "100";
          math_start   <= '1';
          resume_state <= STATE_RECIPROCAL;
          state        <= STATE_WAIT_MATH;

        when STATE_RECIPROCAL =>

          operand_a    <= ONE_DATA;
          operand_b    <= math_result;
          operation    <= "011";
          math_start   <= '1';
          resume_state <= STATE_SCALE;
          state        <= STATE_WAIT_MATH;

        when STATE_SCALE =>

          scale_factor <= math_result;
          state        <= STATE_SCORE_INIT;

        -- Compute each dot product before scaling it.
        when STATE_SCORE_INIT =>

          acc_score  <= ZERO_DATA;
          after_read <= STATE_SCORE_TERM;
          state      <= STATE_ADDRESS;

        when STATE_SCORE_TERM =>

          operand_a    <= k_q;
          operand_b    <= r_q;
          operation    <= "010";
          math_start   <= '1';
          resume_state <= STATE_SCORE_ADD;
          state        <= STATE_WAIT_MATH;

        when STATE_SCORE_ADD =>

          operand_a    <= acc_score;
          operand_b    <= math_result;
          operation    <= "000";
          math_start   <= '1';
          resume_state <= STATE_SCORE_NEXT;
          state        <= STATE_WAIT_MATH;

        when STATE_SCORE_NEXT =>

          acc_score <= math_result;
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            state <= STATE_SCORE_SCALE;
          else
            idx_k      <= idx_k + 1;
            after_read <= STATE_SCORE_TERM;
            state      <= STATE_ADDRESS;
          end if;

        when STATE_SCORE_SCALE =>

          operand_a    <= math_result;
          operand_b    <= scale_factor;
          operation    <= "010";
          math_start   <= '1';
          resume_state <= STATE_SCORE_STORE;
          state        <= STATE_WAIT_MATH;

        when STATE_SCORE_STORE =>

          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_i + 1 = len_r) then
              idx_i      <= 0;
              after_read <= STATE_SOFTMAX_INIT;
              state      <= STATE_ADDRESS;
            else
              idx_i <= idx_i + 1;
              state <= STATE_SCORE_INIT;
            end if;
          else
            idx_l <= idx_l + 1;
            state <= STATE_SCORE_INIT;
          end if;

        -- Normalize over positions, independently for each head.
        when STATE_SOFTMAX_INIT =>

          max_score  <= scores_q;
          normalizer <= ZERO_DATA;
          state      <= STATE_SOFTMAX_MAX;

        when STATE_SOFTMAX_MAX =>

          if (fp_less(max_score, scores_q)) then
            max_score <= scores_q;
          end if;
          if (idx_l + 1 = len_l) then
            idx_l      <= 0;
            after_read <= STATE_SOFTMAX_DIFF;
            state      <= STATE_ADDRESS;
          else
            idx_l      <= idx_l + 1;
            after_read <= STATE_SOFTMAX_MAX;
            state      <= STATE_ADDRESS;
          end if;

        when STATE_SOFTMAX_DIFF =>

          operand_a    <= max_score;
          operand_b    <= scores_q;
          operation    <= "001";
          math_start   <= '1';
          resume_state <= STATE_SOFTMAX_EXP;
          state        <= STATE_WAIT_MATH;

        when STATE_SOFTMAX_EXP =>

          operand_a    <= math_result;
          operand_b    <= ZERO_DATA;
          operation    <= "101";
          math_start   <= '1';
          resume_state <= STATE_EXP_STORE;
          state        <= STATE_WAIT_MATH;

        when STATE_EXP_STORE =>

          operand_a    <= normalizer;
          operand_b    <= math_result;
          operation    <= "000";
          math_start   <= '1';
          resume_state <= STATE_SOFTMAX_SUM;
          state        <= STATE_WAIT_MATH;

        when STATE_SOFTMAX_SUM =>

          normalizer <= math_result;
          if (idx_l + 1 = len_l) then
            idx_l      <= 0;
            after_read <= STATE_SOFTMAX_DIV;
            state      <= STATE_ADDRESS;
          else
            idx_l      <= idx_l + 1;
            after_read <= STATE_SOFTMAX_DIFF;
            state      <= STATE_ADDRESS;
          end if;

        when STATE_SOFTMAX_DIV =>

          operand_a    <= scores_q;
          operand_b    <= normalizer;
          operation    <= "011";
          math_start   <= '1';
          resume_state <= STATE_WEIGHT_STORE;
          state        <= STATE_WAIT_MATH;

        when STATE_WEIGHT_STORE =>

          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_i + 1 = len_r) then
              idx_i      <= 0;
              after_read <= STATE_NEURON_BIAS;
              state      <= STATE_ADDRESS;
            else
              idx_i      <= idx_i + 1;
              after_read <= STATE_SOFTMAX_INIT;
              state      <= STATE_ADDRESS;
            end if;
          else
            idx_l      <= idx_l + 1;
            after_read <= STATE_SOFTMAX_DIV;
            state      <= STATE_ADDRESS;
          end if;

        -- Accumulate bias, input, recurrent, interface and weighted context terms.
        when STATE_NEURON_BIAS =>

          activation <= b_q;
          state      <= STATE_INPUT_MUL;

        when STATE_INPUT_MUL =>

          operand_a    <= w_q;
          operand_b    <= x_q;
          operation    <= "010";
          math_start   <= '1';
          resume_state <= STATE_INPUT_ADD;
          state        <= STATE_WAIT_MATH;

        when STATE_INPUT_ADD =>

          operand_a    <= activation;
          operand_b    <= math_result;
          operation    <= "000";
          math_start   <= '1';
          resume_state <= STATE_INPUT_NEXT;
          state        <= STATE_WAIT_MATH;

        when STATE_INPUT_NEXT =>

          activation <= math_result;
          if (idx_j + 1 = len_x) then
            idx_j      <= 0;
            after_read <= STATE_HIDDEN_MUL;
            state      <= STATE_ADDRESS;
          else
            idx_j      <= idx_j + 1;
            after_read <= STATE_INPUT_MUL;
            state      <= STATE_ADDRESS;
          end if;

        when STATE_HIDDEN_MUL =>

          operand_a    <= u_q;
          operand_b    <= h_q;
          operation    <= "010";
          math_start   <= '1';
          resume_state <= STATE_HIDDEN_ADD;
          state        <= STATE_WAIT_MATH;

        when STATE_HIDDEN_ADD =>

          operand_a    <= activation;
          operand_b    <= math_result;
          operation    <= "000";
          math_start   <= '1';
          resume_state <= STATE_HIDDEN_NEXT;
          state        <= STATE_WAIT_MATH;

        when STATE_HIDDEN_NEXT =>

          activation <= math_result;
          if (idx_p + 1 = len_l) then
            idx_p      <= 0;
            after_read <= STATE_INTERFACE_MUL;
            state      <= STATE_ADDRESS;
          else
            idx_p      <= idx_p + 1;
            after_read <= STATE_HIDDEN_MUL;
            state      <= STATE_ADDRESS;
          end if;

        when STATE_INTERFACE_MUL =>

          operand_a    <= v_q;
          operand_b    <= xi_q;
          operation    <= "010";
          math_start   <= '1';
          resume_state <= STATE_INTERFACE_ADD;
          state        <= STATE_WAIT_MATH;

        when STATE_INTERFACE_ADD =>

          operand_a    <= activation;
          operand_b    <= math_result;
          operation    <= "000";
          math_start   <= '1';
          resume_state <= STATE_INTERFACE_NEXT;
          state        <= STATE_WAIT_MATH;

        when STATE_INTERFACE_NEXT =>

          activation <= math_result;
          if (idx_s + 1 = len_s) then
            idx_s      <= 0;
            after_read <= STATE_CONTEXT_MUL;
            state      <= STATE_ADDRESS;
          else
            idx_s      <= idx_s + 1;
            after_read <= STATE_INTERFACE_MUL;
            state      <= STATE_ADDRESS;
          end if;

        when STATE_CONTEXT_MUL =>

          operand_a    <= d_q;
          operand_b    <= rho_q;
          operation    <= "010";
          math_start   <= '1';
          resume_state <= STATE_CONTEXT_WEIGHT;
          state        <= STATE_WAIT_MATH;

        when STATE_CONTEXT_WEIGHT =>

          operand_a    <= scores_q;
          operand_b    <= math_result;
          operation    <= "010";
          math_start   <= '1';
          resume_state <= STATE_CONTEXT_ADD;
          state        <= STATE_WAIT_MATH;

        when STATE_CONTEXT_ADD =>

          operand_a    <= activation;
          operand_b    <= math_result;
          operation    <= "000";
          math_start   <= '1';
          resume_state <= STATE_CONTEXT_NEXT;
          state        <= STATE_WAIT_MATH;

        when STATE_CONTEXT_NEXT =>

          activation <= math_result;
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              state <= STATE_ACTIVATE;
            else
              idx_i      <= idx_i + 1;
              after_read <= STATE_CONTEXT_MUL;
              state      <= STATE_ADDRESS;
            end if;
          else
            idx_m      <= idx_m + 1;
            after_read <= STATE_CONTEXT_MUL;
            state      <= STATE_ADDRESS;
          end if;

        -- Stable sigmoid using exp(-abs(activation)).
        when STATE_ACTIVATE =>

          operand_a    <= activation;
          operand_b    <= ZERO_DATA;
          operation    <= "101";
          math_start   <= '1';
          resume_state <= STATE_SIGMOID_SUM;
          state        <= STATE_WAIT_MATH;

        when STATE_SIGMOID_SUM =>

          if (activation(63) = '1') then
            numerator <= math_result;
          else
            numerator <= ONE_DATA;
          end if;
          operand_a    <= ONE_DATA;
          operand_b    <= math_result;
          operation    <= "000";
          math_start   <= '1';
          resume_state <= STATE_SIGMOID_DIV;
          state        <= STATE_WAIT_MATH;

        when STATE_SIGMOID_DIV =>

          operand_a    <= numerator;
          operand_b    <= math_result;
          operation    <= "011";
          math_start   <= '1';
          resume_state <= STATE_OUTPUT;
          state        <= STATE_WAIT_MATH;

        when STATE_OUTPUT =>

          h_out        <= math_result;
          h_out_enable <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            ready <= '1';
            state <= STATE_STARTER;
          else
            idx_l      <= idx_l + 1;
            after_read <= STATE_NEURON_BIAS;
            state      <= STATE_ADDRESS;
          end if;

        when others => state <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture accelerator_controller_architecture;
