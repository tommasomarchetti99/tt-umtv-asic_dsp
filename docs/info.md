

## How it works

**UMTV ASIC** (`tt_um_tommasomarchetti99_umtv_asic`) is a testing unit designed to automate electrical characterization of non-epitaxial oxide semiconductor (NEOS) memory arrays at 50 MHz on Sky130 (1×1 Tiny Tapeout tile).

Incoming SPI transactions (`CS`, `SPI_clk`, `MOSI`) pass through a clock-domain crossing (CDC) synchronizer, rising-edge detector, and 16-bit SIPO shift register into a hold register that performs even-parity verification and slices the command word:

* `bit [15]`: Even parity bit
* `bits [14:13]`: Operation mode (`00`–`11`)
* `bits [12:9]`: 4-bit memory cell address (`address_out[3:0]`)
* `bits [8:0]`: Multiplexed payload (DAC pulse width, batch size, or DSM target voltage)

### Operation Modes
1. **Mode 0 (`00`) — I/V Sweep:** Triggers external DAC pulse generation (`dac_trig_out`) for a programmable fast-timer duration, then triggers ADC sampling (`adc_trig_out`) and waits for `async_adc_done`.
2. **Mode 1 (`01`) — Long-Term Retention:** Applies a write/charge pulse via the DAC, arms an external long-term wait timer (`enable_slow_out`), wakes on `async_slow_trig`, then executes a timed read pulse and ADC handshake.
3. **Mode 2 (`10`) — Batch Retention + 16-bit DSP & UART:** Loops measurement cycles up to the programmed batch size while a 16-bit DSP coprocessor tracks `total`, `max`, `min`, and `avg` cycle counts, then serializes the 64-bit result over `uart_pin_out` (115,200 baud @ 50 MHz) via an 8-to-1 byte multiplexer.
4. **Mode 3 (`11`) — DSM Bias Setup:** Configures an 8-bit Delta-Sigma Modulator (`target_voltage[7:0]`) that outputs a Pulse Density Modulated bitstream on `pdm_pin_out` for external RC low-pass filtering.

## How to test

1. Drive `clk` at **50 MHz** (`20 ns` period), assert active-low `rst_n`, then release `rst_n` high.
2. Shift in a 16-bit SPI command word (MSB first) while holding `CS` (`ui_in[0]`) low, then deassert `CS` high:
   * **I/V Sweep (`0x140A`):** `0_00_1010_000001010` — Addr `10`, pulse width `10`. Observe `dac_trig_out` followed by `adc_trig_out`; pulse `async_adc_done` (`ui_in[3]`) to return to `IDLE`.
   * **Long Retention (`0x2A08`):** `0_01_0101_000001000` — Addr `5`, pulse width `8`. Observe `enable_slow_out` (`uio_out[4]`) assert; pulse `async_slow_trig` (`ui_in[4]`) then `async_adc_done`.
   * **Batch Retention (`0xC404`):** `1_10_0010_000000100` — Addr `2`, batch size `4`. Pulse `async_adc_done` four times and monitor the 8-byte UART frame on `uart_pin_out` (`uio_out[5]`).
   * **DSM Setup (`0x6280`):** `0_11_0001_0_10000000` — Addr `1`, target voltage `128` (50% duty PDM stream on `pdm_pin_out`).
3. Standalone RTL testbenches for all modes are stored in `tb/`.

## External hardware

* **External DAC & ADC:** Driven by `dac_trig_out` (`uo_out[6]`) and `adc_trig_out` (`uo_out[7]`), returning `async_adc_done` (`ui_in[3]`).
* **External Long-Term Retention Timer:** Triggered by `enable_slow_out` (`uio_out[4]`), returning `async_slow_trig` (`ui_in[4]`).
* **Analog RC Low-Pass Filter:** Connected to `pdm_pin_out` (`uio_out[7]`) to convert the DSM bitstream into a DC bias voltage for the NEOS memory array.
* **Host Laptop / Microcontroller:** Provides SPI commands (`ui_in[2:0]`) and receives FSM status (`uo_out[5:0]`) and UART batch statistics (`uio_out[5]`).

## Implementation Summary (Sky130, `nom_tt_025C_1v80`)

* **Core Area / Utilization:** `16,493.30 µm²` (`82.55%` core utilization, `1,022` active standard cells)
* **Timing & CTS:** `0` setup/hold/cap/slew violations; `f_max = 226.64 MHz` (`4.41 ns` min period); `84.52 ps` physical rise clock skew
* **Power & IR Drop:** `858.20 µW` total (`56.9%` sequential, `39.8%` clock, `3.3%` combinational); `88.1 µV` worst-case `VPWR` IR drop (`0.00%`)
* **Physical Signoff:** `0` DRC, `0` LVS, `0` Antenna violations