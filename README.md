# UMTV ASIC (`tt_um_tommasomarchetti99_umtv_asic`)

Digital ASIC on Sky130 (Tiny Tapeout 1×1 tile) for automated electrical testing of oxide semiconductor memories.

> [!IMPORTANT]
> **Start here:** For practical and essential information regarding how the ASIC operates, how to configure each mode, and how to test it, refer to **[`docs/info.md`](docs/info.md)**.

## Repository Overview

| File / Folder | Description |
| :--- | :--- |
| **[`docs/info.md`](docs/info.md)** | **Primary guide:** Practical documentation covering ASIC operation, SPI configuration, external hardware setup, and test procedures. |
| **[`info.yaml`](info.yaml)** | Tiny Tapeout project configuration, RTL source file list, pinout. |
| **[`5B2_logbook.pdf`](5B2_logbook.pdf)** | design logbook with architecture figures, diagrams, and data tables. Updated to include both ASIC versions (core 37.56% vs. upgraded 82.55% utilization). |
| **[`docs/UMTV_ASIC_synthesis_output_v1.xlsx`](UMTV_ASIC_synthesis_output_v1.xlsx)** | contains more data on the core version at different processing corner (especially for `ss` and `ff`). |
| **[`src/`](src/)** | Verilog RTL modules and Tiny Tapeout top-level wrapper. |
| **[`tb/`](tb/)** | Every verilog module has a dedicated testbench to evaluate every function |

## Branches

* **`main`**: Final upgraded ASIC implementation (`82.55%` core utilization, with DSP coprocessor, UART TX, and DSM).
* **`v1-core-35pct`**: Archived baseline implementation (`37.56%` core utilization, core IV sweep and retention functionalities only).