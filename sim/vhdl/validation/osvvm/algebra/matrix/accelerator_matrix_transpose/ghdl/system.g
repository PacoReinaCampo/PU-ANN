set -eu
GHDL=${GHDL:-ghdl}
OSVVM=${OSVVM:-../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src}
for unit in OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default; do
  "$GHDL" -a --std=08 -frelaxed --work=osvvm "$OSVVM/$unit.vhd"
done
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../model/vhdl/code/algebra/vector/model_dot_product.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../model/vhdl/code/algebra/matrix/model_matrix_transpose.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/procedures/vhdl/library/ann_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/procedures/vhdl/application/algebra/ann_model_algebra_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/osvvm/library/ann_model_coverage_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/osvvm/application/algebra/ann_model_algebra_osvvm_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../validation/osvvm/library/algebra/ann_model_algebra_osvvm_testbench.vhd
