# UART architecture

## Frame format and data flow

The design uses the common 8-N-1 UART frame: an idle-high line, a low start bit, eight data bits in least-significant-bit-first order, and a high stop bit. There is no parity bit. In the current integration, the transmitter output is connected directly to the receiver input:

```text
data_in + wr_enb -> TX FSM -> tx_temp -> RX synchronizer/FSM -> data_out + rdy
                           ^                         ^
                           +--- baud enables --------+
```

At the top level, `wr_enb` asks the transmitter to capture `data_in`. The TX FSM serializes the captured byte. The RX FSM detects and samples the serial frame, then publishes the received byte on `data_out` and raises `rdy` after a valid high stop-bit sample. `rdy_clr` clears the ready indication.

## Modules

### `baud_rate_generator`

Two counters make one-cycle clock enables. The TX counter resets after count 5207, so its period is 5208 clocks: `50,000,000 / 5208 ≈ 9600.6` baud. The RX counter resets after count 325, so its period is 326 clocks: `50,000,000 / 326 ≈ 153,374` Hz, close to 16 times 9600 baud. These are enable pulses; the modules continue to use the 50 MHz clock.

### `uart_tx`

The transmitter has `IDLE`, `START`, `DATA`, and `STOP` states. In `IDLE`, it holds `tx` high and captures a byte when `wr_enb` is asserted. On TX enables it drives the start bit low, emits the data bits indexed from 0 through 7, then drives the stop bit high and returns to idle. `busy` is high whenever the FSM is outside `IDLE`.

### `uart_rx`

The asynchronous serial input passes through `rx_sync1` and `rx_sync2`. The receiver FSM detects low in `IDLE`, then uses RX enables and a 4-bit sample counter. It qualifies the start bit at sample count 7, samples each data bit at count 15, and samples the stop bit at count 15. Bits are stored into `temp_reg[index]` from index 0 through 7. A high stop sample transfers the byte to `data_out` and asserts `rdy`; `rdy_cr` clears `rdy`.

The start transition is detected between RX enables, so the exact midpoint phase depends on when the synchronized falling edge arrives relative to the RX enable. The logic uses integer clock enables and does not implement majority voting across samples.

### `uart_top`

The top-level instantiates the divider, TX, and RX, shares reset and clock, and connects `tx_temp` to the receiver. It exposes the parallel write interface, `busy`, the received byte, and `rdy`.

## Reset and RTL style observations

Each sequential block uses a synchronous, active-high reset. State, output, and working registers are initialized in the relevant reset branches. Clocked state updates use nonblocking assignments, which is appropriate for this style of sequential RTL. The counters and state registers have explicit widths. The FSM encodings are Verilog parameters and are not typed `enum`s.

The RX synchronizer is a two-stage synchronizer for the serial input. No additional synchronizer is present for the parallel control inputs; the top-level interface assumes they are synchronous to `clk`. This review is based on the current RTL and does not replace target-specific synthesis, timing, or CDC analysis.
