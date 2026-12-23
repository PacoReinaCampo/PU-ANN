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

-- Differentiate successive matrix samples in time order, starting with a zero derivative.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity accelerator_trainer_matrix_differentiation is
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

    x_in_t_enable : in    std_logic; -- for t in 0 to T-1
    x_in_i_enable : in    std_logic; -- for i in 0 to R-1
    x_in_l_enable : in    std_logic; -- for l in 0 to L-1

    x_out_t_enable : out   std_logic; -- for t in 0 to T-1
    x_out_i_enable : out   std_logic; -- for i in 0 to R-1
    x_out_l_enable : out   std_logic; -- for l in 0 to L-1

    y_out_t_enable : out   std_logic; -- for l in 0 to T-1
    y_out_i_enable : out   std_logic; -- for i in 0 to R-1
    y_out_l_enable : out   std_logic; -- for l in 0 to L-1

    -- Active dimension lengths.
    size_t_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_r_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_l_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Length parameter at the datapath width.
    length_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Input sample for the current step.
    x_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

    -- Network output sample.
    y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity accelerator_trainer_matrix_differentiation;

-- Compare consecutive frames while retaining samples for the next update.

architecture accelerator_trainer_matrix_differentiation_architecture of accelerator_trainer_matrix_differentiation is

  -- L varies fastest. Only the preceding time slice is needed.
  constant MAX_DIM  : positive := 2 ** CONTROL_SIZE - 1;
  constant CAPACITY : positive := MAX_DIM * MAX_DIM;

  -- Sample history retained between frames.

  type frame_buffer_t is array(0 to CAPACITY - 1) of ann_word_t;

  -- Sample history and first-frame tracking.
  signal history     : frame_buffer_t;
  signal scale       : ann_word_t;
  signal frames      : natural range 0 to MAX_DIM;
  signal columns     : natural range 0 to MAX_DIM;
  signal column      : natural range 0 to MAX_DIM;
  signal span        : natural range 0 to CAPACITY;
  signal slot        : natural range 0 to CAPACITY;
  signal active      : boolean;
  signal first_frame : boolean;

begin

  -- Retain the previous sample while computing the change between frames.
  p_differentiate : process (clk, rst)
  begin

    if rst = '0' then
      active         <= false;
      ready          <= '0';
      x_out_t_enable <= '0';
      x_out_i_enable <= '0';
      x_out_l_enable <= '0';
      y_out_t_enable <= '0';
      y_out_i_enable <= '0';
      y_out_l_enable <= '0';
      y_out          <= ZERO_DATA;
    elsif rising_edge(clk) then
      ready          <= '0';
      y_out_t_enable <= '0';
      y_out_i_enable <= '0';
      y_out_l_enable <= '0';
      if not active then
        if start = '1' then
          if unsigned(size_t_in) = 0 or unsigned(size_l_in) = 0 or unsigned(size_r_in) = 0 then
            ready <= '1';
          else
            frames         <= to_integer(unsigned(size_t_in));
            columns        <= to_integer(unsigned(size_l_in));
            span           <= to_integer(unsigned(size_l_in)) * to_integer(unsigned(size_r_in));
            scale          <= length_in;
            first_frame    <= true;
            slot           <= 0;
            column         <= 0;
            active         <= true;
            x_out_t_enable <= '1';
            x_out_i_enable <= '1';
            x_out_l_enable <= '1';
          end if;
        end if;
      elsif x_in_l_enable = '1' and (slot /= 0 or x_in_t_enable = '1') and (column /= 0 or x_in_i_enable = '1') then
        history(slot) <= x_in;
        if first_frame then
          y_out <= ZERO_DATA;
        else
          y_out <= fp_mul(fp_sub(x_in, history(slot)), scale);
        end if;
        y_out_t_enable <= '1' when slot = 0 else '0';
        y_out_i_enable <= '1' when column = 0 else '0';
        y_out_l_enable <= '1';
        x_out_t_enable <= '1' when slot + 1 = span and frames > 1 else '0';
        x_out_i_enable <= '1' when column + 1 = columns and (slot + 1 /= span or frames > 1) else '0';
        if column + 1 = columns then
          column <= 0;
        else
          column <= column + 1;
        end if;
        if slot + 1 = span then
          first_frame <= false;
          slot        <= 0;
          frames      <= frames - 1;
          if frames = 1 then
            active         <= false;
            ready          <= '1';
            x_out_l_enable <= '0';
          end if;
        else
          slot <= slot + 1;
        end if;
      end if;
    end if;

  end process p_differentiate;

end architecture accelerator_trainer_matrix_differentiation_architecture;
