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
--              MPSoC-RISCV CPU                                               --
--              RISC-V Package                                                --
--              AMBA3 AHB-Lite Bus Interface                                  --
--                                                                            --
--------------------------------------------------------------------------------

-- Copyright (c) 2017-2018 by the author(s)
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

-- Define the Wishbone interface parameters used by peripheral adapters.
package peripheral_wb_pkg is

  -- Distinguish single transfers from bursts.
  constant CLASSIC_CYCLE : std_logic := '0';
  constant BURST_CYCLE   : std_logic := '1';

  -- Values of the Wishbone write enable.
  constant READING : std_logic := '0';
  constant WRITING : std_logic := '1';

  -- Cycle type identifiers for transfer sequencing.
  constant CTI_CLASSIC      : std_logic_vector(2 downto 0) := "000";
  constant CTI_CONST_BURST  : std_logic_vector(2 downto 0) := "001";
  constant CTI_INC_BURST    : std_logic_vector(2 downto 0) := "010";
  constant CTI_END_OF_BURST : std_logic_vector(2 downto 0) := "111";

  -- Address progression and wrap lengths for incremental bursts.
  constant BTE_LINEAR  : std_logic_vector(1 downto 0) := "00";
  constant BTE_WRAP_4  : std_logic_vector(1 downto 0) := "01";
  constant BTE_WRAP_8  : std_logic_vector(1 downto 0) := "10";
  constant BTE_WRAP_16 : std_logic_vector(1 downto 0) := "11";

  -- Classify the transfer as a classic cycle or a burst.

  function get_cycle_type (
    -- Three-bit Wishbone cycle type.
    cti : std_logic_vector(2 downto 0)
  ) return std_logic;

  -- Identify a classic transfer or the final beat of a burst.

  function wb_is_last (
    -- Three-bit Wishbone cycle type.
    cti : std_logic_vector(2 downto 0)
  ) return std_logic;

  -- Advance incrementing bursts at word granularity and apply the selected wrap length.

  function wb_next_adr (
    -- Current byte address, burst controls and data width in bits.
    adr_i : std_logic_vector(31 downto 0);
    cti_i : std_logic_vector(2 downto 0);
    bte_i : std_logic_vector(1 downto 0);
    dw : integer) return std_logic_vector;

end package peripheral_wb_pkg;

-- Implement the Wishbone burst and address helpers.

package body peripheral_wb_pkg is

  -- Classify the transfer as a classic cycle or a burst.

  function get_cycle_type (
    -- Three-bit Wishbone cycle type.
    cti : std_logic_vector(2 downto 0)
  ) return std_logic is
  begin

    if cti = CTI_CLASSIC then return CLASSIC_CYCLE; end if;

    return BURST_CYCLE;

  end function;

  -- Identify a classic transfer or the final beat of a burst.

  function wb_is_last (
    -- Three-bit Wishbone cycle type.
    cti : std_logic_vector(2 downto 0)
  ) return std_logic is
  begin

    if cti = CTI_CLASSIC or cti = CTI_END_OF_BURST then return '1'; end if;

    return '0';

  end function;

  -- Advance incrementing bursts at word granularity and apply the selected wrap length.

  function wb_next_adr (
    -- Current byte address, burst controls and data width in bits.
    adr_i : std_logic_vector(31 downto 0);
    cti_i : std_logic_vector(2 downto 0);
    bte_i : std_logic_vector(1 downto 0);
    dw : integer) return std_logic_vector is

    -- Byte offset width and intermediate word address.
    variable shift : natural;
    variable adr   : unsigned(31 downto 0);

  begin

    case dw is

      when 64 => shift := 3;

      when 32 => shift := 2;

      when 16 => shift := 1;

      when others => shift := 0;

    end case;

    adr := shift_right(unsigned(adr_i), shift);

    if cti_i = CTI_INC_BURST then

      case bte_i is

        when BTE_LINEAR => adr := adr + 1;

        when BTE_WRAP_4 => adr(1 downto 0) := adr(1 downto 0) + 1;

        when BTE_WRAP_8 => adr(2 downto 0) := adr(2 downto 0) + 1;

        when BTE_WRAP_16 => adr(3 downto 0) := adr(3 downto 0) + 1;

        when others => null;

      end case;

    end if;

    return std_logic_vector(shift_left(adr, shift));

  end function;

end package body peripheral_wb_pkg;
