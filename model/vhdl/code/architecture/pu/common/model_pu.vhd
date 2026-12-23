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

-- Expose start and completion control for one neuron when the accelerator is enabled.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity model_pu is
  generic (
    -- SYSTEM-SIZE
    DATA_SIZE    : integer := 64;
    CONTROL_SIZE : integer := 4;

    -- FUNCTIONALITY
    -- Select the accelerator datapath at elaboration.
    ENABLE_ACCELERATOR_TOP : boolean := false
  );
  port (
    -- Processing clock and reset.
    clk : in    std_logic;
    rst : in    std_logic;

    -- Request an operation and indicate completion.
    start : in    std_logic;
    ready : out   std_logic
  );
end entity model_pu;

-- Use the start and ready handshake for a single zero-input neuron.

architecture model_pu_architecture of model_pu is

begin

  -- Control-only entry point. Run one zero-input neuron when enabled.

  gen_enabled : if gen_controller : ENABLE_ACCELERATOR_TOP generate

    -- Connect the neural controller to the request and completion signals.
    u_core : entity work.model_controller
      generic map (DATA_SIZE => DATA_SIZE, CONTROL_SIZE => CONTROL_SIZE)
      port map (
        clk              => clk,
        rst              => rst,
        start            => start,
        ready            => ready,
        w_in_l_enable    => '1',
        w_in_x_enable    => '1',
        w_out_l_enable   => open,
        w_out_x_enable   => open,
        k_in_i_enable    => '1',
        k_in_l_enable    => '1',
        k_in_k_enable    => '1',
        k_out_i_enable   => open,
        k_out_l_enable   => open,
        k_out_k_enable   => open,
        d_in_i_enable    => '1',
        d_in_l_enable    => '1',
        d_in_m_enable    => '1',
        d_out_i_enable   => open,
        d_out_l_enable   => open,
        d_out_m_enable   => open,
        u_in_l_enable    => '1',
        u_in_p_enable    => '1',
        u_out_l_enable   => open,
        u_out_p_enable   => open,
        v_in_l_enable    => '1',
        v_in_s_enable    => '1',
        v_out_l_enable   => open,
        v_out_s_enable   => open,
        b_in_enable      => '1',
        b_out_enable     => open,
        x_in_enable      => '1',
        x_out_enable     => open,
        r_in_i_enable    => '1',
        r_in_k_enable    => '1',
        r_out_i_enable   => open,
        r_out_k_enable   => open,
        rho_in_i_enable  => '1',
        rho_in_m_enable  => '1',
        rho_out_i_enable => open,
        rho_out_m_enable => open,
        xi_in_enable     => '1',
        xi_out_enable    => open,
        h_in_enable      => '1',
        h_out_enable     => open,
        size_x_in        => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        size_w_in        => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        size_l_in        => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        size_r_in        => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        size_s_in        => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        size_m_in        => std_logic_vector(to_unsigned(1, CONTROL_SIZE)),
        w_in             => (others => '0'),
        d_in             => (others => '0'),
        k_in             => (others => '0'),
        u_in             => (others => '0'),
        v_in             => (others => '0'),
        b_in             => (others => '0'),
        x_in             => (others => '0'),
        r_in             => (others => '0'),
        rho_in           => (others => '0'),
        xi_in            => (others => '0'),
        h_in             => (others => '0'),
        w_out            => open,
        d_out            => open,
        k_out            => open,
        u_out            => open,
        v_out            => open,
        b_out            => open,
        h_out            => open
      );

  -- Keep completion inactive when the controller is omitted.
  else gen_idle : generate
    ready <= '0';
  end generate gen_enabled;

end architecture model_pu_architecture;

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

-- Route register accesses to arithmetic and neural operations and retain their completion status.

entity model_pu_registers is
  generic (
    -- Select the accelerator datapath at elaboration.
    ENABLE_ACCELERATOR_TOP : boolean := true
  );
  port (
    -- Register access and interrupt signaling.
    clk       : in    std_logic;
    rst_n     : in    std_logic;
    access_en : in    std_logic;
    wr        : in    std_logic;
    addr      : in    std_logic_vector(31 downto 0);
    wdata     : in    std_logic_vector(31 downto 0);
    strb      : in    std_logic_vector(3 downto 0);
    rdata     : out   std_logic_vector(31 downto 0);
    error     : out   std_logic;
    irq       : out   std_logic
  );
end entity model_pu_registers;

-- Decode register accesses and arbitrate arithmetic and neural operations.

