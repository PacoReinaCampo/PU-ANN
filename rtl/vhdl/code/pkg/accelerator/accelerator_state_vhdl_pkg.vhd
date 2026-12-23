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

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use work.accelerator_arithmetic_vhdl_pkg.all;
  use work.accelerator_math_vhdl_pkg.all;

-- Collect the state definitions used by the controller design units.
package accelerator_state_vhdl_pkg is

  ------------------------------------------------------------------------------
  -- Components
  ------------------------------------------------------------------------------

  ------------------------------------------------------------------------------
  -- STATE - TOP
  ------------------------------------------------------------------------------

  component accelerator_state_top is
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

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Operand transfer strobe.
      data_u_in_enable : in    std_logic;

      -- Stream strobe.
      data_u_enable : out   std_logic;

      -- Result transfer strobe.
      data_y_out_enable : out   std_logic;

      -- Extent along the reduction axis.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Active dimension lengths.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- STATE - OUTPUTS
  ------------------------------------------------------------------------------

  component accelerator_state_vector_output is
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

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Operand transfer strobe.
      data_u_in_enable : in    std_logic;

      -- Stream strobe.
      data_u_enable : out   std_logic;

      -- Result transfer strobe.
      data_y_out_enable : out   std_logic;

      -- Extent along the reduction axis.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Active dimension lengths.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_y_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_state_vector_state is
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

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Operand transfer strobe.
      data_u_in_enable : in    std_logic;

      -- Stream strobe.
      data_u_enable : out   std_logic;

      -- Result transfer strobe.
      data_x_out_enable : out   std_logic;

      -- Extent along the reduction axis.
      length_k_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Active dimension lengths.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_u_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_x_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  ------------------------------------------------------------------------------
  -- STATE - FEEDBACK
  ------------------------------------------------------------------------------

  component accelerator_state_matrix_state is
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

      -- Operand transfer strobes for the active dimensions.
      data_a_in_i_enable : in    std_logic;
      data_a_in_j_enable : in    std_logic;
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_a_i_enable : out   std_logic;
      data_a_j_enable : out   std_logic;
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_a_out_i_enable : out   std_logic;
      data_a_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_a_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_a_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_a_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_a_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_state_matrix_input is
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

      -- Operand transfer strobes for the active dimensions.
      data_b_in_i_enable : in    std_logic;
      data_b_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_b_i_enable : out   std_logic;
      data_b_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_b_out_i_enable : out   std_logic;
      data_b_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_b_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_b_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_b_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_b_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_state_matrix_output is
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

      -- Operand transfer strobes for the active dimensions.
      data_c_in_i_enable : in    std_logic;
      data_c_in_j_enable : in    std_logic;
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_c_i_enable : out   std_logic;
      data_c_j_enable : out   std_logic;
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_c_out_i_enable : out   std_logic;
      data_c_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_c_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_c_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand words.
      data_c_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_c_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

  component accelerator_state_matrix_feedforward is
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

      -- Operand transfer strobes for the active dimensions.
      data_d_in_i_enable : in    std_logic;
      data_d_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_d_i_enable : out   std_logic;
      data_d_j_enable : out   std_logic;

      -- Operand transfer strobes for the active dimensions.
      data_k_in_i_enable : in    std_logic;
      data_k_in_j_enable : in    std_logic;

      -- Stream strobes for the active dimensions.
      data_k_i_enable : out   std_logic;
      data_k_j_enable : out   std_logic;

      -- Result transfer strobes for the active dimensions.
      data_d_out_i_enable : out   std_logic;
      data_d_out_j_enable : out   std_logic;

      -- Active dimension lengths.
      size_d_i_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);
      size_d_j_in : in    std_logic_vector(CONTROL_SIZE - 1 downto 0);

      -- Input operand word.
      data_d_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Input operand word.
      data_k_in : in    std_logic_vector(DATA_SIZE - 1 downto 0);

      -- Result word.
      data_d_out : out   std_logic_vector(DATA_SIZE - 1 downto 0)
    );
  end component;

end package accelerator_state_vhdl_pkg;
