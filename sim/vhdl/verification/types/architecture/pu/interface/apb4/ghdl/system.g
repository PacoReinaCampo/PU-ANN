set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_core_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/top/accelerator_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/pu/common/accelerator_top.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/pu/common/accelerator_pu.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/pu/interface/apb4/accelerator_pu_apb4.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/application/architecture/pu/common/ann_accelerator_pu_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/procedures/vhdl/application/architecture/pu/interface/apb4/ann_accelerator_pu_apb4_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/application/architecture/pu/common/ann_accelerator_pu_types_monitor.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/application/architecture/pu/interface/apb4/ann_accelerator_pu_apb4_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/library/architecture/pu/common/ann_accelerator_pu_types_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/types/library/architecture/pu/interface/apb4/ann_accelerator_pu_apb4_types_testbench.vhd
