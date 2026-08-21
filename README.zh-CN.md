# SHA-256 加速器 · Caravel SoC 集成（中文）

> 一个 SHA-256 加密加速器核心，集成进 Efabless Caravel SoC 平台，完成 **RTL → GDSII 全流程 signoff 级验证**。

<p align="center">
  <img src="images/01_芯片全貌.png" alt="Caravel SoC 整芯片版图" width="80%">
</p>

---

## 📌 项目定位

本项目是 [SHA-256 核心 IP 仓库](https://github.com/CDragon123-code/SHA-256) 的 **Caravel 平台集成版本**：

- **核心 IP**：同一个 SHA-256 密码核心（RTL 源自 LDFranck/SHA-256，Apache-2.0）
- **本次设计**：把 SHA-256 作为 `user_proj_example` 集成进 Caravel SoC，做芯片级 hardening
- **完成标准**：达到 **signoff 级**（LVS/DRC/STA/天线 全通过），而非实际 tape-out

**同一颗核心，两次不同的芯片设计**：SHA-256 原仓库 = 核心 IP 独立流片；本仓库 = 核心 IP 集成进 Caravel 平台。

---

## ✅ 签核状态

| 签核项 | 状态 |
|---|---|
| DRT | ✅ 0 |
| LVS | ✅ 0（Total errors = 0）|
| DRC（m1 width/macro）| ✅ 0 |
| Magic DRC | ✅ 15 条已定性 |
| Antenna | ✅ 12 条 waiver |
| STA | ✅ 全 corner（25ns / 40MHz）|

---

## 🔧 技术栈

- **工艺**：SkyWater 130 nm（sky130A，OpenLane `m4_a2exp`）
- **EDA**：OpenLane + Magic + Netgen + KLayout（全开源）
- **平台**：Efabless Caravel SoC
- **核心**：SHA-256 加密加速器

---

## 🗂 目录结构

```
├── design/rtl/            # SHA-256 RTL（Verilog，Apache-2.0）
├── gds/                   # 冻结 GDS（.gz）
├── gl/                    # powered GL 网表（.gz）
├── reports/               # 签核报告 + precheck 证据
├── docs/                  # 项目文档
├── images/                # 版图渲染图
├── LICENSE                # Apache-2.0（RTL）
├── LICENSE-CDragon        # MIT（文档/脚本）
└── MANIFEST.md            # 交付清单
```

---

## 📖 文档

1. [项目概述](docs/01-项目概述.md)
2. [设计架构](docs/02-设计架构.md)
3. [流片流程](docs/03-流片流程.md)
4. [签核报告](docs/04-签核报告.md)
5. [版图渲染图集](docs/05-版图渲染图集.md)

---

## ⚖️ 许可

- **RTL 源码**：Apache-2.0（派生自 [LDFranck/SHA-256](https://github.com/LDFranck/SHA-256)）
- **新贡献**（文档/脚本/图）：MIT（`LICENSE-CDragon`）
- 派生关系见 `NOTICE`

---

## 🙏 致谢

Efabless Caravel、SkyWater 130nm PDK、OpenLane/Magic/Netgen/KLayout 开源工具链、[LDFranck/SHA-256](https://github.com/LDFranck/SHA-256) RTL 上游。
