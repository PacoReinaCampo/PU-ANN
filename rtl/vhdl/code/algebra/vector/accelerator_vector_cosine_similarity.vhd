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
use work.accelerator_math_vhdl_pkg.all;
entity accelerator_vector_cosine_similarity is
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

    DATA_A_IN_ENABLE : in std_logic;
    DATA_B_IN_ENABLE : in std_logic;

    DATA_OUT_ENABLE : out std_logic;

    -- DATA
    LENGTH_IN : in  std_logic_vector(CONTROL_SIZE-1 downto 0);
    DATA_A_IN : in  std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_B_IN : in  std_logic_vector(DATA_SIZE-1 downto 0);
    DATA_OUT  : out std_logic_vector(DATA_SIZE-1 downto 0)
    );
end entity;

architecture accelerator_vector_cosine_similarity_architecture of accelerator_vector_cosine_similarity is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  type controller_fsm is (STARTER_STATE, INPUT_STATE, ACCUMULATE_STATE, OUTPUT_STATE);

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal remaining : unsigned(CONTROL_SIZE-1 downto 0);
  signal have_a, have_b : std_logic;
  signal sample_a, sample_b, total : ann_word;
  signal square_a, square_b : ann_word;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Cosine similarity. A zero norm returns zero.
  -- Hold each input independently until the pair is complete.
  ctrl_fsm : process(CLK, RST)
  begin
    if RST = '0' then
      state <= STARTER_STATE;
      READY <= '0';
      DATA_OUT <= ZERO_DATA;
      DATA_OUT_ENABLE <= '0';
      have_a <= '0';
      have_b <= '0';
    elsif rising_edge(CLK) then
      READY <= '0';
      DATA_OUT_ENABLE <= '0';
      case state is
        when STARTER_STATE =>
          if START = '1' then
            remaining <= unsigned(LENGTH_IN);
            total <= ZERO_DATA;
            square_a <= ZERO_DATA;
            square_b <= ZERO_DATA;
            if unsigned(LENGTH_IN) = 0 then
              DATA_OUT <= ZERO_DATA;
              READY <= '1';
            else
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if have_a = '0' and DATA_A_IN_ENABLE = '1' then
            sample_a <= DATA_A_IN;
            have_a <= '1';
          end if;
          if have_b = '0' and DATA_B_IN_ENABLE = '1' then
            sample_b <= DATA_B_IN;
            have_b <= '1';
          end if;
          if (have_a or DATA_A_IN_ENABLE) = '1' and (have_b or DATA_B_IN_ENABLE) = '1' then
            state <= ACCUMULATE_STATE;
          end if;

        when ACCUMULATE_STATE =>
          have_a <= '0';
          have_b <= '0';
          total <= fp_add(total, fp_mul(sample_a, sample_b));
          square_a <= fp_add(square_a, fp_mul(sample_a, sample_a));
          square_b <= fp_add(square_b, fp_mul(sample_b, sample_b));
          state <= OUTPUT_STATE;

        when OUTPUT_STATE =>
          DATA_OUT_ENABLE <= '1';
          if remaining = 1 then
            DATA_OUT <= fp_div(fp_div(total, fp_sqrt(square_a)), fp_sqrt(square_b));
            READY <= '1';
            state <= STARTER_STATE;
          else
            remaining <= remaining - 1;
            state <= INPUT_STATE;
          end if;
      end case;
    end if;
  end process;

end architecture;
