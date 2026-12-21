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
--              Peripheral-ANN for MPSoC                                      --
--              Artificial Neural Network for MPSoC                           --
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

entity model_pu is
  generic (
    -- SYSTEM-SIZE
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;

    -- FUNCTIONALITY
    ENABLE_ACCELERATOR_TOP : boolean := false
    );
  port (
    -- GLOBAL
    CLK : in std_logic;
    RST : in std_logic;

    -- CONTROL
    START : in  std_logic;
    READY : out std_logic
    );
end entity;

architecture model_pu_architecture of model_pu is
begin
  -- Control-only entry point. Run one zero-input neuron when enabled.
  enabled : if ENABLE_ACCELERATOR_TOP generate
    core : entity work.model_controller
      generic map (DATA_SIZE => DATA_SIZE, CONTROL_SIZE => CONTROL_SIZE)
      port map (
        CLK => CLK,
        RST => RST,
        START => START,
        READY => READY,
        W_IN_L_ENABLE => '1',
        W_IN_X_ENABLE => '1',
        W_OUT_L_ENABLE => open,
        W_OUT_X_ENABLE => open,
        K_IN_I_ENABLE => '1',
        K_IN_L_ENABLE => '1',
        K_IN_K_ENABLE => '1',
        K_OUT_I_ENABLE => open,
        K_OUT_L_ENABLE => open,
        K_OUT_K_ENABLE => open,
        D_IN_I_ENABLE => '1',
        D_IN_L_ENABLE => '1',
        D_IN_M_ENABLE => '1',
        D_OUT_I_ENABLE => open,
        D_OUT_L_ENABLE => open,
        D_OUT_M_ENABLE => open,
        U_IN_L_ENABLE => '1',
        U_IN_P_ENABLE => '1',
        U_OUT_L_ENABLE => open,
        U_OUT_P_ENABLE => open,
        V_IN_L_ENABLE => '1',
        V_IN_S_ENABLE => '1',
        V_OUT_L_ENABLE => open,
        V_OUT_S_ENABLE => open,
        B_IN_ENABLE => '1',
        B_OUT_ENABLE => open,
        X_IN_ENABLE => '1',
        X_OUT_ENABLE => open,
        R_IN_I_ENABLE => '1',
        R_IN_K_ENABLE => '1',
        R_OUT_I_ENABLE => open,
        R_OUT_K_ENABLE => open,
        RHO_IN_I_ENABLE => '1',
        RHO_IN_M_ENABLE => '1',
        RHO_OUT_I_ENABLE => open,
        RHO_OUT_M_ENABLE => open,
        XI_IN_ENABLE => '1',
        XI_OUT_ENABLE => open,
        H_IN_ENABLE => '1',
        H_OUT_ENABLE => open,
        SIZE_X_IN => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        SIZE_W_IN => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        SIZE_L_IN => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        SIZE_R_IN => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        SIZE_S_IN => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        SIZE_M_IN => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        W_IN => (others => '0'),
        D_IN => (others => '0'),
        K_IN => (others => '0'),
        U_IN => (others => '0'),
        V_IN => (others => '0'),
        B_IN => (others => '0'),
        X_IN => (others => '0'),
        R_IN => (others => '0'),
        RHO_IN => (others => '0'),
        XI_IN => (others => '0'),
        H_IN => (others => '0'),
        W_OUT => open,
        D_OUT => open,
        K_OUT => open,
        U_OUT => open,
        V_OUT => open,
        B_OUT => open,
        H_OUT => open
        );
  else generate
    READY <= '0';
  end generate;
end architecture;

-- PU register interface. Byte addresses, little-endian lanes, 32-bit words.
-- 00/04  Scalar operands A/B. 10 returns the low 16 bits of A +/- B.
-- 08     Command strobes: bit 0 start, 1 subtract, 2 select ANN, 3 acknowledge, 4 abort.
-- 0C     Status: bit 0 done (IRQ), 1 busy, 2 Y valid. Acknowledge is accepted when idle.
-- 14     X,W,L,R,S,M dimensions in consecutive nibbles, least significant first.
-- 18     Push one sample per selected input. 1C holds pending requests until pushed.
-- 24     Output index (bits 3:0) and number of captured words (bits 11:8).
-- 28/2C  Selected Y, low word first. Defaults to the last word received.
-- H_OUT_ENABLE qualifies output only. Count the L hidden inputs separately.
-- 30..84 W,K,U,V,D,B,X,R,RHO,XI,H samples, two words each. Push and request bits use this order.
-- The bus adapter checks alignment. Invalid addresses and writes to read-only words fail.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity model_pu_registers is
  generic (
    ENABLE_ACCELERATOR_TOP : boolean := true
    );
  port (
    clk, rst_n, access_en, wr : in std_logic;
    addr, wdata : in std_logic_vector(31 downto 0);
    strb : in std_logic_vector(3 downto 0);
    rdata : out std_logic_vector(31 downto 0);
    error, irq : out std_logic
    );
end entity;

