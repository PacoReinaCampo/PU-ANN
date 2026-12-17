set -eu
GHDL=${GHDL:-ghdl}
OSVVM=${OSVVM:-../../../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src}
for unit in OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default; do
  "$GHDL" -a --std=08 -frelaxed --work=osvvm "$OSVVM/$unit.vhd"
done
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/pkg/model_arithmetic_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/pkg/model_math_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/pkg/model_ann_controller_vhdl_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/components/model_masked_multi_head_attention.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/components/model_masked_scaled_dot_product_attention.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/components/model_multi_head_attention.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/components/model_scaled_dot_product_attention.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/functions/model_layer_norm.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/functions/model_positional_encoding.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/inputs/model_inputs_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/inputs/model_keys_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/inputs/model_queries_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/inputs/model_values_vector.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/top/model_controller.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/top/model_decoder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/top/model_encoder.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/controller/fnn/standard/model_fnn.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../model/vhdl/code/intelligence/modeling/ann/controller/lstm/standard/model_lstm.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../validation/procedures/vhdl/library/ann_model_vectors.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../validation/procedures/vhdl/application/intelligence/ann_model_intelligence_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../validation/osvvm/library/ann_model_coverage_pkg.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../validation/osvvm/application/intelligence/ann_model_intelligence_osvvm_design.vhd
"$GHDL" -a --std=08 -frelaxed ../../../../../../../../../../validation/osvvm/library/intelligence/ann_model_intelligence_osvvm_testbench.vhd
