# UMTV ASIC (`tt_um_tommasomarchetti99_umtv_asic`)

Digital ASIC on Sky130 (Tiny Tapeout 1×1 tile) for automated electrical testing of oxide semiconductor memories.

> [!IMPORTANT]
> **Start here:** For practical and essential information regarding how the ASIC operates, how to configure each mode, and how to test it, refer to **[`docs/info.md`](docs/info.md)**.

## Repository overview

| File / Folder | Description |
| :--- | :--- |
| **[`docs/info.md`](docs/info.md)** | **User guide:** practical documentation for ASIC operation, configuration, external hardware setup, and testing procedure. |
| **[`info.yaml`](info.yaml)** | Tiny Tapeout project configuration, RTL source file list, pinout. |
| **[`5B2_logbook.pdf`](5B2_logbook.pdf)** | design logbook with architecture figures, diagrams, and data tables; updated to include both ASIC versions (core 37.56% vs. upgraded 82.55% utilization). |
| **[`docs/UMTV_ASIC_synthesis_output_v1.xlsx`](UMTV_ASIC_synthesis_output_v1.xlsx)** | contains more data on the core version at different processing corner (especially for `ss` and `ff`). |
| **[`src/`](src/)** | verilog RTL modules and Tiny Tapeout top-level wrapper. |
| **[`tb/`](tb/)** | every verilog module has a dedicated testbench to evaluate every function |
| **[`5B2_final.zip`](5B2_final.zip)** | Final submission archive with the design to be evaluated; contains all GDS-relevant files for tapeout of the improved 82.55% (~85%) utilization version. |

## Branches

* **`main`**: Final upgraded ASIC implementation (`82.55%` core utilization, with DSP coprocessor, UART TX, and DSM).
* **`v1-core-35pct`**: Archived baseline implementation (`37.56%` core utilization, core IV sweep and retention functionalities only).