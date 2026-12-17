set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/pkg/model_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/arithmetic/integer/scalar/model_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/top/model_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/pu/common/model_pu.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/soc/common/model_soc.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../model/vhdl/code/architecture/soc/interface/tl/model_soc_tl.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/library/ann_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/soc/common/ann_model_soc_steps.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/procedures/vhdl/application/architecture/soc/interface/tl/ann_model_soc_tl_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/application/architecture/soc/common/ann_model_soc_types_monitor.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/application/architecture/soc/interface/tl/ann_model_soc_tl_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/library/architecture/soc/common/ann_model_soc_types_clock.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../validation/types/library/architecture/soc/interface/tl/ann_model_soc_tl_types_testbench.vhd
