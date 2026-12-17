library ieee;
use ieee.std_logic_1164.all;
use work.ann_accelerator_vectors.all;

package ann_accelerator_pu_steps is
  function arch_steps(halfword : boolean) return vector_array_t;
end package;

package body ann_accelerator_pu_steps is
  function arch_steps(halfword : boolean) return vector_array_t is
    variable bad_address : std_logic := '1';
  begin
    if halfword then
      bad_address := '0'; -- BackBone has no error response.
    end if;
    return vector_array_t'(
      -- SISD: the second bank must not alias the first.
      (('1', x"0000000000000000", x"0000000000000025"), (x"0000000000000000", '0')),
      (('0', x"0000000000000100", x"0000000000000000"), (x"0000000000000000", bad_address)),
      (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000025", '0')),
      (('1', x"0000000000000004", x"0000000000000005"), (x"0000000000000000", '0')),
      (('1', x"0000000000000008", x"0000000000000003"), (x"0000000000000000", '0')),
      (('0', x"0000000000000010", x"0000000000000000"), (x"0000000000000020", '0'))
    );
  end function;
end package body;
