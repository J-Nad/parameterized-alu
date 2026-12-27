@echo off
setlocal

pushd "%~dp0.." || exit /b 1

if not exist build mkdir build

echo === Directed verification ===
iverilog -g2005 -Wall -s alu_tb -o build/alu.vvp rtl/alu.v tb/alu_tb.v || goto :fail
vvp build/alu.vvp || goto :fail

echo === Exhaustive verification ===
iverilog -g2005 -Wall -s alu_exhaustive_tb -o build/alu_exhaustive.vvp rtl/alu.v tb/alu_exhaustive_tb.v || goto :fail
vvp build/alu_exhaustive.vvp || goto :fail

for %%W in (4 8 16 32) do (
    echo === Randomized and boundary verification: %%W-bit ===
    iverilog -g2005 -Wall -s alu_random_tb -Palu_random_tb.WIDTH=%%W -o build/alu_random_%%W.vvp rtl/alu.v tb/alu_random_tb.v || goto :fail
    vvp build/alu_random_%%W.vvp || goto :fail
)

echo === ALL VERIFICATION SUITES PASSED ===
popd
exit /b 0

:fail
echo === VERIFICATION FAILED ===
popd
exit /b 1