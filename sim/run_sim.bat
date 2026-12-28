@echo off
setlocal
pushd "%~dp0.."
if not exist wave mkdir wave

where iverilog >nul 2>nul
if errorlevel 1 (
    echo ERROR: iverilog was not found. Install Icarus Verilog and add it to PATH.
    popd
    exit /b 1
)

where vvp >nul 2>nul
if errorlevel 1 (
    echo ERROR: vvp was not found. Install Icarus Verilog and add it to PATH.
    popd
    exit /b 1
)

iverilog -g2012 -o sim\uart_top_tb.vvp rtl\baud_rate_generator.v rtl\uart_tx.v rtl\uart_rx.v rtl\uart_top.v tb\uart_top_tb.v
if errorlevel 1 (
    echo ERROR: Compilation failed.
    popd
    exit /b 1
)

vvp sim\uart_top_tb.vvp
set sim_status=%errorlevel%
popd
exit /b %sim_status%
