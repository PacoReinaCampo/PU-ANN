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
  use std.textio.all;
  use ieee.std_logic_textio.all;

-- Collect and print sample frequencies for each random distribution.
package accelerator_model_pkg is

  -- Store the integer samples for collective processing.

  type integer_array_t is array(integer range <>) of integer;

  -- Initialize the test context before driving samples.

  procedure test_init (
    -- Identify the current test in the simulation log.
    test_name : string;
    -- Collect values by index for reporting.
    variable results : inout integer_array_t
  );

  -- Initialize the test context before driving samples.

  procedure test_init (
    -- Identify the current test in the simulation log.
    test_name : string;
    -- Collect values by index for reporting.
    variable results : inout integer_array_t;
    variable count   : inout natural
  );

  -- Collect the test results for subsequent reporting.

  procedure accumulate_results (
    -- Index the histogram by value and limit preview output by sample number.
    int_val : integer;
    num     : integer;
    -- Collect values by index for reporting.
    variable results : inout integer_array_t
  );

  -- Write the collected results to the simulation output.

  procedure print_results (
    -- Collect values by index for reporting.
    results : integer_array_t
  );

end accelerator_model_pkg;

package body accelerator_model_pkg is

  -- Initialize the test context before driving samples.

  procedure test_init (
    -- Identify the current test in the simulation log.
    test_name : string;
    -- Collect values by index for reporting.
    variable results : inout integer_array_t
  ) is
  begin

    write(OUTPUT, LF&LF & test_name & LF);
    results := (results'range => 0);
    write(OUTPUT, "1st 20 values = ");

  end;

  -- Initialize the test context before driving samples.

  procedure test_init (
    -- Identify the current test in the simulation log.
    test_name : string;
    -- Collect values by index for reporting.
    variable results : inout integer_array_t;
    variable count   : inout natural
  ) is
  begin

    count   := count + 1;
    write(OUTPUT, LF&LF & "Test " & integer'image(count) & ": " & test_name & LF);
    results := (results'range => 0);
    write(OUTPUT, "1st 20 values = ");

  end;

  -- Collect the test results for subsequent reporting.

  procedure accumulate_results (
    -- Index the histogram by value and limit preview output by sample number.
    int_val : integer;
    num     : integer;
    -- Collect values by index for reporting.
    variable results : inout integer_array_t
  ) is
  begin

    results(int_val) := results(int_val) + 1;

    if num < 20 then
      write(OUTPUT, integer'image(int_val) & " ");
    end if;

  end;

  -- Write the collected results to the simulation output.

  procedure print_results (
    -- Collect values by index for reporting.
    results : integer_array_t
  ) is
  begin

    write(OUTPUT, LF & "Accumulated Results.  Expecting approximately 1000 of each per weight." & LF);

    for i in results'range loop

      if results(i) > 0 then
        write(OUTPUT, "**  ");
        write(OUTPUT, integer'image(i) & " : " & integer'image(results(i)) & LF);
      end if;

    end loop;

  end;

end accelerator_model_pkg;
