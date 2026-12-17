set -eu
GHDL=${GHDL:-ghdl}
OSVVM=${OSVVM:-../../../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src}
for unit in OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default; do
  "$GHDL" -a --std=08 -frelaxed --work=osvvm "$OSVVM/$unit.vhd"
done
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_core_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/pkg/accelerator/accelerator_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/components/accelerator_masked_multi_head_attention.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/components/accelerator_masked_scaled_dot_product_attention.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/components/accelerator_multi_head_attention.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/components/accelerator_scaled_dot_product_attention.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/functions/accelerator_layer_norm.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/functions/accelerator_positional_encoding.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/inputs/accelerator_inputs_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/inputs/accelerator_keys_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/inputs/accelerator_queries_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/inputs/accelerator_values_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/top/accelerator_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/top/accelerator_decoder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/top/accelerator_encoder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/controller/fnn/standard/accelerator_fnn.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../rtl/vhdl/code/intelligence/modeling/ann/controller/lstm/standard/accelerator_lstm.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../verification/procedures/vhdl/library/ann_accelerator_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../verification/procedures/vhdl/application/intelligence/ann_accelerator_intelligence_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../verification/osvvm/library/ann_accelerator_coverage_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../verification/osvvm/application/intelligence/ann_accelerator_intelligence_osvvm_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../verification/osvvm/library/intelligence/ann_accelerator_intelligence_osvvm_testbench.vhd
