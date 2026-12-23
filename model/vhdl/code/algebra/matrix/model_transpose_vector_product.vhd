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
  use work.model_arithmetic_vhdl_pkg.all;
  use work.model_math_vhdl_pkg.all;
  use ieee.math_real.all;
  use ieee.float_pkg.all;

-- Sequence the input and result transfers for transpose vector product.
-- Sample START on the rising clock edge. READY indicates completion and RST is active low.
-- CONTROL_SIZE sets the dimension widths and DATA_SIZE sets the sample width.

entity model_transpose_vector_product is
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

    -- Operand transfer strobes.
    data_a_in_enable : in    std_logic;
    data_b_in_enable : in    std_logic;

    -- Stream strobe.
    data_enable : out   std_logic;

    -- Result transfer strobes for the active dimensions.
    data_out_i_enable : out   std_logic;
    data_out_j_enable : out   std_logic;

    -- Active dimension lengths.
    size_a_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
    size_b_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

    -- Operand and result words.
    data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
    data_out  : out   std_logic_vector(DATA_SIZE - 1 downto 0)
  );
end entity model_transpose_vector_product;

-- Buffer incoming samples and sequence computation and result transfers.

architecture model_transpose_vector_product_architecture of model_transpose_vector_product is

  ------------------------------------------------------------------------------
  -- Types
  ------------------------------------------------------------------------------

  -- Finite State Machine

  type product_ctrl_fsm_t is (
    STATE_STARTER,     -- STEP 0
    STATE_INPUT,       -- STEP 1
    STATE_ENDER,       -- STEP 2
    STATE_CLEAN_I,     -- STEP 3
    STATE_CLEAN_J,     -- STEP 4
    STATE_OPERATION_I, -- STEP 5
    STATE_OPERATION_J  -- STEP 6
  );

  ------------------------------------------------------------------------------
  -- Signals
  ------------------------------------------------------------------------------

  -- Finite State Machine
  signal product_ctrl_fsm_int : product_ctrl_fsm_t;

  -- Working storage for the current vector data.
  signal vector_a_int : vector_buffer;
  signal vector_b_int : vector_buffer;

  -- Buffered result words for the output stream.
  signal matrix_out_int : matrix_buffer;

  -- Control Internal
  signal index_i_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);
  signal index_j_loop : std_logic_vector(CONTROL_SIZE - 1 downto 0);

  -- Track the received operand elements for the current operation.
  signal data_a_in_product_int : std_logic;
  signal data_b_in_product_int : std_logic;

