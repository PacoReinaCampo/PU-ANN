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

use work.model_arithmetic_vhdl_pkg.all;
use work.model_ann_controller_vhdl_pkg.all;

entity model_positional_encoding is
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

architecture model_positional_encoding_architecture of model_positional_encoding is

  ------------------------------------------------------------------------------
  -- Functionality
  ------------------------------------------------------------------------------

  -- Add the supplied position vector B_IN to the embedding H_IN.
  -- Dimensions and scalar inputs are latched on START. Each request accepts one sample.
  -- Stream L samples on H_IN after START. H_OUT_ENABLE only qualifies results.

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  constant MAX_DIM : positive := 2**CONTROL_SIZE-1;
  type controller_fsm is (
    STARTER_STATE,
    INPUT_STATE,
    OUTPUT_STATE
    );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  signal state : controller_fsm;
  signal len_l : natural range 0 to MAX_DIM;
  signal idx_l : natural range 0 to MAX_DIM;
  signal count_h : natural range 0 to MAX_DIM;
  signal count_b : natural range 0 to MAX_DIM;

  signal h_buf : ann_buffer(0 to MAX_DIM-1);
  signal b_buf : ann_buffer(0 to MAX_DIM-1);

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- Unused projections on the common controller interface.
  W_OUT <= (others => '0');
  D_OUT <= (others => '0');
  K_OUT <= (others => '0');
  U_OUT <= (others => '0');
  V_OUT <= (others => '0');

  ctrl_fsm : process(CLK, RST)
  begin
    if (RST = '0') then
      state <= STARTER_STATE;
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
      B_OUT <= ZERO_DATA;
      H_OUT <= ZERO_DATA;
      idx_l <= 0;
      len_l <= 0;
      count_h <= 0;
      count_b <= 0;
    elsif rising_edge(CLK) then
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
            len_l <= to_integer(unsigned(SIZE_L_IN));
            idx_l <= 0;
            if (to_integer(unsigned(SIZE_L_IN)) = 0) then
              READY <= '1';
            else
              count_h <= 0;
              count_b <= 0;
              B_OUT_ENABLE <= '1';
              state <= INPUT_STATE;
            end if;
          end if;

        when INPUT_STATE =>
          if (count_h < len_l and H_IN_ENABLE = '1') then
            h_buf(count_h) <= H_IN;
            count_h <= count_h + 1;
          end if;
          if (count_b < len_l and B_IN_ENABLE = '1') then
            b_buf(count_b) <= B_IN;
            count_b <= count_b + 1;
            B_OUT <= B_IN;
            if (count_b + 1 < len_l) then
              B_OUT_ENABLE <= '1';
            end if;
          end if;
          if (count_h = len_l and count_b = len_l) then
            state <= OUTPUT_STATE;
          end if;

        when OUTPUT_STATE =>
          H_OUT <= fp_add(h_buf(idx_l), b_buf(idx_l));
          H_OUT_ENABLE <= '1';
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

-- Retain the original VHDL entity name for existing direct instantiations.
library ieee;
use ieee.std_logic_1164.all;

entity model_model_positional_encoding is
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

architecture compatibility of model_model_positional_encoding is
begin
  encoding : entity work.model_positional_encoding
    generic map (
      DATA_SIZE => DATA_SIZE,
      CONTROL_SIZE => CONTROL_SIZE
      )
    port map (
      CLK => CLK,
      RST => RST,
      START => START,
      READY => READY,
      W_IN_L_ENABLE => W_IN_L_ENABLE,
      W_IN_X_ENABLE => W_IN_X_ENABLE,
      W_OUT_L_ENABLE => W_OUT_L_ENABLE,
      W_OUT_X_ENABLE => W_OUT_X_ENABLE,
      K_IN_I_ENABLE => K_IN_I_ENABLE,
      K_IN_L_ENABLE => K_IN_L_ENABLE,
      K_IN_K_ENABLE => K_IN_K_ENABLE,
      K_OUT_I_ENABLE => K_OUT_I_ENABLE,
      K_OUT_L_ENABLE => K_OUT_L_ENABLE,
      K_OUT_K_ENABLE => K_OUT_K_ENABLE,
      D_IN_I_ENABLE => D_IN_I_ENABLE,
      D_IN_L_ENABLE => D_IN_L_ENABLE,
      D_IN_M_ENABLE => D_IN_M_ENABLE,
      D_OUT_I_ENABLE => D_OUT_I_ENABLE,
      D_OUT_L_ENABLE => D_OUT_L_ENABLE,
      D_OUT_M_ENABLE => D_OUT_M_ENABLE,
      U_IN_L_ENABLE => U_IN_L_ENABLE,
      U_IN_P_ENABLE => U_IN_P_ENABLE,
      U_OUT_L_ENABLE => U_OUT_L_ENABLE,
      U_OUT_P_ENABLE => U_OUT_P_ENABLE,
      V_IN_L_ENABLE => V_IN_L_ENABLE,
      V_IN_S_ENABLE => V_IN_S_ENABLE,
      V_OUT_L_ENABLE => V_OUT_L_ENABLE,
      V_OUT_S_ENABLE => V_OUT_S_ENABLE,
      B_IN_ENABLE => B_IN_ENABLE,
      B_OUT_ENABLE => B_OUT_ENABLE,
      X_IN_ENABLE => X_IN_ENABLE,
      X_OUT_ENABLE => X_OUT_ENABLE,
      R_IN_I_ENABLE => R_IN_I_ENABLE,
      R_IN_K_ENABLE => R_IN_K_ENABLE,
      R_OUT_I_ENABLE => R_OUT_I_ENABLE,
      R_OUT_K_ENABLE => R_OUT_K_ENABLE,
      RHO_IN_I_ENABLE => RHO_IN_I_ENABLE,
      RHO_IN_M_ENABLE => RHO_IN_M_ENABLE,
      RHO_OUT_I_ENABLE => RHO_OUT_I_ENABLE,
      RHO_OUT_M_ENABLE => RHO_OUT_M_ENABLE,
      XI_IN_ENABLE => XI_IN_ENABLE,
      XI_OUT_ENABLE => XI_OUT_ENABLE,
      H_IN_ENABLE => H_IN_ENABLE,
      H_OUT_ENABLE => H_OUT_ENABLE,
      SIZE_X_IN => SIZE_X_IN,
      SIZE_W_IN => SIZE_W_IN,
      SIZE_L_IN => SIZE_L_IN,
      SIZE_R_IN => SIZE_R_IN,
      SIZE_S_IN => SIZE_S_IN,
      SIZE_M_IN => SIZE_M_IN,
      W_IN => W_IN,
      D_IN => D_IN,
      K_IN => K_IN,
      U_IN => U_IN,
      V_IN => V_IN,
      B_IN => B_IN,
      X_IN => X_IN,
      R_IN => R_IN,
      RHO_IN => RHO_IN,
      XI_IN => XI_IN,
      H_IN => H_IN,
      W_OUT => W_OUT,
      D_OUT => D_OUT,
      K_OUT => K_OUT,
      U_OUT => U_OUT,
      V_OUT => V_OUT,
      B_OUT => B_OUT,
      H_OUT => H_OUT
      );
end architecture;
