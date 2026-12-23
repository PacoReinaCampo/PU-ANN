library ieee;
  use ieee.std_logic_1164.all;

library osvvm;
  use osvvm.CoveragePkg.all;

-- Register a distinct coverage model for each testbench.
package ann_accelerator_coverage_pkg is

  -- Allocate OSVVM bins for the vector indices.

  impure function create_coverage (
    -- Identify the coverage model in OSVVM reports.
    name : string;
    count : positive
  ) return CoverageIDType;

  -- Set up cross coverage for paired sample values.

  impure function create_cross (
    -- Identify the coverage model in OSVVM reports.
    name : string;
    has_flag : boolean := true
  ) return CoverageIDType;

  -- Record both sample values in the functional cross.

  procedure sample_cross (
    -- Associate these samples with their coverage model.
    id : CoverageIDType;
    a  : std_logic;
    b  : std_logic
  );

end package ann_accelerator_coverage_pkg;

package body ann_accelerator_coverage_pkg is

  -- Allocate OSVVM bins for the vector indices.

  impure function create_coverage (
    -- Identify the coverage model in OSVVM reports.
    name : string;
    count : positive
  ) return CoverageIDType is

    -- Keep the allocated coverage handle for bin registration.
    variable id : CoverageIDType;

  begin

    id := NewID(name);
    AddBins(id, GenBin(0, count - 1));
    return id;

  end function;

  -- Set up cross coverage for paired sample values.

  impure function create_cross (
    -- Identify the coverage model in OSVVM reports.
    name : string;
    has_flag : boolean := true
  ) return CoverageIDType is

    -- Keep the allocated coverage handle for bin registration.
    variable id : CoverageIDType;

  begin

    id := NewID(name);

    if has_flag then
      AddCross(id, GenBin(0, 1), GenBin(0, 1));
    else
      -- BackBone has no error channel.
      AddCross(id, GenBin(0, 1), GenBin(0));
    end if;

    return id;

  end function;

  -- Record both sample values in the functional cross.

  procedure sample_cross (
    -- Associate these samples with their coverage model.
    id : CoverageIDType;
    a  : std_logic;
    b  : std_logic
  ) is
  begin

    -- Exclude unresolved values from functional coverage.
    a_unknown_coverage_sample : assert not is_x(a) and not is_x(b) report "Unknown coverage sample" severity failure;
    ICover(id, (boolean'pos(a = '1'), boolean'pos(b = '1')));

  end procedure;

end package body ann_accelerator_coverage_pkg;
