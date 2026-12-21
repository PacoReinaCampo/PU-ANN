@echo off
setlocal
cd /d "%~dp0"
call "..\..\..\..\..\..\..\..\..\settings64_vivado.bat"
set "top=ann_accelerator_pu_ahb4_osvvm_testbench"
if not defined OSVVM set "OSVVM=..\..\..\..\..\..\..\..\..\..\..\..\Peripheral\MPSoC-NoC\verification\osvvm\src"
for %%F in (OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default) do (
  call xvhdl --2008 -work osvvm "%OSVVM%\%%F.vhd" || exit /b 1
)
call xvhdl -prj system.prj || exit /b 1
call xelab --timescale 1ns/1ps -s system work.%top%_trace || exit /b 1
if exist system.trace del system.trace
call xsim system -runall -log system.log || exit /b 1
findstr /c:"TRACE COMPLETE " system.log >nul || exit /b 1
findstr /c:"Fatal:" /c:"Failure:" /c:"ERROR:" /c:"FATAL_ERROR" /r /c:"UVM_ERROR *: *[1-9]" /c:"UVM_FATAL *: *[1-9]" system.log >nul && exit /b 1
if not defined GHDL_OSVVM set "GHDL_OSVVM=ghdl"
for %%F in (OsvvmScriptSettingsPkg TextUtilPkg ResolutionPkg NamePkg OsvvmGlobalPkg VendorCovApiPkg TranscriptPkg AlertLogPkg NameStorePkg MessageListPkg SortListPkg_int RandomBasePkg RandomPkg RandomProcedurePkg CoveragePkg OsvvmScriptSettingsPkg_default) do (
  "%GHDL_OSVVM%" -a --std=08 -frelaxed --work=osvvm "%OSVVM%\%%F.vhd" || exit /b 1
)
for /f "tokens=3" %%F in (system.prj) do "%GHDL_OSVVM%" -a --std=08 -frelaxed "%%F" || exit /b 1
"%GHDL_OSVVM%" -e --std=08 -frelaxed %top% || exit /b 1
"%GHDL_OSVVM%" -r --std=08 -frelaxed %top% -gREPLAY=true --assert-level=error --ieee-asserts=disable-at-0 > coverage.log || exit /b 1
findstr /c:"PASS " coverage.log >nul || exit /b 1
exit /b 0
