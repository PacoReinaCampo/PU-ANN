set -eu
GHDL=${GHDL:-ghdl}
OSVVM=${OSVVM:-../../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src}
for unit in OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default; do
  "$GHDL" -a --std=08 -frelaxed --work=osvvm "$OSVVM/$unit.vhd"
done
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/arithmetic/integer/scalar/model_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/top/model_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/pu/common/model_pu.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/pu/interface/ahb4/model_pu_ahb4.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/library/ann_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/pu/common/ann_model_pu_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/pu/interface/ahb4/ann_model_pu_ahb4_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/osvvm/library/ann_model_coverage_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/osvvm/application/architecture/pu/common/ann_model_pu_osvvm_monitor.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/osvvm/application/architecture/pu/interface/ahb4/ann_model_pu_ahb4_osvvm_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/osvvm/library/architecture/pu/common/ann_model_pu_osvvm_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/osvvm/library/architecture/pu/interface/ahb4/ann_model_pu_ahb4_osvvm_testbench.vhd