architecture model_pu_registers_architecture of model_pu_registers is

  -- Width of a memory-mapped data word.

  subtype word_t is std_logic_vector(31 downto 0);

  -- One 64-bit slot for each input stream.

  type sample_array_t is array(0 to 10) of std_logic_vector(63 downto 0);

  -- Captured output samples indexed in production order.

  type result_array_t is array(0 to 14) of std_logic_vector(63 downto 0);

  -- Arithmetic operands, masked write data and queued neural samples.
  signal lhs     : word_t;
  signal rhs     : word_t;
  signal sizes   : word_t;
  signal mask    : word_t;
  signal data    : word_t;
  signal samples : sample_array_t;

  -- Output capture, sample selection and operation handshakes.
  signal results     : result_array_t;
  signal y_index     : natural range 0 to 15;
  signal y_count     : natural range 0 to 15;
  signal sizes_valid : boolean;
  signal operand_a   : std_logic_vector(63 downto 0);
  signal operand_b   : std_logic_vector(63 downto 0);
  signal sum         : std_logic_vector(63 downto 0);
  signal y_sample    : std_logic_vector(63 downto 0);
  signal y_out       : std_logic_vector(63 downto 0);
  signal value       : std_logic_vector(15 downto 0);
  signal h_left      : unsigned(3 downto 0);
  signal pending     : std_logic_vector(10 downto 0);
  signal push        : std_logic_vector(10 downto 0);
  signal req         : std_logic_vector(10 downto 0);
  signal start_alu   : std_logic;
  signal start_ann   : std_logic;
  signal running_ann : std_logic;
  signal abort_op    : std_logic;
  signal subtract    : std_logic;
  signal busy        : std_logic;
  signal done        : std_logic;
  signal valid       : std_logic;
  signal core_rst_n  : std_logic;
  signal ready_ann   : std_logic;
  signal ready_alu   : std_logic;
  signal y_valid     : std_logic;
  signal slot        : integer range 0 to 10;
  signal sample_sel  : boolean;

