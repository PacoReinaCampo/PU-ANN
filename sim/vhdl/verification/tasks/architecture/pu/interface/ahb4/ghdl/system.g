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
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../rtl/vhdl/code/architecture/pu/interface/ahb4/accelerator_pu_ahb4.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/tasks/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/tasks/vhdl/application/architecture/pu/common/ann_accelerator_pu_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/tasks/vhdl/application/architecture/pu/interface/ahb4/ann_accelerator_pu_ahb4_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/tasks/vhdl/library/architecture/pu/common/ann_accelerator_pu_tasks_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../verification/tasks/vhdl/library/architecture/pu/interface/ahb4/ann_accelerator_pu_ahb4_tasks_testbench.vhd
