-----------------------------------------------------------------------------------
--                                            __ _      _     _                  --
--                                           / _(_)    | |   | |                 --
--                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 --
--               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 --
--              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 --
--               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 --
--                  | |                                                          --
--                  |_|                                                          --
--                                                                               --
--                                                                               --
--              PU-ANN                                                           --
--              Numerical accelerator model                                      --
--                                                                               --
-----------------------------------------------------------------------------------

-----------------------------------------------------------------------------------
--                                                                               --
-- Copyright (c) 2020-2024 by the author(s)                                      --
--                                                                               --
-- Permission is hereby granted, free of charge, to any person obtaining a copy  --
-- of this software and associated documentation files (the "Software"), to deal --
-- in the Software without restriction, including without limitation the rights  --
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     --
-- copies of the Software, and to permit persons to whom the Software is         --
-- furnished to do so, subject to the following conditions:                      --
--                                                                               --
-- The above copyright notice and this permission notice shall be included in    --
-- all copies or substantial portions of the Software.                           --
--                                                                               --
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    --
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      --
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   --
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        --
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, --
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     --
-- THE SOFTWARE.                                                                 --
--                                                                               --
-- ============================================================================= --
-- Author(s):                                                                    --
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           --
--                                                                               --
-----------------------------------------------------------------------------------

with accelerator_vector_content_based_addressing;
with accelerator_matrix_content_based_addressing;
with accelerator_addressing;

procedure accelerator_addressing_test is
begin
  declare
    actual : constant accelerator_vector_content_based_addressing.Vector := accelerator_vector_content_based_addressing.Evaluate(2, 2, (0.375, 0.75), 0.5, (0.625, 0.125, 0.5, 0.875));
    expected : constant accelerator_vector_content_based_addressing.Vector (0 .. 1) := (0.4520825428991534, 0.5479174571008466);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "vector_content_based_addressing";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_matrix_content_based_addressing.Vector := accelerator_matrix_content_based_addressing.Evaluate(2, 2, 2, (0.5, 0.875, 0.375, 0.75), (0.625, 0.125), (0.75, 0.25, 0.625, 0.125));
    expected : constant accelerator_matrix_content_based_addressing.Vector (0 .. 3) := (0.5138184442206989, 0.4861815557793012, 0.5029114098607035, 0.4970885901392965);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "matrix_content_based_addressing";
      end if;
    end loop;
  end;
  declare
    actual : constant accelerator_addressing.Vector := accelerator_addressing.Evaluate(2, 2, (0.375, 0.75), 0.5, 0.5, (0.75, 0.25), 1.25, (0.125, 0.5, 0.875, 0.375), (0.25, 0.625));
    expected : constant accelerator_addressing.Vector (0 .. 1) := (0.44643241733089095, 0.5535675826691091);
  begin
    if actual'Length /= expected'Length then raise Program_Error; end if;
    for i in expected'Range loop
      if not (abs (actual(i) - expected(i)) < 1.0E-10) then
        raise Program_Error with "addressing";
      end if;
    end loop;
  end;
end accelerator_addressing_test;
