set -eu
GHDL=${GHDL:-ghdl}
OSVVM=${OSVVM:-../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src}
for unit in OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default; do
  "$GHDL" -a --std=08 -frelaxed --work=osvvm "$OSVVM/$unit.vhd"
done
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_multiplier.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/procedures/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/procedures/vhdl/application/arithmetic/ann_accelerator_arithmetic_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/osvvm/library/ann_accelerator_coverage_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/osvvm/application/arithmetic/ann_accelerator_arithmetic_osvvm_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/osvvm/library/arithmetic/ann_accelerator_arithmetic_osvvm_testbench.vhd
