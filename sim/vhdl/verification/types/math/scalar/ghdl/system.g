set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_divider.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_cosh_function.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/math/scalar/accelerator_scalar_sinh_function.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/procedures/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/procedures/vhdl/application/math/ann_accelerator_math_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/types/application/math/ann_accelerator_math_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/types/library/math/ann_accelerator_math_types_testbench.vhd
