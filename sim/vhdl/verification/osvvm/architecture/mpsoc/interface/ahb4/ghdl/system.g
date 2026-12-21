set -eu
GHDL=${GHDL:-ghdl}
OSVVM=${OSVVM:-../../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src}
for unit in OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default; do
  "$GHDL" -a --std=08 -frelaxed --work=osvvm "$OSVVM/$unit.vhd"
done
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_core_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/top/accelerator_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/pu/common/accelerator_top.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/pu/common/accelerator_pu.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/mpsoc/common/accelerator_mpsoc.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/mpsoc/interface/ahb4/accelerator_mpsoc_ahb4.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/application/architecture/mpsoc/common/ann_accelerator_mpsoc_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/application/architecture/mpsoc/interface/ahb4/ann_accelerator_mpsoc_ahb4_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/osvvm/library/ann_accelerator_coverage_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/osvvm/application/architecture/mpsoc/common/ann_accelerator_mpsoc_osvvm_monitor.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/osvvm/application/architecture/mpsoc/interface/ahb4/ann_accelerator_mpsoc_ahb4_osvvm_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/osvvm/library/architecture/mpsoc/common/ann_accelerator_mpsoc_osvvm_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/osvvm/library/architecture/mpsoc/interface/ahb4/ann_accelerator_mpsoc_ahb4_osvvm_testbench.vhd
