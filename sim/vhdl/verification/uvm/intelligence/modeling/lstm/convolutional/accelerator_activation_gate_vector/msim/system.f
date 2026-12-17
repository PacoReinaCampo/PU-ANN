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
+incdir+../../../../../../../../../../verification/uvm/src
../../../../../../../../../../verification/uvm/src/uvm_pkg.sv
../../../../../../../../../../rtl/verilog/code/pkg/accelerator/accelerator_arithmetic_verilog_pkg.sv
../../../../../../../../../../rtl/verilog/code/pkg/accelerator/accelerator_math_verilog_pkg.sv
../../../../../../../../../../rtl/verilog/code/pkg/accelerator/accelerator_core_verilog_pkg.sv
../../../../../../../../../../rtl/verilog/code/pkg/accelerator/accelerator_ann_controller_verilog_pkg.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/components/accelerator_masked_multi_head_attention.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/components/accelerator_masked_scaled_dot_product_attention.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/components/accelerator_multi_head_attention.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/components/accelerator_scaled_dot_product_attention.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/functions/accelerator_layer_norm.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/functions/accelerator_positional_encoding.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/inputs/accelerator_inputs_vector.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/inputs/accelerator_keys_vector.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/inputs/accelerator_queries_vector.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/inputs/accelerator_values_vector.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/top/accelerator_controller.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/top/accelerator_decoder.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/top/accelerator_encoder.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/controller/fnn/standard/accelerator_fnn.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/ann/controller/lstm/standard/accelerator_lstm.sv
../../../../../../../../../../rtl/verilog/code/intelligence/modeling/lstm/convolutional/accelerator_activation_gate_vector.sv
../../../../../../../../../../verification/tasks/verilog/library/ann_accelerator_vectors.sv
../../../../../../../../../../verification/tasks/verilog/application/intelligence/ann_accelerator_intelligence_design.sv
../../../../../../../../../../verification/uvm/library/ann_accelerator_uvm_pkg.sv
../../../../../../../../../../verification/uvm/application/intelligence/ann_accelerator_intelligence_uvm_design.sv
../../../../../../../../../../verification/uvm/library/intelligence/ann_accelerator_intelligence_uvm_testbench.sv
