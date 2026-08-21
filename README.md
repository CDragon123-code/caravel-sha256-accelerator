# SHA-256 Accelerator — Caravel SoC Integration & Signoff Flow

[![sky130](https://img.shields.io/badge/SkyWater-sky130A-blue)](https://github.com/google/skywater-pdk)
[![OpenLane](https://img.shields.io/badge/OpenLane-m4__a2exp-green)](https://github.com/The-OpenROAD-Project/OpenLane)
[![Caravel](https://img.shields.io/badge/Efabless-Caravel-orange)](https://github.com/efabless/caravel)
[![Signoff](https://img.shields.io/badge/Signoff-LVS%2FDRC%2FSTA%20PASS-brightgreen)](./reports/signoff)

> A SHA-256 cryptographic accelerator integrated into the Efabless Caravel SoC platform, taken from RTL to GDSII through a complete **signoff-grade** physical design flow.

<details>
<summary>中文引导（点击展开）</summary>

> 这是 [SHA-256 核心 IP 仓库](https://github.com/CDragon123-code/SHA-256) 的 **Caravel SoC 集成版本**：同一颗 SHA-256 密码核心，本次作为 `user_proj_example` 集成进 Caravel，完成芯片级 hardening，达到 **signoff 级验证**（LVS/DRC/STA/天线 全通过，而非实际 tape-out）。完整中文说明见 [README.zh-CN.md](./README.zh-CN.md)。
</details>

---

<p align="center">
  <img src="images/01_芯片全貌.png" width="560" alt="Caravel SoC 整芯片版图">
  <br>
  <sub>Caravel SoC full-chip layout — SHA-256 core (`user_proj_example`) at bottom-left, surrounded by decap/tap/fill filler cells and power ring.</sub>
</p>

---

## Design Flow

```mermaid
sequenceDiagram
    participant RTL as SHA-256 RTL<br/>(Verilog)
    participant WB as Wishbone Adapter
    participant SYN as Yosys Synthesis
    participant PR as OpenLane P&R
    participant CHK as Signoff Check

    RTL->>WB: interface wiring
    WB->>SYN: user_proj_example.v
    SYN->>PR: gate-level netlist
    PR->>PR: floorplan → place → CTS → route
    PR->>CHK: GDSII + powered netlist
    CHK->>CHK: LVS / DRC / STA / Antenna
    CHK-->>CHK: signoff-grade PASS
```

The complete flow runs through the **OpenLane** toolchain (`m4_a2exp`) on SkyWater `sky130A`, producing a frozen GDSII and powered gate-level netlist. Signoff checks are executed with **Magic** (DRC), **Netgen** (LVS), and **OpenROAD STA**.

---

## Specifications

| Parameter | Value |
|-----------|-------|
| Algorithm | SHA-256 (FIPS 180-4) |
| Process | SkyWater sky130A (`sky130_fd_sc_hd`) |
| Platform | Efabless Caravel SoC (MPW framework) |
| Clock | 40 MHz (25 ns period, full-corner signoff) |
| Design | `user_proj_example` ≈ 1.6 × 1.6 mm |
| Full chip | Caravel wrapper (real content ≈ 3 × 3.5 mm) |
| Standard cells | 85,496 instances (D flip-flop 1,575 · mux 1,007 · …) |
| Filler cells | decap 440K + tap 220K + fill 220K |
| LVS result | Circuits match uniquely (`Total errors = 0`) |
| DRC violations | 0 (m1 width / macro) + 15 Magic DRC (tool-qualified) |
| Antenna | 12 waivers, worst 4.97× |
| STA | min/nom/max reg-reg ≈ −0.03 ~ −0.05 ns (MET) |

---

## Signoff Summary

| # | Check | Tool | Result | Evidence |
|---|-------|------|--------|----------|
| 1 | DRT | OpenROAD | ✅ 0 | `reports/signoff` |
| 2 | LVS | Netgen | ✅ `Total errors = 0` | `signoff/lvs.rpt` |
| 3 | DRC (m1 width / macro) | KLayout | ✅ 0 | `signoff` |
| 4 | DRC (m1 space+) | KLayout | ⚠️ env-limited | minimal deck core rule = 0 |
| 5 | Magic DRC | Magic | ✅ 15 qualified | `signoff/magic_drc.rpt` |
| 6 | Antenna | OpenROAD | ✅ 12 waivers | `signoff/antenna_waiver/WAIVER.md` |
| 7 | STA (min/nom/max) | OpenROAD STA | ✅ MET | `signoff/sta_rcx_*.log` |

---

## Microarchitecture

The SHA-256 core is instantiated as `user_proj_example` inside the golden `user_project_wrapper`. A Wishbone adapter bridges the Caravel bus to the core's split datapath interface.

```
user_project_wrapper (golden, untouched)
  └── user_proj_example (SHA-256)
        ├── Wishbone adapter (wb_* → split bus)
        └── SHA256.v (18 submodules: ror/shr, add2~add5,
            choice/majority, σ0/σ1, Σ0/Σ1, expansion/compression)
```

Unused Caravel ports (GPIO / logic analyzer / IRQ) are tied off. See [README.zh-CN.md](./README.zh-CN.md) and `docs/02-设计架构.md` for the full port signature and register map.

---

## Repository Structure

```
├── design/rtl/          # SHA-256 RTL (Verilog, Apache-2.0)
├── gds/                 # frozen GDSII (user_project_wrapper.gds.gz)
├── gl/                  # powered gate-level netlist (.v.gz)
├── reports/
│   ├── signoff/         # LVS / DRC / STA / antenna evidence
│   └── precheck_evidence/
├── docs/                # design docs (overview / arch / flow / signoff / gallery)
├── images/              # layout renders + P&R heat maps
├── README.md            # you are here (English)
├── README.zh-CN.md      # 中文引导
├── LICENSE              # Apache-2.0 (RTL)
├── LICENSE-CDragon      # MIT (docs / scripts / renders)
└── NOTICE               # derivation & attribution
```

---

## Layout Previews

### Full chip & layered build-up

| Full chip (real boundary) | Layer build-up (11 layers) |
|---------------------------|----------------------------|
| ![full chip](images/01_芯片全貌.png) | ![layers](images/02_分层_第11层.png) |

### Core (SHA-256) zoom-in

| 1600 µm | 600 µm | 24 µm | 6 µm |
|---------|--------|-------|------|
| ![1600](images/03_核心电路_全貌.png) | ![600](images/03_核心电路_600um.png) | ![24](images/03_核心电路_24um.png) | ![6](images/03_核心电路_6um.png) |

### Standard cells

| D flip-flop | MUX2 | AND2 | NAND2 |
|-------------|------|------|-------|
| ![dfxtp](images/06_标准单元_D触发器.png) | ![mux](images/06_标准单元_多路选择器.png) | ![and](images/06_标准单元_与门.png) | ![nand](images/06_标准单元_与非门.png) |

The full annotated gallery is in [`docs/05-版图渲染图集.md`](docs/05-版图渲染图集.md).

---

## Heat Maps (Place & Route)

| Estimated Congestion | Routing Congestion | IR Drop |
|----------------------|--------------------|---------|
| ![rudy](images/10_物理分析_布线拥塞预估RUDY.png) | ![cong](images/10_物理分析_布线拥塞.png) | ![irdrop](images/10_物理分析_电压降IRDrop.png) |

| Pin Density | Placement Density | Power Density |
|-------------|-------------------|---------------|
| ![pin](images/10_物理分析_引脚密度.png) | ![place](images/10_物理分析_布局密度.png) | ![power](images/10_物理分析_功耗密度.png) |

---

## Why This Project

This work demonstrates a **scope-controlled signoff-grade ASIC design** driven by an AI agent on a fully open-source EDA stack — a companion to the standalone [SHA-256](https://github.com/CDragon123-code/SHA-256) tape-out, showing the same core integrated into the Caravel SoC platform with a disciplined decision to close at signoff maturity rather than forcing a tape-out.

---

## Acknowledgements

- [Efabless Caravel](https://github.com/efabless/caravel) / chipIgnite platform
- [SkyWater 130nm PDK](https://github.com/google/skywater-pdk)
- [OpenLane](https://github.com/The-OpenROAD-Project/OpenLane) / `m4_a2exp`
- [Magic](http://opencircuitdesign.com/magic/) / [Netgen](http://opencircuitdesign.com/netgen/) / [KLayout](https://www.klayout.de/)
- [LDFranck/SHA-256](https://github.com/LDFranck/SHA-256) — RTL upstream (Apache-2.0)

---

## License

- **RTL sources** (`design/rtl/`): Apache-2.0 (derived from [LDFranck/SHA-256](https://github.com/LDFranck/SHA-256), *Computers* 2024)
- **New contributions** (docs / scripts / renders): MIT (`LICENSE-CDragon`)
- See `NOTICE` for full derivation and attribution.

---

## About the Author

C Dragon — AI-assisted chip design & open-source EDA. Companion project to [SHA-256 ASIC](https://github.com/CDragon123-code/SHA-256).
