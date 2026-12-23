library ieee;
  use ieee.std_logic_1164.all;
  use work.ann_accelerator_vectors_pkg.all;

-- Define the register transactions shared by the SoC bus fixtures.
package ann_accelerator_soc_steps_pkg is

  -- Build the register transactions specific to this architecture.

  function arch_steps (
    -- Select halfword addressing for the narrower register interface.
    halfword : boolean
  ) return vector_array_t;

end package ann_accelerator_soc_steps_pkg;

package body ann_accelerator_soc_steps_pkg is

  -- Build the register transactions specific to this architecture.

  function arch_steps (
    -- Select halfword addressing for the narrower register interface.
    halfword : boolean
  ) return vector_array_t is

    -- Describe the dimensions of the current stimulus.
    variable shape       : word_t    := x"0000000000111211";
    variable bad_address : std_logic := '1';

  begin

    if halfword then
      bad_address := '0'; -- BackBone has no error response.
      shape       := x"0000000000001211";
    end if;

    return vector_array_t'(
      -- Distinct operands in banks 0 and 1.
      (('1', x"0000000000000000", x"0000000000000025"), (x"0000000000000000", '0')),
      (('1', x"0000000000000004", x"0000000000000005"), (x"0000000000000000", '0')),
      (('1', x"0000000000000100", x"0000000000000013"), (x"0000000000000000", '0')),
      (('1', x"0000000000000104", x"0000000000000007"), (x"0000000000000000", '0')),
      (('0', x"0000000000000000", x"0000000000000000"), (x"0000000000000025", '0')),
      (('0', x"0000000000000100", x"0000000000000000"), (x"0000000000000013", '0')),
      (('0', x"0000000000000200", x"0000000000000000"), (x"0000000000000000", bad_address)),
      -- SIMD: issue once, retire both lanes. Either alias selects the common command.
      (('1', x"0000000000000008", x"0000000000000001"), (x"0000000000000000", '0')),
      (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000001", '0')),
      (('0', x"000000000000010C", x"0000000000000000"), (x"0000000000000001", '0')),
      (('0', x"0000000000000010", x"0000000000000000"), (x"000000000000002A", '0')),
      (('0', x"0000000000000110", x"0000000000000000"), (x"000000000000001A", '0')),
      (('1', x"0000000000000108", x"0000000000000003"), (x"0000000000000000", '0')),
      (('0', x"0000000000000010", x"0000000000000000"), (x"0000000000000020", '0')),
      (('0', x"0000000000000110", x"0000000000000000"), (x"000000000000000C", '0')),
      (('1', x"0000000000000008", x"0000000000000008"), (x"0000000000000000", '0')),
      (('0', x"000000000000010C", x"0000000000000000"), (x"0000000000000000", '0')),
      -- Check common shape and abort with independent ANN samples.
      (('1', x"0000000000000014", x"0000000000111211"), (x"0000000000000000", '0')),
      (('0', x"0000000000000114", x"0000000000000000"), (shape, '0')),
      (('1', x"0000000000000030", x"0000000000000007"), (x"0000000000000000", '0')),
      (('1', x"0000000000000130", x"0000000000000008"), (x"0000000000000000", '0')),
      (('0', x"0000000000000030", x"0000000000000000"), (x"0000000000000007", '0')),
      (('0', x"0000000000000130", x"0000000000000000"), (x"0000000000000008", '0')),
      (('1', x"0000000000000008", x"0000000000000005"), (x"0000000000000000", '0')),
      (('0', x"000000000000010C", x"0000000000000000"), (x"0000000000000002", '0')),
      (('1', x"0000000000000108", x"0000000000000010"), (x"0000000000000000", '0')),
      (('0', x"000000000000000C", x"0000000000000000"), (x"0000000000000000", '0')),
      (('0', x"000000000000010C", x"0000000000000000"), (x"0000000000000000", '0'))
    );

  end function;

end package body ann_accelerator_soc_steps_pkg;
