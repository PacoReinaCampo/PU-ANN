###################################################################################
##                                            __ _      _     _                  ##
##                                           / _(_)    | |   | |                 ##
##                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |                 ##
##               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |                 ##
##              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |                 ##
##               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|                 ##
##                  | |                                                          ##
##                  |_|                                                          ##
##                                                                               ##
##                                                                               ##
##              Peripheral for MPSoC                                             ##
##              Multi-Processor System on Chip                                   ##
##                                                                               ##
###################################################################################

###################################################################################
##                                                                               ##
## Copyright (c) 2015-2016 by the author(s)                                      ##
##                                                                               ##
## Permission is hereby granted, free of charge, to any person obtaining a copy  ##
## of this software and associated documentation files (the "Software"), to deal ##
## in the Software without restriction, including without limitation the rights  ##
## to use, copy, modify, merge, publish, distribute, sublicense, and/or sell     ##
## copies of the Software, and to permit persons to whom the Software is         ##
## furnished to do so, subject to the following conditions:                      ##
##                                                                               ##
## The above copyright notice and this permission notice shall be included in    ##
## all copies or substantial portions of the Software.                           ##
##                                                                               ##
## THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR    ##
## IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,      ##
## FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE   ##
## AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER        ##
## LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, ##
## OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN     ##
## THE SOFTWARE.                                                                 ##
##                                                                               ##
## ============================================================================= ##
## Author(s):                                                                    ##
##   Paco Reina Campo <pacoreinacampo@queenfield.tech>                           ##
##                                                                               ##
###################################################################################

+define+UVM_NO_DPI
+incdir+../../../../../../../../../../validation/uvm/src
../../../../../../../../../../validation/uvm/src/uvm_pkg.sv
../../../../../../../../../../model/verilog/code/pkg/model_arithmetic_verilog_pkg.sv
../../../../../../../../../../model/verilog/code/pkg/model_math_verilog_pkg.sv
../../../../../../../../../../model/verilog/code/pkg/model_ann_controller_verilog_pkg.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/components/model_masked_multi_head_attention.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/components/model_masked_scaled_dot_product_attention.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/components/model_multi_head_attention.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/components/model_scaled_dot_product_attention.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/functions/model_layer_norm.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/functions/model_positional_encoding.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/inputs/model_inputs_vector.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/inputs/model_keys_vector.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/inputs/model_queries_vector.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/inputs/model_values_vector.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/top/model_controller.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/top/model_decoder.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/top/model_encoder.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/controller/fnn/standard/model_fnn.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/ann/controller/lstm/standard/model_lstm.sv
../../../../../../../../../../model/verilog/code/pkg/model_lstm_controller_verilog_pkg.sv
../../../../../../../../../../model/verilog/code/intelligence/modeling/lstm/convolutional/model_activation_gate_vector.sv
../../../../../../../../../../validation/tasks/verilog/library/ann_model_vectors.sv
../../../../../../../../../../validation/tasks/verilog/application/intelligence/ann_model_intelligence_design.sv
../../../../../../../../../../validation/uvm/library/ann_model_uvm_pkg.sv
../../../../../../../../../../validation/uvm/application/intelligence/ann_model_intelligence_uvm_design.sv
../../../../../../../../../../validation/uvm/library/intelligence/ann_model_intelligence_uvm_testbench.sv
