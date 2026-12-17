set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_core_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/top/accelerator_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/pu/common/accelerator_pu.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/mpsoc/common/accelerator_mpsoc.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/mpsoc/interface/apb4/accelerator_mpsoc_apb4.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/application/architecture/mpsoc/common/ann_accelerator_mpsoc_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/application/architecture/mpsoc/interface/apb4/ann_accelerator_mpsoc_apb4_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/application/architecture/mpsoc/common/ann_accelerator_mpsoc_types_monitor.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/application/architecture/mpsoc/interface/apb4/ann_accelerator_mpsoc_apb4_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/library/architecture/mpsoc/common/ann_accelerator_mpsoc_types_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/library/architecture/mpsoc/interface/apb4/ann_accelerator_mpsoc_apb4_types_testbench.vhd
