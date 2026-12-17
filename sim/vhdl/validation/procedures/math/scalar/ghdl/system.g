set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/math/scalar/model_scalar_cosh_function.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../model/vhdl/code/math/scalar/model_scalar_sinh_function.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/procedures/vhdl/library/ann_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/procedures/vhdl/application/math/ann_model_math_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../validation/procedures/vhdl/library/math/ann_model_math_procedures_testbench.vhd
