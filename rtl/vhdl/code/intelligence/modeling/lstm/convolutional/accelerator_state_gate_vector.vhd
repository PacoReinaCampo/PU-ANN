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

use work.accelerator_arithmetic_vhdl_pkg.all;
use work.accelerator_core_vhdl_pkg.all;

entity accelerator_state_gate_vector is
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

    I_IN_ENABLE : in std_logic;         -- for l in 0 to L-1
    F_IN_ENABLE : in std_logic;         -- for l in 0 to L-1
    A_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    I_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1
    F_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1
    A_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    S_IN_ENABLE : in std_logic;         -- for l in 0 to L-1

    S_OUT_ENABLE : out std_logic;       -- for l in 0 to L-1

    -- DATA
    SIZE_L_IN : in std_logic_vector(CONTROL_SIZE-1 downto 0);

    S_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    I_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    F_IN : in std_logic_vector(DATA_SIZE-1 downto 0);
    A_IN : in std_logic_vector(DATA_SIZE-1 downto 0);

    S_OUT : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_state_gate_vector_architecture of accelerator_state_gate_vector is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- s[t] = f[t]*s[t-1] + i[t]*a[t]. S_OUT_ENABLE qualifies results.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  constant MAX_DIM : positive := 2**CONTROL_SIZE-1;
  type controller_fsm is (
    STARTER_STATE,
    INPUT_STATE,
    STATE_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_l : natural range 0 to MAX_DIM;
  signal idx_l : natural range 0 to MAX_DIM;
  signal count_i : natural range 0 to MAX_DIM;
  signal count_f : natural range 0 to MAX_DIM;
  signal count_a : natural range 0 to MAX_DIM;
  signal count_s : natural range 0 to MAX_DIM;

  signal i_buf : ann_buffer(0 to MAX_DIM-1);
  signal f_buf : ann_buffer(0 to MAX_DIM-1);
  signal a_buf : ann_buffer(0 to MAX_DIM-1);
  signal s_buf : ann_buffer(0 to MAX_DIM-1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  ctrl_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      state <= STARTER_STATE;
      READY <= '0';
      I_OUT_ENABLE <= '0';
      F_OUT_ENABLE <= '0';
      A_OUT_ENABLE <= '0';
      S_OUT_ENABLE <= '0';
      S_OUT <= ZERO_DATA;
      idx_l <= 0;
      len_l <= 0;
      count_i <= 0;
      count_f <= 0;
      count_a <= 0;
      count_s <= 0;
    elsif rising_edge(CLK) then
      READY <= '0';
      I_OUT_ENABLE <= '0';
      F_OUT_ENABLE <= '0';
      A_OUT_ENABLE <= '0';
      S_OUT_ENABLE <= '0';
      case state is

        when STARTER_STATE =>
          if (START = '1') then
            len_l <= to_integer(unsigned(SIZE_L_IN));
            idx_l <= 0;
            if (to_integer(unsigned(SIZE_L_IN)) = 0) then
              READY <= '1';
            else
              count_i <= 0;
              I_OUT_ENABLE <= '1';
              count_f <= 0;
              F_OUT_ENABLE <= '1';
              count_a <= 0;
              A_OUT_ENABLE <= '1';
              count_s <= 0;
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if (count_i < len_l and I_IN_ENABLE = '1') then
            i_buf(count_i) <= I_IN;
            count_i <= count_i + 1;
            if (count_i + 1 < len_l) then
              I_OUT_ENABLE <= '1';
            end if;
          end if;
          if (count_f < len_l and F_IN_ENABLE = '1') then
            f_buf(count_f) <= F_IN;
            count_f <= count_f + 1;
            if (count_f + 1 < len_l) then
              F_OUT_ENABLE <= '1';
            end if;
          end if;
          if (count_a < len_l and A_IN_ENABLE = '1') then
            a_buf(count_a) <= A_IN;
            count_a <= count_a + 1;
            if (count_a + 1 < len_l) then
              A_OUT_ENABLE <= '1';
            end if;
          end if;
          if (count_s < len_l and S_IN_ENABLE = '1') then
            s_buf(count_s) <= S_IN;
            count_s <= count_s + 1;
          end if;
          if (count_i = len_l and count_f = len_l and count_a = len_l and count_s = len_l) then
            state <= STATE_STATE;
          end if;

        when STATE_STATE =>
          S_OUT <= fp_add(fp_mul(f_buf(idx_l), s_buf(idx_l)), fp_mul(i_buf(idx_l), a_buf(idx_l)));
          S_OUT_ENABLE <= '1';
          if (idx_l + 1 = len_l) then
            idx_l <= 0;
            state <= STARTER_STATE;
            READY <= '1';
          else
            idx_l <= idx_l + 1;
          end if;

        when others => state <= STARTER_STATE;
      end case;
    end if;
  end process;

end architecture;
