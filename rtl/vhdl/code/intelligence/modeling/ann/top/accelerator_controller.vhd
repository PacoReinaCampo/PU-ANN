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
entity accelerator_ann_arithmetic is
  port (
    CLK, RST, START : in std_logic;
    op              : in std_logic_vector(2 downto 0);
    a, b            : in ann_word;
    result          : out ann_word;
    READY           : out std_logic
  );
end entity;

architecture rtl of accelerator_ann_arithmetic is
  type phase_t is (
    IDLE, ORDER_ADD, ALIGN_ADD, ADD_DIGITS, PRODUCT, PRODUCT_END,
    DIVIDE, DIVIDE_END, ROOT, ROOT_END, DECAY_SCALE, DECAY_SHIFT,
    DECAY_TEST, DECAY_ROTATE, DECAY_APPLY, NORMALIZE, ROUND_DIGITS, PACK
  );
  signal phase : phase_t;
  signal hi, lo : ann_word;
  signal mant, aligned, residual, divisor, digits, step_value, delta : magnitude;
  -- Radix 256. Seven bytes cover the zero-extended 53-bit significand.
  signal product_q : unsigned(108 downto 0);
  signal digit_product : unsigned(60 downto 0);
  signal radicand : unsigned(111 downto 0);
  signal power : integer range -4096 to 4095;
  signal sign_q, second : std_logic;
  signal count : natural range 0 to 55;
begin
  -- Only the handshake needs reset. Each operation initializes its own scratch registers.
  process(CLK)
    variable addend : ann_word;
    variable digit : unsigned(7 downto 0);
    variable partial : unsigned(60 downto 0);
    variable shifted, trial, pair_in : magnitude;
    variable rounded_power : integer;
  begin
    if rising_edge(CLK) then
      -- Compute the next byte product in parallel with the current accumulation.
      if phase = IDLE then digit := unsigned(b(7 downto 0));
      else digit := product_q(15 downto 8);
      end if;
      if (phase = IDLE and START = '1' and op = "010") or phase = PRODUCT then
        digit_product <= fraction(a) * digit;
      end if;
      READY <= '0';
      if RST = '0' then
        phase <= IDLE;
      else
        case phase is
          when IDLE =>
            if START = '1' then
              result <= (others => '0');
              sign_q <= a(63) xor b(63);
              count <= 55;
              residual <= (others => '0');
              digits <= (others => '0');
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
                  phase <= ORDER_ADD;
                when "010" =>
                  if exponent(a) = 0 or exponent(b) = 0 then
                    READY <= '1';
                  else
                    power <= exponent(a) + exponent(b) - 1023;
                    product_q <= resize(fraction(b), 109);
                    count <= 6;
                    phase <= PRODUCT;
                  end if;
                when "011" =>
                  if exponent(a) = 0 or exponent(b) = 0 then
                    READY <= '1';
                  else
                    power <= exponent(a) - exponent(b) + 1023;
                    residual <= resize(fraction(a), 64);
                    divisor <= resize(fraction(b), 64);
                    phase <= DIVIDE;
                  end if;
                when "100" =>
                  if exponent(a) = 0 or a(63) = '1' then
                    READY <= '1';
                  else
                    sign_q <= '0';
                    power <= (exponent(a) + 1023) / 2;
                    if a(52) = '1' then
                      radicand <= shift_left(resize(fraction(a), 112), 58);
                    else
                      radicand <= shift_left(resize(fraction(a), 112), 59);
                    end if;
                    phase <= ROOT;
                  end if;
                when others =>
                  if exponent(a) >= 1033 then
                    READY <= '1';
                  else
                    sign_q <= '0';
                    power <= 1024;
                    residual <= shift_right(shift_left(resize(fraction(a), 64), 11), 1032 - exponent(a));
                    mant <= unit_q;
                    count <= 10;
                    phase <= DECAY_SCALE;
                  end if;
              end case;
            end if;
          when ORDER_ADD =>
            if exponent(hi) = 0 then
              READY <= '1';
              phase <= IDLE;
            elsif exponent(lo) = 0 or exponent(hi) - exponent(lo) > 55 then
              result <= hi;
              READY <= '1';
              phase <= IDLE;
            else
              count <= exponent(hi) - exponent(lo);
              power <= exponent(hi);
              sign_q <= hi(63);
              aligned <= shift_left(resize(fraction(lo), 64), 3);
              phase <= ALIGN_ADD;
            end if;
          when ALIGN_ADD =>
            shifted := shift_right(aligned, count);
            if shift_left(shifted, count) /= aligned then shifted(0) := '1'; end if;
            aligned <= shifted;
            mant <= shift_left(resize(fraction(hi), 64), 3);
            phase <= ADD_DIGITS;
          when ADD_DIGITS =>
            if hi(63) = lo(63) then mant <= mant + aligned;
            else mant <= mant - aligned;
            end if;
            phase <= NORMALIZE;
          when PRODUCT =>
            partial := resize(product_q(108 downto 56), 61) + digit_product;
            product_q <= partial & product_q(55 downto 8);
            if count = 0 then phase <= PRODUCT_END;
            else count <= count - 1;
            end if;
          when PRODUCT_END =>
            mant <= resize(product_q(105 downto 50) & (or product_q(49 downto 0)), 64);
            phase <= NORMALIZE;
          when DIVIDE =>
            if residual >= divisor then
              digits <= digits(62 downto 0) & '1';
              residual <= shift_left(residual - divisor, 1);
            else
              digits <= digits(62 downto 0) & '0';
              residual <= shift_left(residual, 1);
            end if;
            if count = 0 then phase <= DIVIDE_END;
            else count <= count - 1;
            end if;
          when DIVIDE_END | ROOT_END =>
            mant <= digits;
            if residual /= 0 then mant(0) <= '1'; end if;
            phase <= NORMALIZE;
          when ROOT =>
            trial := digits(61 downto 0) & "01";
            pair_in := residual(61 downto 0) & radicand(111 downto 110);
            radicand <= shift_left(radicand, 2);
            if pair_in >= trial then
              residual <= pair_in - trial;
              digits <= digits(62 downto 0) & '1';
            else
              residual <= pair_in;
              digits <= digits(62 downto 0) & '0';
            end if;
            if count = 0 then phase <= ROOT_END;
            else count <= count - 1;
            end if;
          -- Keep the binary scale in the exponent so small sigmoid tails survive.
          -- Only the reduced argument and significand use Q10.54.
          when DECAY_SCALE =>
            step_value <= shift_left(step_q(1), count);
            if residual = 0 then phase <= NORMALIZE;
            else phase <= DECAY_SHIFT;
            end if;
          when DECAY_SHIFT =>
            if residual >= step_value then
              residual <= residual - step_value;
              power <= power - to_integer(shift_left(to_unsigned(1, 11), count));
            end if;
            if count /= 0 then
              count <= count - 1;
              phase <= DECAY_SCALE;
            else
              count <= 2;
              second <= '0';
              phase <= DECAY_TEST;
            end if;
          when DECAY_TEST =>
            step_value <= step_q(count);
            if residual = 0 then phase <= NORMALIZE;
            else phase <= DECAY_ROTATE;
            end if;
          when DECAY_ROTATE =>
            delta <= shift_right(mant, count);
            phase <= DECAY_APPLY;
          when DECAY_APPLY =>
            if residual >= step_value then
              residual <= residual - step_value;
              mant <= mant - delta;
            end if;
            second <= not second;
            if second = '0' then phase <= DECAY_ROTATE;
            elsif count = 54 then phase <= NORMALIZE;
            else
              count <= count + 1;
              phase <= DECAY_TEST;
            end if;
          when NORMALIZE =>
            if mant = 0 then
              READY <= '1';
              phase <= IDLE;
            elsif mant(56) = '1' then
              mant <= '0' & mant(63 downto 2) & (mant(1) or mant(0));
              power <= power + 1;
            elsif mant(55) = '0' then
              mant <= shift_left(mant, 1);
              power <= power - 1;
            else
              phase <= ROUND_DIGITS;
            end if;
          when ROUND_DIGITS =>
            if mant(2) = '1' and (mant(3) = '1' or mant(1 downto 0) /= 0) then
              mant <= mant + 8;
            end if;
            phase <= PACK;
          when PACK =>
            rounded_power := power;
            if mant(56) = '1' then rounded_power := rounded_power + 1; end if;
            if rounded_power > 2046 then
              result <= sign_q & "11111111110" & x"FFFFFFFFFFFFF";
            elsif rounded_power >= 1 then
              result <= sign_q & std_logic_vector(to_unsigned(rounded_power, 11)) & std_logic_vector(mant(54 downto 3));
            end if;
            READY <= '1';
            phase <= IDLE;
        end case;
      end if;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.accelerator_arithmetic_vhdl_pkg.all;
