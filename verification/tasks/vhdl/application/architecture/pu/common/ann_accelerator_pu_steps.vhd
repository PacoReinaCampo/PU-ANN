library ieee;
  use ieee.std_logic_1164.all;
  use work.ann_accelerator_vectors_pkg.all;

-- Define the register transactions shared by the PU bus fixtures.
package ann_accelerator_pu_steps_pkg is

  -- Build the register transactions specific to this architecture.

  function arch_steps (
    -- Select halfword addressing for the narrower register interface.
    halfword : boolean
  ) return vector_array_t;

end package ann_accelerator_pu_steps_pkg;

package body ann_accelerator_pu_steps_pkg is

  -- Build the register transactions specific to this architecture.

  function arch_steps (
    -- Select halfword addressing for the narrower register interface.
    halfword : boolean
  ) return vector_array_t is

    -- Track address validity while evaluating the transfer.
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

end package body ann_accelerator_pu_steps_pkg;
