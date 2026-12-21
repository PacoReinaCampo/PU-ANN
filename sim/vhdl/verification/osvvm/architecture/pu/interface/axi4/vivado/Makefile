TOP := ann_accelerator_pu_axi4_osvvm_testbench
SETTINGS := ../../../../../../../../../settings64_vivado.sh
ifdef XILINX_VIVADO
export PATH := $(XILINX_VIVADO)/bin:$(PATH)
else
export PATH := $(shell . "$(SETTINGS)" && printf '%s' "$$PATH")
endif
OSVVM ?= ../../../../../../../../../../../../Peripheral/MPSoC-NoC/verification/osvvm/src
export OSVVM
OSVVM_FILES := $(addsuffix .vhd,OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default)

.PHONY: all build simulate test check clean replay
all: simulate
test: simulate

GHDL ?= $(or $(GHDL_OSVVM),$(shell command -v ghdl-llvm || echo ghdl))
export GHDL

check:
	@set -eu; set -f; \
	paths=$$(awk '/^[[:space:]]*(#|\/\/|$$)/ {next} \
	  {p=$$NF; sub(/^\+incdir\+/, "", p); if (p !~ /^\.\.\//) {if (p ~ /[.](vhd|sv)$$/) exit 1; next} \
	   root=p; sub(/^(\.\.\/)+/, "", root); if (root ~ /\/\.\.\//) exit 1; sub(/\/.*/, "", root); \
	   if (root != "rtl" && root != "verification" || seen[FILENAME,p]++) exit 1; \
	   if (FILENAME != "system.unit") {roots[root]++; if (p ~ "/$(TOP)[.](sv|vhd)$$") found=1} print p} \
	  END {if (!roots["rtl"] || !roots["verification"] || !found) exit 1}' system.prj); \
	for path in $$paths; do test -e "$$path" || { echo "Missing source: $$path"; exit 1; }; done
	@for unit in $(OSVVM_FILES); do test -f "$(OSVVM)/$$unit" || { echo "Missing OSVVM source: $$unit"; exit 1; }; done
	@echo "OK verification -> rtl $(TOP) (vivado)"

# XSim 2022.2 cannot elaborate OSVVM protected coverage objects.
# Run the DUT in XSim and check its actual trace with the native OSVVM bench.
build: check
	xvhdl --2008 -work osvvm $(addprefix $(OSVVM)/,$(OSVVM_FILES))
	xvhdl -prj system.prj
	xelab --timescale 1ns/1ps -s system work.$(TOP)_trace

simulate: build
	rm -f system.trace
	xsim system -runall -log system.log
	@grep -q 'TRACE COMPLETE ' system.log && ! grep -Eq 'Fatal:|Failure:|FATAL_ERROR|ERROR:|assertion failure' system.log
	$(MAKE) replay

replay:
	@test -s system.trace
	sh ../ghdl/system.g
	$(GHDL) -e --std=08 -frelaxed $(TOP)
	$(GHDL) -r --std=08 -frelaxed $(TOP) -gREPLAY=true --assert-level=error --ieee-asserts=disable-at-0 > coverage.log
	@grep 'PASS ' coverage.log

clean:
	rm -f system.trace coverage.log work-obj08.cf osvvm-obj08.cf *.o $(TOP)
	rm -rf xsim.dir .Xil
	rm -f system.wdb xsim*.jou system.log xsim*.log xvlog*.log xvhdl*.log xelab*.log xvlog.pb xvhdl.pb xelab.pb tr_db.log