begin

  ------------------------------------------------------------------------------
  -- Body
  ------------------------------------------------------------------------------

  -- DATA_OUT = DATA_A_IN · DATA_B_IN

  -- Advance on rising clock edges with asynchronous active-low reset.
  p_control : process (clk, rst)
  begin

    if (rst = '0') then
      product_ctrl_fsm_int <= STATE_STARTER;

      -- Data Outputs
      data_out <= ZERO_DATA;

      -- Control Outputs
      ready <= '0';

      data_enable <= '0';

      data_out_i_enable <= '0';
      data_out_j_enable <= '0';

      -- Control Internal
      index_i_loop <= ZERO_CONTROL;
      index_j_loop <= ZERO_CONTROL;

      data_a_in_product_int <= '0';
      data_b_in_product_int <= '0';
    elsif (rising_edge(clk)) then

      case product_ctrl_fsm_int is

        when STATE_STARTER => -- STEP 0

          -- Control Outputs
          data_out_i_enable <= '0';
          data_out_j_enable <= '0';

          if (start = '1') then
            if (unsigned(size_a_in) = unsigned(size_b_in)) then
              -- Control Outputs
              data_enable <= '1';

              -- Control Internal
              index_i_loop <= ZERO_CONTROL;
              index_j_loop <= ZERO_CONTROL;

              -- FSM Control
              product_ctrl_fsm_int <= STATE_INPUT;
            else
              -- Control Outputs
              ready <= '1';
            end if;
          else
            -- Control Outputs
            ready <= '0';

            data_enable <= '0';
          end if;

        when STATE_INPUT => -- STEP 1

          if (data_a_in_enable = '1') then
            -- Data Inputs
            vector_a_int(to_integer(unsigned(index_j_loop))) <= data_a_in;

            -- Control Internal
            data_a_in_product_int <= '1';
          end if;

          if (data_b_in_enable = '1') then
            -- Data Inputs
            vector_b_int(to_integer(unsigned(index_j_loop))) <= data_b_in;

            -- Control Internal
            data_b_in_product_int <= '1';
          end if;

          -- Control Outputs
          data_enable <= '0';

          if (data_a_in_product_int = '1' and data_b_in_product_int = '1') then
            -- Control Internal
            data_a_in_product_int <= '0';
            data_b_in_product_int <= '0';

            -- FSM Control
            product_ctrl_fsm_int <= STATE_ENDER;
          end if;

        when STATE_ENDER => -- STEP 2

          if (unsigned(index_j_loop) < unsigned(size_b_in) - unsigned(ONE_CONTROL)) then
            -- Control Outputs
            data_enable <= '1';

            -- Control Internal
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            product_ctrl_fsm_int <= STATE_INPUT;
          else
            -- Data Internal
            matrix_out_int <= function_transpose_vector_product (
                                                                 size_a_in      => size_a_in,
                                                                 size_b_in      => size_b_in,

                                                                 vector_a_input => vector_a_int,
                                                                 vector_b_input => vector_b_int
                                                               );

            index_j_loop         <= ZERO_CONTROL;
            product_ctrl_fsm_int <= STATE_CLEAN_I;
          end if;

        when STATE_CLEAN_I => -- STEP 3

          -- Control Outputs
          data_enable <= '0';

          data_out_i_enable <= '0';
          data_out_j_enable <= '0';

          -- FSM Control
          if (unsigned(index_j_loop) = unsigned(size_b_in) - unsigned(ONE_CONTROL)) then
            product_ctrl_fsm_int <= STATE_OPERATION_I;
          else
            product_ctrl_fsm_int <= STATE_OPERATION_J;
          end if;

        when STATE_CLEAN_J => -- STEP 4

          -- Control Outputs
          data_enable <= '0';

          data_out_j_enable <= '0';

          -- FSM Control
          if (unsigned(index_j_loop) = unsigned(size_b_in) - unsigned(ONE_CONTROL)) then
            product_ctrl_fsm_int <= STATE_OPERATION_I;
          else
            product_ctrl_fsm_int <= STATE_OPERATION_J;
          end if;

        when STATE_OPERATION_I => -- STEP 5

          if ((unsigned(index_i_loop) = unsigned(size_a_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_b_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            data_out <= matrix_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- Control Outputs
            data_out_i_enable <= '1';
            data_out_j_enable <= '1';

            ready <= '1';

            -- Control Internal
            index_i_loop <= ZERO_CONTROL;
            index_j_loop <= ZERO_CONTROL;

            -- FSM Control
            product_ctrl_fsm_int <= STATE_STARTER;
          elsif ((unsigned(index_i_loop) < unsigned(size_a_in) - unsigned(ONE_CONTROL)) and (unsigned(index_j_loop) = unsigned(size_b_in) - unsigned(ONE_CONTROL))) then
            -- Data Outputs
            data_out <= matrix_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- Control Outputs
            data_out_i_enable <= '1';
            data_out_j_enable <= '1';

            -- Control Internal
            index_i_loop <= std_logic_vector(unsigned(index_i_loop) + unsigned(ONE_CONTROL));
            index_j_loop <= ZERO_CONTROL;

            -- FSM Control
            product_ctrl_fsm_int <= STATE_CLEAN_I;
          end if;

        when STATE_OPERATION_J => -- STEP 6

          if (unsigned(index_j_loop) < unsigned(size_b_in) - unsigned(ONE_CONTROL)) then
            -- Data Outputs
            data_out <= matrix_out_int(to_integer(unsigned(index_i_loop)), to_integer(unsigned(index_j_loop)));

            -- Control Outputs
            data_out_j_enable <= '1';

            -- Control Internal
            index_j_loop <= std_logic_vector(unsigned(index_j_loop) + unsigned(ONE_CONTROL));

            -- FSM Control
            product_ctrl_fsm_int <= STATE_CLEAN_J;
          end if;

        when others =>

          -- FSM Control
          product_ctrl_fsm_int <= STATE_STARTER;

      end case;

    end if;

  end process p_control;

end architecture model_transpose_vector_product_architecture;
