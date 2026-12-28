# 8-bit UART Communication Controller

A synthesizable Verilog UART controller with a simulation testbench. The current top-level connects its transmitter directly to its receiver, allowing loopback checks in simulation.

## Design specifications

| Item | Configuration |
|---|---|
| RTL language | Verilog HDL |
| Input clock | 50 MHz (20 ns period in the testbench) |
| Nominal baud | Approximately 9600 |
| Frame | 1 start bit, 8 data bits, 1 stop bit, no parity |
| Data order | LSB first |
| Receiver sampling | 16x enable, with start-bit midpoint qualification |
| Top-level setup | TX-to-RX loopback |

The baud generator counts 5,208 input clocks per TX enable, giving approximately 9600.6 baud. Its RX enable period is 326 input clocks, or approximately 153,374 enables per second (about 16x 9600). These values come from integer clock division.

## Architecture

`uart_top` combines the baud enable generator, transmitter, and receiver. The TX output is wired internally to RX. See [docs/architecture.md](docs/architecture.md) for module interfaces and data flow.

## Repository layout

```text
rtl/    Synthesizable Verilog modules
tb/     Verilog testbench
sim/    Simulation script and compiled simulator output
wave/   GTKWave VCD output
docs/   Architecture and verification notes
```

## Simulate with Icarus Verilog

Install Icarus Verilog and add `iverilog` and `vvp` to `PATH`. From the repository root, run:

```bat
sim\run_sim.bat
```

The script compiles the four RTL files and `tb/uart_top_tb.v`, runs the testbench, and writes `wave/uart_wave.vcd`. The generated `.vvp` and `.vcd` files are ignored by Git.

The equivalent commands are:

```bat
iverilog -g2012 -o sim\uart_top_tb.vvp rtl\baud_rate_generator.v rtl\uart_tx.v rtl\uart_rx.v rtl\uart_top.v tb\uart_top_tb.v
vvp sim\uart_top_tb.vvp
```

## View waveforms in GTKWave

Install GTKWave and open the generated file:

```bat
gtkwave wave\uart_wave.vcd
```

Useful signals include `clk`, `rst`, `wr_enb`, `data_in`, `busy`, `rdy`, and `data_out`; expand `dut` to inspect internal state and baud enables. GTKWave is optional and is not launched by the simulation script.

## Simulation Waveforms

### Full loopback overview

![Full UART loopback simulation showing the two transmitted and received bytes](wave/uart_loopback_overview.png)

This screenshot shows the complete loopback simulation, including both transmitted bytes (`0x41` and `0x55`) and their matching received values.

### UART bit timing

![Zoomed UART frame showing the start bit, eight data bits, and stop bit](wave/uart_bit_timing.png)

This close-up shows one UART frame on the serial line: the low start bit, eight LSB-first data bits, and the high stop bit.
## Existing verification

The current testbench exercises two loopback bytes: `0x41` and `0x55`. Both were reported as passed in the existing project history. Run the simulation script to reproduce them; see [docs/verification.md](docs/verification.md) for the methodology and testbench limitations. These checks do not establish coverage of all byte patterns, malformed frames, reset corner cases, or physical hardware behavior.

## Possible future improvements

- Make test failures affect the simulator exit status and add a bounded wait per transaction.
- Add tests for all bit patterns, back-to-back traffic, reset during activity, and invalid stop bits.
- Parameterize clock and baud settings, and verify divider rounding and error bounds.
- Add separate TX/RX interfaces and integration tests beyond internal loopback.
- Add synthesis, lint, and timing checks for a target FPGA when one is selected.