architecture model_pu_registers_architecture of model_pu_registers is
  subtype word_t is std_logic_vector(31 downto 0);
  type sample_array is array (0 to 10) of std_logic_vector(63 downto 0);
  signal lhs, rhs, sizes, mask, data : word_t;
  signal samples : sample_array;
  type result_array is array (0 to 14) of std_logic_vector(63 downto 0);
  signal results : result_array;
  signal y_index, y_count : natural range 0 to 15;
  signal sizes_valid : boolean;
  signal operand_a, operand_b, sum, y_sample, y_out : std_logic_vector(63 downto 0);
  signal value : std_logic_vector(15 downto 0);
  signal h_left : unsigned(3 downto 0);
  signal pending, push, req : std_logic_vector(10 downto 0);
  signal start_alu, start_ann, running_ann, abort_op, subtract, busy, done, valid : std_logic;
  signal core_rst_n, ready_ann, ready_alu, y_valid : std_logic;
  signal slot : integer range 0 to 10;
  signal sample_sel : boolean;
begin
  irq <= done;
  req(10) <= '1' when h_left /= 0 and push(10) = '0' else '0';
  core_rst_n <= rst_n and not abort_op;
  y_sample <= results(y_index) when y_index < y_count else (others => '0');
  sizes_valid <= sizes(3 downto 0) /= x"0" and sizes(7 downto 4) /= x"0" and
                 sizes(11 downto 8) /= x"0" and sizes(15 downto 12) /= x"0" and
                 sizes(19 downto 16) /= x"0" and sizes(23 downto 20) /= x"0";
  lanes : for i in 0 to 3 generate
    mask(8*i+7 downto 8*i) <= (others => strb(i));
  end generate;
  data <= wdata and mask;
  sample_sel <= unsigned(addr) >= 16#30# and unsigned(addr) < 16#88#;
  slot <= to_integer(unsigned(addr(7 downto 3))) - 6 when
          unsigned(addr) >= 16#30# and unsigned(addr) < 16#88# else 0;

  decode : process(all)
  begin
    error <= addr(1) or addr(0);
    rdata <= (others => '0');
    case addr is
      when x"00000000" => rdata <= lhs;
      when x"00000004" => rdata <= rhs;
      when x"00000008" =>
        error <= not wr or (data(0) and busy);
        if (not ENABLE_ACCELERATOR_TOP or not sizes_valid) and data(0) = '1' and data(2) = '1' then
          error <= '1';
        end if;
      when x"0000000C" => rdata(2 downto 0) <= valid & busy & done; error <= wr;
      when x"00000010" => rdata(15 downto 0) <= value; error <= wr;
      when x"00000014" => rdata <= sizes; error <= wr and busy;
      when x"00000018" => error <= not wr or not running_ann or not busy;
      when x"0000001C" => rdata(10 downto 0) <= pending; error <= wr;
      when x"00000024" =>
        rdata(3 downto 0) <= std_logic_vector(to_unsigned(y_index, 4));
        rdata(11 downto 8) <= std_logic_vector(to_unsigned(y_count, 4));
        if wr = '1' then
          error <= busy;
          if strb(0) = '1' and unsigned(data(3 downto 0)) >= y_count then error <= '1'; end if;
        end if;
      when x"00000028" => rdata <= y_sample(31 downto 0); error <= wr;
      when x"0000002C" => rdata <= y_sample(63 downto 32); error <= wr;
      when others =>
        if sample_sel then
          if addr(2) = '1' then
            rdata <= samples(slot)(63 downto 32);
          else
            rdata <= samples(slot)(31 downto 0);
          end if;
        else
          error <= '1';
        end if;
    end case;
  end process;

  registers : process(clk, rst_n)
  begin
    if rst_n = '0' then
      h_left <= (others => '0');
      lhs <= (others => '0');
      rhs <= (others => '0');
      sizes <= x"00222222";
      value <= (others => '0');
      y_count <= 0;
      y_index <= 0;
      samples <= (others => (others => '0'));
      pending <= (others => '0');
      push <= (others => '0');
      start_alu <= '0';
      start_ann <= '0';
      running_ann <= '0';
      abort_op <= '0';
      subtract <= '0';
      busy <= '0';
      done <= '0';
      valid <= '0';
    elsif rising_edge(clk) then
      start_alu <= '0';
      start_ann <= '0';
      abort_op <= '0';
      push <= (others => '0');

      if busy = '1' and running_ann = '1' then
        pending <= pending or req;
        if push(10) = '1' and h_left /= 0 then h_left <= h_left - 1; end if;
        if y_valid = '1' then
          results(y_count) <= y_out;
          y_index <= y_count;
          y_count <= y_count + 1;
          valid <= '1';
        end if;
      end if;
      if busy = '1' and ((running_ann = '1' and ready_ann = '1') or
                         (running_ann = '0' and ready_alu = '1')) then
        if running_ann = '0' then
          value <= sum(15 downto 0);
        end if;
        busy <= '0';
        done <= '1';
        pending <= (others => '0');
      end if;

      if access_en = '1' and wr = '1' and error = '0' then
        case addr is
          when x"00000000" => lhs <= (lhs and not mask) or data;
          when x"00000004" => rhs <= (rhs and not mask) or data;
          when x"00000008" =>
            -- Completion takes priority over a simultaneous acknowledgement.
            if (data(3) = '1' and busy = '0') or data(4) = '1' or data(0) = '1' then
              done <= '0';
              valid <= '0';
            end if;
            if data(4) = '1' or data(0) = '1' then
              y_count <= 0;
              y_index <= 0;
            end if;
            if data(4) = '1' then
              abort_op <= '1';
              busy <= '0';
              pending <= (others => '0');
            elsif data(0) = '1' then
              h_left <= unsigned(sizes(11 downto 8));
              running_ann <= data(2);
              start_ann <= data(2);
              start_alu <= not data(2);
              subtract <= data(1);
              busy <= '1';
              pending <= (others => '0');
            end if;
          when x"00000024" =>
            if strb(0) = '1' then y_index <= to_integer(unsigned(data(3 downto 0))); end if;
          when x"00000014" => sizes <= (sizes and not mask) or data;
          when x"00000018" =>
            push <= data(10 downto 0) and (pending or req);
            pending <= (pending or req) and not data(10 downto 0);
          when others =>
            if sample_sel then
              if addr(2) = '1' then
                samples(slot)(63 downto 32) <= (samples(slot)(63 downto 32) and not mask) or data;
              else
                samples(slot)(31 downto 0) <= (samples(slot)(31 downto 0) and not mask) or data;
              end if;
            end if;
        end case;
      end if;
    end if;
  end process;

  operand_a <= x"00000000" & lhs;
  operand_b <= x"00000000" & rhs;
  arithmetic : entity work.model_scalar_integer_adder
    port map (CLK => clk, RST => core_rst_n, START => start_alu, READY => ready_alu, OPERATION => subtract,
              DATA_A_IN => operand_a, DATA_B_IN => operand_b, DATA_OUT => sum, OVERFLOW_OUT => open);

  ann : if ENABLE_ACCELERATOR_TOP generate
    core : entity work.model_controller
      port map (
        CLK => clk,
        RST => core_rst_n,
        START => start_ann,
        READY => ready_ann,
        W_IN_L_ENABLE => push(0),
        W_IN_X_ENABLE => push(0),
        W_OUT_L_ENABLE => open,
        W_OUT_X_ENABLE => req(0),
        K_IN_I_ENABLE => push(1),
        K_IN_L_ENABLE => push(1),
        K_IN_K_ENABLE => push(1),
        K_OUT_I_ENABLE => open,
        K_OUT_L_ENABLE => open,
        K_OUT_K_ENABLE => req(1),
        D_IN_I_ENABLE => push(4),
        D_IN_L_ENABLE => push(4),
        D_IN_M_ENABLE => push(4),
        D_OUT_I_ENABLE => open,
        D_OUT_L_ENABLE => open,
        D_OUT_M_ENABLE => req(4),
        U_IN_L_ENABLE => push(2),
        U_IN_P_ENABLE => push(2),
        U_OUT_L_ENABLE => open,
        U_OUT_P_ENABLE => req(2),
        V_IN_L_ENABLE => push(3),
        V_IN_S_ENABLE => push(3),
        V_OUT_L_ENABLE => open,
        V_OUT_S_ENABLE => req(3),
        B_IN_ENABLE => push(5),
        B_OUT_ENABLE => req(5),
        X_IN_ENABLE => push(6),
        X_OUT_ENABLE => req(6),
        R_IN_I_ENABLE => push(7),
        R_IN_K_ENABLE => push(7),
        R_OUT_I_ENABLE => open,
        R_OUT_K_ENABLE => req(7),
        RHO_IN_I_ENABLE => push(8),
        RHO_IN_M_ENABLE => push(8),
        RHO_OUT_I_ENABLE => open,
        RHO_OUT_M_ENABLE => req(8),
        XI_IN_ENABLE => push(9),
        XI_OUT_ENABLE => req(9),
        H_IN_ENABLE => push(10),
        H_OUT_ENABLE => y_valid,
        SIZE_X_IN => sizes(3 downto 0),
        SIZE_W_IN => sizes(7 downto 4),
        SIZE_L_IN => sizes(11 downto 8),
        SIZE_R_IN => sizes(15 downto 12),
        SIZE_S_IN => sizes(19 downto 16),
        SIZE_M_IN => sizes(23 downto 20),
        W_IN => samples(0),
        D_IN => samples(4),
        K_IN => samples(1),
        U_IN => samples(2),
        V_IN => samples(3),
        B_IN => samples(5),
        X_IN => samples(6),
        R_IN => samples(7),
        RHO_IN => samples(8),
        XI_IN => samples(9),
        H_IN => samples(10),
        W_OUT => open,
        D_OUT => open,
        K_OUT => open,
        U_OUT => open,
        V_OUT => open,
        B_OUT => open,
        H_OUT => y_out
        );
  else generate
    ready_ann <= '0';
    y_valid <= '0';
    req(9 downto 0) <= (others => '0');
    y_out <= (others => '0');
  end generate;
end architecture;
