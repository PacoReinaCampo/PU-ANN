set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/arithmetic/float/scalar/accelerator_scalar_float_multiplier.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/algebra/vector/accelerator_dot_product.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../rtl/vhdl/code/algebra/matrix/accelerator_matrix_transpose.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/procedures/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/procedures/vhdl/application/algebra/ann_accelerator_algebra_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/types/application/algebra/ann_accelerator_algebra_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../verification/types/library/algebra/ann_accelerator_algebra_types_testbench.vhd
