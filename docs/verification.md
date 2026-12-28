# Verification notes

## Existing testbench

`tb/uart_top_tb.v` instantiates `uart_top`, generates a 50 MHz clock with a 20 ns period, applies reset, and sends bytes through the top-level write interface. Since `uart_top` connects TX directly to RX, each transmitted byte is checked as a loopback receive. The testbench clears `rdy` between transactions and writes a VCD file to `wave/uart_wave.vcd`.

## Simulation method

From the repository root, run `sim\run_sim.bat` with Icarus Verilog installed. The script compiles the RTL and testbench with `iverilog`, then executes the resulting image using `vvp`. Open the VCD in GTKWave with `gtkwave wave\uart_wave.vcd`.

## Recorded loopback cases

| Test | Transmitted | Received | Reported result |
|---|---:|---:|---|
| 1 | `0x41` | `0x41` | PASS |
| 2 | `0x55` | `0x55` | PASS |

These cases check two values through the integrated TX-to-RX path. They are not evidence of exhaustive data coverage or of error handling under framing faults, noisy inputs, arbitrary reset timing, or hardware conditions.

## Testbench limitations

The current testbench prints `TEST n PASSED` or `TEST n FAILED`, but a mismatch does not call `$fatal` or otherwise produce a nonzero simulator exit status. Its global timeout prints an error and calls `$finish`, which also may appear as a successful process exit. Therefore, inspect the printed results when running the current bench. A future verification improvement is to use explicit failure termination and bounded per-test waits; no such behavior is claimed as implemented here.
