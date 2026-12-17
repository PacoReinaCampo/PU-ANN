set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/arithmetic/integer/scalar/model_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/top/model_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/pu/common/model_pu.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/mpsoc/common/model_mpsoc.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/mpsoc/interface/ahb4/model_mpsoc_ahb4.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/library/ann_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/mpsoc/common/ann_model_mpsoc_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/mpsoc/interface/ahb4/ann_model_mpsoc_ahb4_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/application/architecture/mpsoc/common/ann_model_mpsoc_types_monitor.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/application/architecture/mpsoc/interface/ahb4/ann_model_mpsoc_ahb4_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/library/architecture/mpsoc/common/ann_model_mpsoc_types_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/library/architecture/mpsoc/interface/ahb4/ann_model_mpsoc_ahb4_types_testbench.vhd
