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

entity accelerator_pu is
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

architecture accelerator_pu_architecture of accelerator_pu is
begin
  -- Control-only entry point. Run one zero-input neuron when enabled.
  enabled : if ENABLE_ACCELERATOR_TOP generate
    core : entity work.accelerator_controller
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

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity accelerator_pu_registers is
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

architecture accelerator_pu_registers_architecture of accelerator_pu_registers is
begin
  -- Compatibility entry point for SoC and MPSoC register banks.
  pu : entity work.accelerator_top
    generic map (ENABLE_ACCELERATOR_TOP => ENABLE_ACCELERATOR_TOP)
    port map (clk => clk, rst_n => rst_n, access_en => access_en, wr => wr,
              addr => addr, wdata => wdata, strb => strb, rdata => rdata, error => error, irq => irq);
end architecture;
