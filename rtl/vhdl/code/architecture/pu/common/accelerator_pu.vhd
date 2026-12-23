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

entity accelerator_pu is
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
end entity accelerator_pu;

-- Use the start and ready handshake for a single zero-input neuron.

architecture accelerator_pu_architecture of accelerator_pu is

begin

  -- Control-only entry point. Run one zero-input neuron when enabled.

  gen_enabled : if gen_controller : ENABLE_ACCELERATOR_TOP generate

    -- Connect the neural controller to the request and completion signals.
    u_core : entity work.accelerator_controller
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

end architecture accelerator_pu_architecture;

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

-- Route register accesses to arithmetic and neural operations and retain their completion status.

entity accelerator_pu_registers is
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
end entity accelerator_pu_registers;

-- Forward the register interface to the single processing unit.

architecture accelerator_pu_registers_architecture of accelerator_pu_registers is

begin

  -- Compatibility entry point for SoC and MPSoC register banks.
  u_pu : entity work.accelerator_top
    generic map (ENABLE_ACCELERATOR_TOP => ENABLE_ACCELERATOR_TOP)
    port map (
      clk       => clk,
      rst_n     => rst_n,
      access_en => access_en,
      wr        => wr,
      addr      => addr,
      wdata     => wdata,
      strb      => strb,
      rdata     => rdata,
      error     => error,
      irq       => irq
    );

end architecture accelerator_pu_registers_architecture;
