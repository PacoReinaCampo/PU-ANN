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
##              PU-ANN                                                           ##
##              Synthesis Test Makefile                                          ##
##                                                                               ##
###################################################################################

###################################################################################
##                                                                               ##
## Copyright (c) 2018-2019 by the author(s)                                      ##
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
##   Francisco Javier Reina Campo <pacoreinacampo@queenfield.tech>               ##
##                                                                               ##
###################################################################################

set sources [list \
  ../../../../rtl/vhdl/code/pkg/accelerator/accelerator_arithmetic_vhdl_pkg.vhd \
  ../../../../rtl/vhdl/code/pkg/accelerator/accelerator_math_vhdl_pkg.vhd \
  ../../../../rtl/vhdl/code/pkg/accelerator/accelerator_core_vhdl_pkg.vhd \
  ../../../../rtl/vhdl/code/pkg/accelerator/accelerator_ann_controller_vhdl_pkg.vhd \
  ../../../../rtl/vhdl/code/arithmetic/integer/scalar/accelerator_scalar_integer_adder.vhd \
  ../../../../rtl/vhdl/code/intelligence/modeling/ann/top/accelerator_controller.vhd \
  ../../../../rtl/vhdl/code/architecture/pu/common/accelerator_top.vhd \
  ../../../../rtl/vhdl/code/architecture/pu/common/accelerator_pu.vhd \
  ../../../../rtl/vhdl/code/architecture/pu/interface/bb/accelerator_pu_bb.vhd]

read_vhdl -vhdl2008 $sources
read_xdc system.xdc

# Use the same neural datapath as the verification testbench.
synth_design -part xc7z020clg484-1 -mode out_of_context -top accelerator_pu_bb -generic ENABLE_ACCELERATOR_TOP=true

opt_design
# Prioritize the combinational peripheral read path during placement.
place_design -directive ExtraTimingOpt
phys_opt_design -directive AggressiveExplore
route_design

# Optimize only if the routed design misses its setup budget.
if {[get_property SLACK [get_timing_paths -delay_type max -max_paths 1]] < 0} {
  phys_opt_design -directive AggressiveExplore
  route_design
}

report_utilization -file utilization.rpt
report_timing_summary -file timing.rpt

write_edif -force system.edif
write_checkpoint -force system.dcp

# Returning success requires both setup and hold closure.
foreach delay {max min} {
  set slack [get_property SLACK [get_timing_paths -delay_type $delay -max_paths 1]]
  if {$slack eq "" || $slack < 0} {
    error "Timing check failed ($delay delay, slack $slack ns). See timing.rpt."
  }
}

close_project