use work.accelerator_core_vhdl_pkg.all;

entity accelerator_controller is
  generic (
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4
    );
  port (
    -- GLOBAL
    CLK : in std_logic;
    RST : in std_logic;

    -- CONTROL
    START : in  std_logic;
    READY : out std_logic;

    W_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    W_IN_X_ENABLE : in std_logic;       -- for x in 0 to X-1

    W_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    W_OUT_X_ENABLE : out std_logic;     -- for x in 0 to X-1

    K_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    K_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    K_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    K_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    K_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    K_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    D_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    D_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    D_IN_M_ENABLE : in std_logic;       -- for m in 0 to M-1

    D_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    D_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    D_OUT_M_ENABLE : out std_logic;     -- for m in 0 to M-1

    U_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    U_IN_P_ENABLE : in std_logic;       -- for p in 0 to L-1

    U_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    U_OUT_P_ENABLE : out std_logic;     -- for p in 0 to L-1

    V_IN_L_ENABLE : in std_logic;       -- for l in 0 to L-1
    V_IN_S_ENABLE : in std_logic;       -- for s in 0 to S-1

    V_OUT_L_ENABLE : out std_logic;     -- for l in 0 to L-1
    V_OUT_S_ENABLE : out std_logic;     -- for s in 0 to S-1

    B_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    B_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    X_IN_ENABLE : in std_logic;         -- for x in 0 to X-1

    X_OUT_ENABLE : out std_logic;       -- for x in 0 to X-1

    R_IN_I_ENABLE : in std_logic;       -- for i in 0 to R-1 (read heads flow)
    R_IN_K_ENABLE : in std_logic;       -- for k in 0 to W-1

    R_OUT_I_ENABLE : out std_logic;     -- for i in 0 to R-1 (read heads flow)
    R_OUT_K_ENABLE : out std_logic;     -- for k in 0 to W-1

    RHO_IN_I_ENABLE : in std_logic;     -- for i in 0 to R-1 (read heads flow)
    RHO_IN_M_ENABLE : in std_logic;     -- for m in 0 to M-1

    RHO_OUT_I_ENABLE : out std_logic;   -- for i in 0 to R-1 (read heads flow)
    RHO_OUT_M_ENABLE : out std_logic;   -- for m in 0 to M-1

    XI_IN_ENABLE : in std_logic;        -- for s in 0 to S-1

    XI_OUT_ENABLE : out std_logic;      -- for s in 0 to S-1

    H_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    H_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    -- DATA
    SIZE_X_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_W_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_L_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_R_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_S_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);
    SIZE_M_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    W_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    D_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    K_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    U_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    V_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    B_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    X_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);
    R_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);
    RHO_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    XI_IN  : in std_logic_vector(DATA_SIZE-1 downto 0);
    H_IN   : in std_logic_vector(DATA_SIZE-1 downto 0);

    W_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    D_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    K_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    U_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    V_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);
    B_OUT : out std_logic_vector(DATA_SIZE-1 downto 0);

    H_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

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

  constant MAX_DIM : positive := 2**CONTROL_SIZE-1;
  type controller_fsm is (
    STARTER_STATE,
    INPUT_STATE,
    ADDRESS_STATE,
    READ_STATE,
    WAIT_MATH,
    CLEAR_STATE,
    WIDTH_STATE,
    WIDTH_NEXT,
    ROOT_STATE,
    RECIPROCAL,
    SCALE_STATE,
    SCORE_INIT,
    SCORE_TERM,
    SCORE_ADD,
    SCORE_NEXT,
    SCORE_SCALE,
    SCORE_STORE,
    SOFTMAX_INIT,
    SOFTMAX_MAX,
    SOFTMAX_DIFF,
    SOFTMAX_EXP,
    EXP_STORE,
    SOFTMAX_SUM,
    SOFTMAX_DIV,
    WEIGHT_STORE,
    NEURON_BIAS,
    INPUT_MUL,
    INPUT_ADD,
    INPUT_NEXT,
    HIDDEN_MUL,
    HIDDEN_ADD,
    HIDDEN_NEXT,
    INTERFACE_MUL,
    INTERFACE_ADD,
    INTERFACE_NEXT,
    CONTEXT_MUL,
    CONTEXT_WEIGHT,
    CONTEXT_ADD,
    CONTEXT_NEXT,
    ACTIVATE,
    SIGMOID_SUM,
    SIGMOID_DIV,
    OUTPUT_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_x : natural range 0 to MAX_DIM;
  signal len_w : natural range 0 to MAX_DIM;
  signal len_l : natural range 0 to MAX_DIM;
  signal len_r : natural range 0 to MAX_DIM;
  signal len_s : natural range 0 to MAX_DIM;
  signal len_m : natural range 0 to MAX_DIM;
  signal idx_i : natural range 0 to MAX_DIM;
  signal idx_j : natural range 0 to MAX_DIM;
  signal idx_k : natural range 0 to MAX_DIM;
  signal idx_l : natural range 0 to MAX_DIM;
  signal idx_m : natural range 0 to MAX_DIM;
  signal idx_p : natural range 0 to MAX_DIM;
  signal idx_s : natural range 0 to MAX_DIM;
  signal count_w : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_w_1 : natural range 0 to MAX_DIM;
  signal count_k : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_k_1 : natural range 0 to MAX_DIM;
  signal pos_k_2 : natural range 0 to MAX_DIM;
  signal count_d : natural range 0 to MAX_DIM*MAX_DIM*MAX_DIM;
  signal pos_d_1 : natural range 0 to MAX_DIM;
  signal pos_d_2 : natural range 0 to MAX_DIM;
  signal count_u : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_u_1 : natural range 0 to MAX_DIM;
  signal count_v : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_v_1 : natural range 0 to MAX_DIM;
  signal count_b : natural range 0 to MAX_DIM;
  signal count_x : natural range 0 to MAX_DIM;
  signal count_r : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_r_1 : natural range 0 to MAX_DIM;
  signal count_rho : natural range 0 to MAX_DIM*MAX_DIM;
  signal pos_rho_1 : natural range 0 to MAX_DIM;
  signal count_xi : natural range 0 to MAX_DIM;
  signal count_h : natural range 0 to MAX_DIM;

  signal numerator : ann_word;
  signal scale_factor : ann_word;
  signal max_score : ann_word;
  signal normalizer : ann_word;
  signal acc_score : ann_word;
  signal activation : ann_word;
  signal w_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal k_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal d_buf : ann_buffer(0 to MAX_DIM*MAX_DIM*MAX_DIM-1);
  signal u_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal v_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal b_buf : ann_buffer(0 to MAX_DIM-1);
  signal x_buf : ann_buffer(0 to MAX_DIM-1);
  signal r_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal rho_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal xi_buf : ann_buffer(0 to MAX_DIM-1);
  signal h_buf : ann_buffer(0 to MAX_DIM-1);
  signal scores_buf : ann_buffer(0 to MAX_DIM*MAX_DIM-1);
  signal limit_k : natural range 0 to MAX_DIM**3;
  signal limit_d : natural range 0 to MAX_DIM**3;
  signal limit_w : natural range 0 to MAX_DIM**2;
  signal limit_u : natural range 0 to MAX_DIM**2;
  signal limit_v : natural range 0 to MAX_DIM**2;
  signal limit_r : natural range 0 to MAX_DIM**2;
  signal limit_rho : natural range 0 to MAX_DIM**2;
  signal resume_state, after_read : controller_fsm;
  signal operand_a, operand_b, math_result : ann_word;
  signal operation : std_logic_vector(2 downto 0);
  signal math_start, math_ready : std_logic;
  signal head_pos : natural range 0 to MAX_DIM*MAX_DIM-1;
  signal w_q : ann_word;
  signal load_w : boolean;
  signal k_q : ann_word;
  signal load_k : boolean;
  signal d_q : ann_word;
  signal load_d : boolean;
  signal u_q : ann_word;
  signal load_u : boolean;
  signal v_q : ann_word;
  signal load_v : boolean;
  signal b_q : ann_word;
  signal load_b : boolean;
  signal x_q : ann_word;
  signal load_x : boolean;
  signal r_q : ann_word;
  signal load_r : boolean;
  signal rho_q : ann_word;
  signal load_rho : boolean;
  signal xi_q : ann_word;
  signal load_xi : boolean;
  signal h_q : ann_word;
  signal load_h : boolean;
  signal scores_q : ann_word;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  load_w <= state = INPUT_STATE and count_w < limit_w and W_IN_X_ENABLE = '1' and (W_IN_L_ENABLE = '1' or pos_w_1 /= 0);
  load_k <= state = INPUT_STATE and count_k < limit_k and K_IN_K_ENABLE = '1' and (K_IN_I_ENABLE = '1' or pos_k_1 /= 0 or pos_k_2 /= 0) and (K_IN_L_ENABLE = '1' or pos_k_2 /= 0);
  load_d <= state = INPUT_STATE and count_d < limit_d and D_IN_M_ENABLE = '1' and (D_IN_I_ENABLE = '1' or pos_d_1 /= 0 or pos_d_2 /= 0) and (D_IN_L_ENABLE = '1' or pos_d_2 /= 0);
  load_u <= state = INPUT_STATE and count_u < limit_u and U_IN_P_ENABLE = '1' and (U_IN_L_ENABLE = '1' or pos_u_1 /= 0);
  load_v <= state = INPUT_STATE and count_v < limit_v and V_IN_S_ENABLE = '1' and (V_IN_L_ENABLE = '1' or pos_v_1 /= 0);
  load_b <= state = INPUT_STATE and count_b < len_l and B_IN_ENABLE = '1';
  load_x <= state = INPUT_STATE and count_x < len_x and X_IN_ENABLE = '1';
  load_r <= state = INPUT_STATE and count_r < limit_r and R_IN_K_ENABLE = '1' and (R_IN_I_ENABLE = '1' or pos_r_1 /= 0);
  load_rho <= state = INPUT_STATE and count_rho < limit_rho and RHO_IN_M_ENABLE = '1' and (RHO_IN_I_ENABLE = '1' or pos_rho_1 /= 0);
  load_xi <= state = INPUT_STATE and count_xi < len_s and XI_IN_ENABLE = '1';
  load_h <= state = INPUT_STATE and count_h < len_l and H_IN_ENABLE = '1';

  arithmetic : entity work.accelerator_ann_arithmetic
    port map (CLK => CLK, RST => RST, START => math_start, op => operation,
              a => operand_a, b => operand_b, result => math_result, READY => math_ready);

  -- Do not reset RAM contents. INPUT_STATE fills every addressed word before use.
  buffers : process(CLK)
  begin
    if rising_edge(CLK) then
      head_pos <= idx_i*len_l + idx_l;
      if load_w then w_buf(count_w) <= W_IN; end if;
      if load_k then k_buf(count_k) <= K_IN; end if;
      if load_d then d_buf(count_d) <= D_IN; end if;
      if load_u then u_buf(count_u) <= U_IN; end if;
      if load_v then v_buf(count_v) <= V_IN; end if;
      if load_b then b_buf(count_b) <= B_IN; end if;
      if load_x then x_buf(count_x) <= X_IN; end if;
      if load_r then r_buf(count_r) <= R_IN; end if;
      if load_rho then rho_buf(count_rho) <= RHO_IN; end if;
      if load_xi then xi_buf(count_xi) <= XI_IN; end if;
      if load_h then h_buf(count_h) <= H_IN; end if;
      if state = SCORE_STORE or state = EXP_STORE or state = WEIGHT_STORE then scores_buf(head_pos) <= math_result; end if;

      w_q <= w_buf(idx_l*len_x + idx_j);
      k_q <= k_buf(head_pos*len_w + idx_k);
      d_q <= d_buf(head_pos*len_m + idx_m);
      u_q <= u_buf(idx_l*len_l + idx_p);
      v_q <= v_buf(idx_l*len_s + idx_s);
      b_q <= b_buf(idx_l);
      x_q <= x_buf(idx_j);
      r_q <= r_buf(idx_i*len_w + idx_k);
      rho_q <= rho_buf(idx_i*len_m + idx_m);
      xi_q <= xi_buf(idx_s);
      h_q <= h_buf(idx_p);
      scores_q <= scores_buf(head_pos);
    end if;
  end process;

  ctrl_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      state <= STARTER_STATE;
      math_start <= '0';
      READY <= '0';
      W_OUT_L_ENABLE <= '0';
      W_OUT_X_ENABLE <= '0';
      K_OUT_I_ENABLE <= '0';
      K_OUT_L_ENABLE <= '0';
      K_OUT_K_ENABLE <= '0';
      D_OUT_I_ENABLE <= '0';
      D_OUT_L_ENABLE <= '0';
      D_OUT_M_ENABLE <= '0';
      U_OUT_L_ENABLE <= '0';
      U_OUT_P_ENABLE <= '0';
      V_OUT_L_ENABLE <= '0';
      V_OUT_S_ENABLE <= '0';
      B_OUT_ENABLE <= '0';
      X_OUT_ENABLE <= '0';
      R_OUT_I_ENABLE <= '0';
      R_OUT_K_ENABLE <= '0';
      RHO_OUT_I_ENABLE <= '0';
      RHO_OUT_M_ENABLE <= '0';
      XI_OUT_ENABLE <= '0';
      H_OUT_ENABLE <= '0';
      W_OUT <= ZERO_DATA;
      D_OUT <= ZERO_DATA;
      K_OUT <= ZERO_DATA;
      U_OUT <= ZERO_DATA;
      V_OUT <= ZERO_DATA;
      B_OUT <= ZERO_DATA;
      H_OUT <= ZERO_DATA;
      idx_i <= 0;
      idx_j <= 0;
      idx_k <= 0;
      idx_l <= 0;
      idx_m <= 0;
      idx_p <= 0;
      idx_s <= 0;
      len_x <= 0;
      len_w <= 0;
      len_l <= 0;
      len_r <= 0;
      len_s <= 0;
      len_m <= 0;
      count_w <= 0;
      pos_w_1 <= 0;
      count_k <= 0;
      pos_k_1 <= 0;
      pos_k_2 <= 0;
      count_d <= 0;
      pos_d_1 <= 0;
      pos_d_2 <= 0;
      count_u <= 0;
      pos_u_1 <= 0;
      count_v <= 0;
      pos_v_1 <= 0;
      count_b <= 0;
      count_x <= 0;
      count_r <= 0;
      pos_r_1 <= 0;
      count_rho <= 0;
      pos_rho_1 <= 0;
      count_xi <= 0;
      count_h <= 0;
    elsif rising_edge(CLK) then
      math_start <= '0';
      READY <= '0';
      W_OUT_L_ENABLE <= '0';
      W_OUT_X_ENABLE <= '0';
      K_OUT_I_ENABLE <= '0';
      K_OUT_L_ENABLE <= '0';
      K_OUT_K_ENABLE <= '0';
      D_OUT_I_ENABLE <= '0';
      D_OUT_L_ENABLE <= '0';
      D_OUT_M_ENABLE <= '0';
      U_OUT_L_ENABLE <= '0';
      U_OUT_P_ENABLE <= '0';
      V_OUT_L_ENABLE <= '0';
      V_OUT_S_ENABLE <= '0';
      B_OUT_ENABLE <= '0';
      X_OUT_ENABLE <= '0';
      R_OUT_I_ENABLE <= '0';
      R_OUT_K_ENABLE <= '0';
      RHO_OUT_I_ENABLE <= '0';
      RHO_OUT_M_ENABLE <= '0';
      XI_OUT_ENABLE <= '0';
      H_OUT_ENABLE <= '0';
      case state is

        when STARTER_STATE =>
          if (START = '1') then
            limit_k <= to_integer(unsigned(SIZE_R_IN))*to_integer(unsigned(SIZE_L_IN))*to_integer(unsigned(SIZE_W_IN));
            limit_d <= to_integer(unsigned(SIZE_R_IN))*to_integer(unsigned(SIZE_L_IN))*to_integer(unsigned(SIZE_M_IN));
            limit_w <= to_integer(unsigned(SIZE_L_IN))*to_integer(unsigned(SIZE_X_IN));
            limit_u <= to_integer(unsigned(SIZE_L_IN))*to_integer(unsigned(SIZE_L_IN));
            limit_v <= to_integer(unsigned(SIZE_L_IN))*to_integer(unsigned(SIZE_S_IN));
            limit_r <= to_integer(unsigned(SIZE_R_IN))*to_integer(unsigned(SIZE_W_IN));
            limit_rho <= to_integer(unsigned(SIZE_R_IN))*to_integer(unsigned(SIZE_M_IN));
            len_x <= to_integer(unsigned(SIZE_X_IN));
            len_w <= to_integer(unsigned(SIZE_W_IN));
            len_l <= to_integer(unsigned(SIZE_L_IN));
            len_r <= to_integer(unsigned(SIZE_R_IN));
            len_s <= to_integer(unsigned(SIZE_S_IN));
            len_m <= to_integer(unsigned(SIZE_M_IN));
            idx_i <= 0;
            idx_j <= 0;
            idx_k <= 0;
            idx_l <= 0;
            idx_m <= 0;
            idx_p <= 0;
            idx_s <= 0;
            if (to_integer(unsigned(SIZE_X_IN)) = 0 or to_integer(unsigned(SIZE_W_IN)) = 0 or to_integer(unsigned(SIZE_L_IN)) = 0 or to_integer(unsigned(SIZE_R_IN)) = 0 or to_integer(unsigned(SIZE_S_IN)) = 0 or to_integer(unsigned(SIZE_M_IN)) = 0) then
              READY <= '1';
            else
              count_w <= 0;
              pos_w_1 <= 0;
              W_OUT_L_ENABLE <= '1';
              W_OUT_X_ENABLE <= '1';
              count_k <= 0;
              pos_k_1 <= 0;
              pos_k_2 <= 0;
              K_OUT_I_ENABLE <= '1';
              K_OUT_L_ENABLE <= '1';
              K_OUT_K_ENABLE <= '1';
              count_d <= 0;
              pos_d_1 <= 0;
              pos_d_2 <= 0;
              D_OUT_I_ENABLE <= '1';
              D_OUT_L_ENABLE <= '1';
              D_OUT_M_ENABLE <= '1';
              count_u <= 0;
              pos_u_1 <= 0;
              U_OUT_L_ENABLE <= '1';
              U_OUT_P_ENABLE <= '1';
              count_v <= 0;
              pos_v_1 <= 0;
              V_OUT_L_ENABLE <= '1';
              V_OUT_S_ENABLE <= '1';
              count_b <= 0;
              B_OUT_ENABLE <= '1';
              count_x <= 0;
              X_OUT_ENABLE <= '1';
              count_r <= 0;
              pos_r_1 <= 0;
              R_OUT_I_ENABLE <= '1';
              R_OUT_K_ENABLE <= '1';
              count_rho <= 0;
              pos_rho_1 <= 0;
              RHO_OUT_I_ENABLE <= '1';
              RHO_OUT_M_ENABLE <= '1';
              count_xi <= 0;
              XI_OUT_ENABLE <= '1';
              count_h <= 0;
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if load_w then
            count_w <= count_w + 1;
            W_OUT <= W_IN;
            if (count_w + 1 < limit_w) then
              if (pos_w_1 + 1 = len_x) then
                W_OUT_L_ENABLE <= '1';
              end if;
              W_OUT_X_ENABLE <= '1';
            end if;
            if (pos_w_1 + 1 = len_x) then
              pos_w_1 <= 0;
            else
              pos_w_1 <= pos_w_1 + 1;
            end if;
          end if;
          if load_k then
            count_k <= count_k + 1;
            K_OUT <= K_IN;
            if (count_k + 1 < limit_k) then
              if (pos_k_1 + 1 = len_l and pos_k_2 + 1 = len_w) then
                K_OUT_I_ENABLE <= '1';
              end if;
              if (pos_k_2 + 1 = len_w) then
                K_OUT_L_ENABLE <= '1';
              end if;
              K_OUT_K_ENABLE <= '1';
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
            D_OUT <= D_IN;
            if (count_d + 1 < limit_d) then
              if (pos_d_1 + 1 = len_l and pos_d_2 + 1 = len_m) then
                D_OUT_I_ENABLE <= '1';
              end if;
              if (pos_d_2 + 1 = len_m) then
                D_OUT_L_ENABLE <= '1';
              end if;
              D_OUT_M_ENABLE <= '1';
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
            U_OUT <= U_IN;
            if (count_u + 1 < limit_u) then
              if (pos_u_1 + 1 = len_l) then
                U_OUT_L_ENABLE <= '1';
              end if;
              U_OUT_P_ENABLE <= '1';
            end if;
            if (pos_u_1 + 1 = len_l) then
              pos_u_1 <= 0;
            else
              pos_u_1 <= pos_u_1 + 1;
            end if;
          end if;
          if load_v then
            count_v <= count_v + 1;
            V_OUT <= V_IN;
            if (count_v + 1 < limit_v) then
              if (pos_v_1 + 1 = len_s) then
                V_OUT_L_ENABLE <= '1';
              end if;
              V_OUT_S_ENABLE <= '1';
            end if;
            if (pos_v_1 + 1 = len_s) then
              pos_v_1 <= 0;
            else
              pos_v_1 <= pos_v_1 + 1;
            end if;
          end if;
          if load_b then
            count_b <= count_b + 1;
            B_OUT <= B_IN;
            if (count_b + 1 < len_l) then
              B_OUT_ENABLE <= '1';
            end if;
          end if;
          if load_x then
            count_x <= count_x + 1;
            if (count_x + 1 < len_x) then
              X_OUT_ENABLE <= '1';
            end if;
          end if;
          if load_r then
            count_r <= count_r + 1;
            if (count_r + 1 < limit_r) then
              if (pos_r_1 + 1 = len_w) then
                R_OUT_I_ENABLE <= '1';
              end if;
              R_OUT_K_ENABLE <= '1';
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
                RHO_OUT_I_ENABLE <= '1';
              end if;
              RHO_OUT_M_ENABLE <= '1';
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
              XI_OUT_ENABLE <= '1';
            end if;
          end if;
          if load_h then
            count_h <= count_h + 1;
          end if;
          if (count_w = limit_w and count_k = limit_k and count_d = limit_d and count_u = limit_u and count_v = limit_v and count_b = len_l and count_x = len_x and count_r = limit_r and count_rho = limit_rho and count_xi = len_s and count_h = len_l) then
            state <= CLEAR_STATE;
          end if;


        -- Register the head offset, then read all operand RAMs synchronously.
        when ADDRESS_STATE =>
          state <= READ_STATE;

        when READ_STATE =>
          state <= after_read;

        -- The arithmetic unit holds the result until the next request.
        when WAIT_MATH =>
          if (math_ready = '1') then
            state <= resume_state;
          end if;

        -- Build 1 / sqrt(W) once per frame.
        when CLEAR_STATE =>
          acc_score <= ZERO_DATA;
          state <= WIDTH_STATE;

        when WIDTH_STATE =>
          operand_a <= acc_score;
          operand_b <= ONE_DATA;
          operation <= "000";
          math_start <= '1';
          resume_state <= WIDTH_NEXT;
          state <= WAIT_MATH;

        when WIDTH_NEXT =>
          acc_score <= math_result;
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            state <= ROOT_STATE;
          else
            idx_k <= idx_k + 1;
            state <= WIDTH_STATE;
          end if;

        when ROOT_STATE =>
          operand_a <= math_result;
          operand_b <= ZERO_DATA;
          operation <= "100";
          math_start <= '1';
          resume_state <= RECIPROCAL;
          state <= WAIT_MATH;

        when RECIPROCAL =>
          operand_a <= ONE_DATA;
          operand_b <= math_result;
          operation <= "011";
          math_start <= '1';
          resume_state <= SCALE_STATE;
          state <= WAIT_MATH;

        when SCALE_STATE =>
          scale_factor <= math_result;
          state <= SCORE_INIT;

        -- Compute each dot product before scaling it.
        when SCORE_INIT =>
          acc_score <= ZERO_DATA;
          after_read <= SCORE_TERM;
          state <= ADDRESS_STATE;

        when SCORE_TERM =>
          operand_a <= k_q;
          operand_b <= r_q;
          operation <= "010";
          math_start <= '1';
          resume_state <= SCORE_ADD;
          state <= WAIT_MATH;

        when SCORE_ADD =>
          operand_a <= acc_score;
          operand_b <= math_result;
          operation <= "000";
          math_start <= '1';
          resume_state <= SCORE_NEXT;
          state <= WAIT_MATH;

        when SCORE_NEXT =>
          acc_score <= math_result;
          if (idx_k + 1 = len_w) then
            idx_k <= 0;
            state <= SCORE_SCALE;
          else
            idx_k <= idx_k + 1;
            after_read <= SCORE_TERM;
            state <= ADDRESS_STATE;
          end if;

        when SCORE_SCALE =>
          operand_a <= math_result;
          operand_b <= scale_factor;
          operation <= "010";
          math_start <= '1';
          resume_state <= SCORE_STORE;
          state <= WAIT_MATH;

        when SCORE_STORE =>
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              after_read <= SOFTMAX_INIT;
              state <= ADDRESS_STATE;
            else
              idx_i <= idx_i + 1;
              state <= SCORE_INIT;
            end if;
          else
            idx_l <= idx_l + 1;
            state <= SCORE_INIT;
          end if;

        -- Normalize over positions, independently for each head.
        when SOFTMAX_INIT =>
          max_score <= scores_q;
          normalizer <= ZERO_DATA;
          state <= SOFTMAX_MAX;

        when SOFTMAX_MAX =>
          if (fp_less(max_score, scores_q)) then
            max_score <= scores_q;
          end if;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            after_read <= SOFTMAX_DIFF;
            state <= ADDRESS_STATE;
          else
            idx_l <= idx_l + 1;
            after_read <= SOFTMAX_MAX;
            state <= ADDRESS_STATE;
          end if;

        when SOFTMAX_DIFF =>
          operand_a <= max_score;
          operand_b <= scores_q;
          operation <= "001";
          math_start <= '1';
          resume_state <= SOFTMAX_EXP;
          state <= WAIT_MATH;

        when SOFTMAX_EXP =>
          operand_a <= math_result;
          operand_b <= ZERO_DATA;
          operation <= "101";
          math_start <= '1';
          resume_state <= EXP_STORE;
          state <= WAIT_MATH;

        when EXP_STORE =>
          operand_a <= normalizer;
          operand_b <= math_result;
          operation <= "000";
          math_start <= '1';
          resume_state <= SOFTMAX_SUM;
          state <= WAIT_MATH;

        when SOFTMAX_SUM =>
          normalizer <= math_result;
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            after_read <= SOFTMAX_DIV;
            state <= ADDRESS_STATE;
          else
            idx_l <= idx_l + 1;
            after_read <= SOFTMAX_DIFF;
            state <= ADDRESS_STATE;
          end if;

        when SOFTMAX_DIV =>
          operand_a <= scores_q;
          operand_b <= normalizer;
          operation <= "011";
          math_start <= '1';
          resume_state <= WEIGHT_STORE;
          state <= WAIT_MATH;

        when WEIGHT_STORE =>
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              after_read <= NEURON_BIAS;
              state <= ADDRESS_STATE;
            else
              idx_i <= idx_i + 1;
              after_read <= SOFTMAX_INIT;
              state <= ADDRESS_STATE;
            end if;
          else
            idx_l <= idx_l + 1;
            after_read <= SOFTMAX_DIV;
            state <= ADDRESS_STATE;
          end if;

        -- Accumulate bias, input, recurrent, interface and weighted context terms.
        when NEURON_BIAS =>
          activation <= b_q;
          state <= INPUT_MUL;

        when INPUT_MUL =>
          operand_a <= w_q;
          operand_b <= x_q;
          operation <= "010";
          math_start <= '1';
          resume_state <= INPUT_ADD;
          state <= WAIT_MATH;

        when INPUT_ADD =>
          operand_a <= activation;
          operand_b <= math_result;
          operation <= "000";
          math_start <= '1';
          resume_state <= INPUT_NEXT;
          state <= WAIT_MATH;

        when INPUT_NEXT =>
          activation <= math_result;
          if (idx_j + 1 = len_x) then
            idx_j <= 0;
            after_read <= HIDDEN_MUL;
            state <= ADDRESS_STATE;
          else
            idx_j <= idx_j + 1;
            after_read <= INPUT_MUL;
            state <= ADDRESS_STATE;
          end if;

        when HIDDEN_MUL =>
          operand_a <= u_q;
          operand_b <= h_q;
          operation <= "010";
          math_start <= '1';
          resume_state <= HIDDEN_ADD;
          state <= WAIT_MATH;

        when HIDDEN_ADD =>
          operand_a <= activation;
          operand_b <= math_result;
          operation <= "000";
          math_start <= '1';
          resume_state <= HIDDEN_NEXT;
          state <= WAIT_MATH;

        when HIDDEN_NEXT =>
          activation <= math_result;
          if (idx_p + 1 = len_l) then
            idx_p <= 0;
            after_read <= INTERFACE_MUL;
            state <= ADDRESS_STATE;
          else
            idx_p <= idx_p + 1;
            after_read <= HIDDEN_MUL;
            state <= ADDRESS_STATE;
          end if;

        when INTERFACE_MUL =>
          operand_a <= v_q;
          operand_b <= xi_q;
          operation <= "010";
          math_start <= '1';
          resume_state <= INTERFACE_ADD;
          state <= WAIT_MATH;

        when INTERFACE_ADD =>
          operand_a <= activation;
          operand_b <= math_result;
          operation <= "000";
          math_start <= '1';
          resume_state <= INTERFACE_NEXT;
          state <= WAIT_MATH;

        when INTERFACE_NEXT =>
          activation <= math_result;
          if (idx_s + 1 = len_s) then
            idx_s <= 0;
            after_read <= CONTEXT_MUL;
            state <= ADDRESS_STATE;
          else
            idx_s <= idx_s + 1;
            after_read <= INTERFACE_MUL;
            state <= ADDRESS_STATE;
          end if;

        when CONTEXT_MUL =>
          operand_a <= d_q;
          operand_b <= rho_q;
          operation <= "010";
          math_start <= '1';
          resume_state <= CONTEXT_WEIGHT;
          state <= WAIT_MATH;

        when CONTEXT_WEIGHT =>
          operand_a <= scores_q;
          operand_b <= math_result;
          operation <= "010";
          math_start <= '1';
          resume_state <= CONTEXT_ADD;
          state <= WAIT_MATH;

        when CONTEXT_ADD =>
          operand_a <= activation;
          operand_b <= math_result;
          operation <= "000";
          math_start <= '1';
          resume_state <= CONTEXT_NEXT;
          state <= WAIT_MATH;

        when CONTEXT_NEXT =>
          activation <= math_result;
          if (idx_m + 1 = len_m) then
            idx_m <= 0;
            if (idx_i + 1 = len_r) then
              idx_i <= 0;
              state <= ACTIVATE;
            else
              idx_i <= idx_i + 1;
              after_read <= CONTEXT_MUL;
              state <= ADDRESS_STATE;
            end if;
          else
            idx_m <= idx_m + 1;
            after_read <= CONTEXT_MUL;
            state <= ADDRESS_STATE;
          end if;

        -- Stable sigmoid using exp(-abs(activation)).
        when ACTIVATE =>
          operand_a <= activation;
          operand_b <= ZERO_DATA;
          operation <= "101";
          math_start <= '1';
          resume_state <= SIGMOID_SUM;
          state <= WAIT_MATH;

        when SIGMOID_SUM =>
          if (activation(63) = '1') then
            numerator <= math_result;
          else
            numerator <= ONE_DATA;
          end if;
          operand_a <= ONE_DATA;
          operand_b <= math_result;
          operation <= "000";
          math_start <= '1';
          resume_state <= SIGMOID_DIV;
          state <= WAIT_MATH;

        when SIGMOID_DIV =>
          operand_a <= numerator;
          operand_b <= math_result;
          operation <= "011";
          math_start <= '1';
          resume_state <= OUTPUT_STATE;
          state <= WAIT_MATH;

        when OUTPUT_STATE =>
          H_OUT <= math_result;
          H_OUT_ENABLE <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            READY <= '1';
            state <= STARTER_STATE;
          else
            idx_l <= idx_l + 1;
            after_read <= NEURON_BIAS;
            state <= ADDRESS_STATE;
          end if;

        when others => state <= STARTER_STATE;
      end case;
    end if;
  end process;
end architecture;
