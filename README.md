# RISC-V SoC with 8 SRAM Macros: RTL to GDSII on FreePDK45

Physical implementation of `lp_riscv_top`, a low-power RISC-V SoC (RTL derived from the open PULP project), from synthesis to a routed and exported GDSII layout. The design uses eight OpenRAM `sram_32x4096_1rw_wm8` macros and a generated fake pad ring, and was implemented with Cadence Genus and Innovus in the open FreePDK45 / NanGate45 process.

> Author: **Zhungg**

---

## Highlights

Physical numbers come from the Innovus reports in `flow/04_signoff/outputs/reports/`.

| Metric | Result | Evidence |
| --- | --- | --- |
| RTL simulation | Xcelium 23.09: bubble-sort program runs on the RISC-V core, prints "The numbers are sorted!", `$finish` at 22,150 ns | `flow/01_simulation/outputs/logs/xrun_rtl_bubblesort.log` |
| Technology | FreePDK45, NanGate45 standard cells, 10 metal layers | `flow/03_pnr/inputs/libraries/` |
| Macros | 8 x OpenRAM `sram_32x4096_1rw_wm8` | `flow/03_pnr/inputs/innovus.tcl` |
| Instances | 25,230 after routing (109,725 with fillers) | `flow/03_pnr/outputs/reports/post_route_opt/qor_summary.txt`, `qor_summary.txt` |
| Instance area | 2.178 mm² after routing: 1.444 mm² macros, 0.734 mm² standard cells (2.585 mm² with fillers) | same |
| Core utilization | 80.9% at floorplan | `flow/03_pnr/outputs/reports/floorplan/check_floorplan.rpt` |
| Synthesis | 18,281 leaf instances: 2,264 sequential, 16,017 combinational, 65 clock-gating cells; worst reg2reg slack +20 ps at the synthesis stage | `flow/02_synthesis/outputs/reports/post_syn_opt/report_qor.rpt` |
| Clock tree | 2,198 sinks, setup skew 0.08 ns, hold skew 0.03 ns, insertion delay 1.22 to 1.31 ns | `flow/03_pnr/outputs/reports/cts/skew_groups.rpt` |
| Clock | 20 ns period (50 MHz) | `constraints/lp_riscv_top.sdc` |
| Setup timing | WNS +0.311 ns, TNS 0, 0 violating paths of 7,144 | `signoff_setup_timing/lp_riscv_top_postRoute.summary` |
| Hold timing | WNS 0.000 ns, TNS 0 | `signoff_hold_timing/lp_riscv_top_postRoute_hold.summary` |
| Power | 2.907 mW at default activity 0.2 (0.723 internal, 0.916 switching, 1.267 leakage) | `power.rpt` |
| DRC (`check_drc`) | 0 violations | `drc.rpt` |
| Connectivity (`check_connectivity`) | 0 problems or warnings | `connectivity.rpt` |
| Antenna (`check_antenna`) | 0 violations | `antenna.rpt` |

DRC and connectivity are also at zero after routing and after post-route optimisation (`flow/03_pnr/outputs/reports/route/`, `.../post_route_opt/`).

---

## Results by step

Setup is the worst-case corner and hold the best-case corner, as reported by Innovus at each step. Instance area includes the eight macros (1.444 mm²). The last row adds fillers.

| Step | Instances | Area (mm²) | Setup WNS (ns) | Hold WNS (ns) | Power (mW) |
| --- | --- | --- | --- | --- | --- |
| Synthesis (Genus) | 18,281 | 1.833 | +0.020 | n/a | 3.414 |
| Floorplan | 23,131 | 2.176 | n/a | n/a | n/a |
| Placement | 22,590 | 2.176 | +0.328 | n/a | 2.797 |
| Clock tree synthesis | 22,840 | 2.176 | +0.415 | -0.081 (TNS -49.6) | 2.849 |
| Post-CTS optimisation | 25,093 | 2.178 | +0.415 | 0.000 | 2.937 |
| Routing | 25,219 | 2.178 | +0.302 | -0.002 | 2.907 |
| Post-route optimisation | 25,230 | 2.178 | +0.301 | 0.000 | 2.907 |
| Sign-off (with fillers) | 109,725 | 2.585 | +0.311 | 0.000 | 2.907 |

Hold violations appear after clock tree synthesis and are repaired by the optimisation steps. DRC and connectivity are at zero from routing onward (`flow/03_pnr/outputs/reports/route/`, `post_route_opt/`) and the floorplan special-route check is clean. Power values are the report from each step with the default switching activity of 0.2.

---

## Repository structure

```
rtl/            RISC-V core, SoC sources, pad ring wrapper and fake pad models
tb/             testbench, memory package and program images (.slm)
constraints/    SDC timing constraints
flow/
  01_simulation/   Xcelium: RTL simulation options, waveform script, log
  02_synthesis/    Genus: synthesis script and reports
  03_pnr/          Innovus: command sequence, settings, design inputs, library definitions,
                   and the reports of every step (init, floorplan, placement, CTS, routing)
  04_signoff/      Innovus sign-off checks: DRC, connectivity, antenna, timing, power
results/        final layout images (to be added)
```

Each `flow/NN_*/` folder holds `inputs/` and `outputs/{logs,reports,screenshots}`.

---

## Flow

1. **Xcelium**: RTL simulation of a bubble-sort program loaded from the `.slm` images (`flow/01_simulation/`).
2. **Genus**: synthesis of the RTL to a gate-level netlist (`flow/02_synthesis/`).
3. **Innovus**: initialisation, floorplan with eight macros and the pad ring, power grid, placement, clock-tree synthesis, routing, post-route optimisation, filler insertion and export of the GDSII, netlists, DEF, SPEF and SDF (`flow/03_pnr/`).
4. **Innovus checks**: DRC, connectivity and antenna verification, plus post-route setup and hold timing and power reporting (`flow/04_signoff/`).

The files under `flow/*/inputs/` are the main tool commands and settings. Flow-control wrappers were removed, so they document the command sequence and are not runnable on their own.

---

## Known limits

- The sign-off checks in this repository are the Innovus built-in checks. No independent layout-versus-schematic comparison is included.
- The antenna result is limited by the library data: the technology LEF carries no antenna rules and the macro LEF carries no antenna areas, so a zero count says that no violation was found with the data available.
- Only RTL simulation is included. No gate-level simulation and no coverage report are part of this repository.
- `rtl/soc/ioring.v` is a rewritten pad ring wrapper. It keeps the port list and the pad instance names of the original, which are fixed by the SoC top level and the placement files, and its cell connections were checked to be identical. The original wrapper is not included because its source carries a confidentiality notice.
- The pad ring is a generated placeholder with no real I/O cells.
- Power is estimated with default activity, not from simulation vectors.

---

## Large files

The GDSII and parasitic files are not included in this version. Layout images will be added under `results/`.

---

## License

No license file is included yet, because parts of the flow are derived from code that carries no explicit license. Choose a license once the origin of each file is confirmed.