begin

  irq         <= done;
  req(10)     <= '1' when h_left /= 0 and push(10) = '0' else '0';
  core_rst_n  <= rst_n and not abort_op;
  y_sample    <= results(y_index) when y_index < y_count else (others => '0');
  sizes_valid <= sizes(3 downto 0) /= x"0" and sizes(7 downto 4) /= x"0" and
                 sizes(11 downto 8) /= x"0" and sizes(15 downto 12) /= x"0" and
                 sizes(19 downto 16) /= x"0" and sizes(23 downto 20) /= x"0";

  -- Expand each write strobe to an eight-bit mask.

  gen_lanes : for i in 0 to 3 generate
    mask(8 * i + 7 downto 8 * i) <= (others => strb(i));
  end generate gen_lanes;

  data       <= wdata and mask;
  sample_sel <= unsigned(addr) >= 16#30# and unsigned(addr) < 16#88#;
  slot       <= to_integer(unsigned(addr(7 downto 3))) - 6 when
                  unsigned(addr) >= 16#30# and unsigned(addr) < 16#88# else 0;

  -- Decode the register address and select read data and error status.
  p_decode : process (all)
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

        rdata(3 downto 0)  <= std_logic_vector(to_unsigned(y_index, 4));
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

  end process p_decode;

  -- Commit register writes and track pending samples and operation completion.
  p_registers : process (clk, rst_n)
  begin

    if rst_n = '0' then
      h_left      <= (others => '0');
      lhs         <= (others => '0');
      rhs         <= (others => '0');
      sizes       <= x"00222222";
      value       <= (others => '0');
      y_count     <= 0;
      y_index     <= 0;
      samples     <= (others => (others => '0'));
      pending     <= (others => '0');
      push        <= (others => '0');
      start_alu   <= '0';
      start_ann   <= '0';
      running_ann <= '0';
      abort_op    <= '0';
      subtract    <= '0';
      busy        <= '0';
      done        <= '0';
      valid       <= '0';
    elsif rising_edge(clk) then
      start_alu <= '0';
      start_ann <= '0';
      abort_op  <= '0';
      push      <= (others => '0');

      if busy = '1' and running_ann = '1' then
        pending <= pending or req;
        if push(10) = '1' and h_left /= 0 then h_left <= h_left - 1; end if;
        if y_valid = '1' then
          results(y_count) <= y_out;
          y_index          <= y_count;
          y_count          <= y_count + 1;
          valid            <= '1';
        end if;
      end if;
      if busy = '1' and ((running_ann = '1' and ready_ann = '1') or
                         (running_ann = '0' and ready_alu = '1')) then
        if running_ann = '0' then
          value <= sum(15 downto 0);
        end if;
        busy    <= '0';
        done    <= '1';
        pending <= (others => '0');
      end if;

      if access_en = '1' and wr = '1' and error = '0' then

        case addr is

          when x"00000000" => lhs <= (lhs and not mask) or data;

          when x"00000004" => rhs <= (rhs and not mask) or data;

          when x"00000008" =>

            -- Completion takes priority over a simultaneous acknowledgement.
            if (data(3) = '1' and busy = '0') or data(4) = '1' or data(0) = '1' then
              done  <= '0';
              valid <= '0';
            end if;
            if data(4) = '1' or data(0) = '1' then
              y_count <= 0;
              y_index <= 0;
            end if;
            if data(4) = '1' then
              abort_op <= '1';
              busy     <= '0';
              pending  <= (others => '0');
            elsif data(0) = '1' then
              h_left      <= unsigned(sizes(11 downto 8));
              running_ann <= data(2);
              start_ann   <= data(2);
              start_alu   <= not data(2);
              subtract    <= data(1);
              busy        <= '1';
              pending     <= (others => '0');
            end if;

          when x"00000024" =>

            if strb(0) = '1' then y_index <= to_integer(unsigned(data(3 downto 0))); end if;

          when x"00000014" => sizes <= (sizes and not mask) or data;

          when x"00000018" =>

            push    <= data(10 downto 0) and (pending or req);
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

  end process p_registers;

  operand_a <= x"00000000" & lhs;
  operand_b <= x"00000000" & rhs;

  -- Execute register-selected integer addition and subtraction.
  u_arithmetic : entity work.model_scalar_integer_adder
    port map (
      clk          => clk,
      rst          => core_rst_n,
      start        => start_alu,
      ready        => ready_alu,
      operation    => subtract,
      data_a_in    => operand_a,
      data_b_in    => operand_b,
      data_out     => sum,
      overflow_out => open
    );

  -- Include neural processing only when enabled at elaboration.

  gen_ann : if gen_controller : ENABLE_ACCELERATOR_TOP generate

    -- Connect the neural controller to the request and completion signals.
    u_core : entity work.model_controller
      port map (
        clk              => clk,
        rst              => core_rst_n,
        start            => start_ann,
        ready            => ready_ann,
        w_in_l_enable    => push(0),
        w_in_x_enable    => push(0),
        w_out_l_enable   => open,
        w_out_x_enable   => req(0),
        k_in_i_enable    => push(1),
        k_in_l_enable    => push(1),
        k_in_k_enable    => push(1),
        k_out_i_enable   => open,
        k_out_l_enable   => open,
        k_out_k_enable   => req(1),
        d_in_i_enable    => push(4),
        d_in_l_enable    => push(4),
        d_in_m_enable    => push(4),
        d_out_i_enable   => open,
        d_out_l_enable   => open,
        d_out_m_enable   => req(4),
        u_in_l_enable    => push(2),
        u_in_p_enable    => push(2),
        u_out_l_enable   => open,
        u_out_p_enable   => req(2),
        v_in_l_enable    => push(3),
        v_in_s_enable    => push(3),
        v_out_l_enable   => open,
        v_out_s_enable   => req(3),
        b_in_enable      => push(5),
        b_out_enable     => req(5),
        x_in_enable      => push(6),
        x_out_enable     => req(6),
        r_in_i_enable    => push(7),
        r_in_k_enable    => push(7),
        r_out_i_enable   => open,
        r_out_k_enable   => req(7),
        rho_in_i_enable  => push(8),
        rho_in_m_enable  => push(8),
        rho_out_i_enable => open,
        rho_out_m_enable => req(8),
        xi_in_enable     => push(9),
        xi_out_enable    => req(9),
        h_in_enable      => push(10),
        h_out_enable     => y_valid,
        size_x_in        => sizes(3 downto 0),
        size_w_in        => sizes(7 downto 4),
        size_l_in        => sizes(11 downto 8),
        size_r_in        => sizes(15 downto 12),
        size_s_in        => sizes(19 downto 16),
        size_m_in        => sizes(23 downto 20),
        w_in             => samples(0),
        d_in             => samples(4),
        k_in             => samples(1),
        u_in             => samples(2),
        v_in             => samples(3),
        b_in             => samples(5),
        x_in             => samples(6),
        r_in             => samples(7),
        rho_in           => samples(8),
        xi_in            => samples(9),
        h_in             => samples(10),
        w_out            => open,
        d_out            => open,
        k_out            => open,
        u_out            => open,
        v_out            => open,
        b_out            => open,
        h_out            => y_out
      );

  -- Keep completion inactive when the controller is omitted.
  else gen_idle : generate
    ready_ann       <= '0';
    y_valid         <= '0';
    req(9 downto 0) <= (others => '0');
    y_out           <= (others => '0');
  end generate gen_ann;

end architecture model_pu_registers_architecture;
