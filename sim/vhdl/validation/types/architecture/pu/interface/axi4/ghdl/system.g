set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/arithmetic/integer/scalar/model_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/top/model_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/pu/common/model_pu.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/pu/interface/axi4/model_pu_axi4.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/library/ann_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/pu/common/ann_model_pu_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/pu/interface/axi4/ann_model_pu_axi4_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/application/architecture/pu/common/ann_model_pu_types_monitor.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/application/architecture/pu/interface/axi4/ann_model_pu_axi4_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/library/architecture/pu/common/ann_model_pu_types_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/library/architecture/pu/interface/axi4/ann_model_pu_axi4_types_testbench.vhd
