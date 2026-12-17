set -eu
GHDL=${GHDL:-ghdl}
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_multiplier.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/procedures/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/procedures/vhdl/application/arithmetic/ann_accelerator_arithmetic_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/types/application/arithmetic/ann_accelerator_arithmetic_types_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../verification/types/library/arithmetic/ann_accelerator_arithmetic_types_testbench.vhd
