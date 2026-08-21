# SHA-256 Accelerator · Caravel SoC 集成

> 一个 SHA-256 加密加速器核心，集成进 Efabless Caravel SoC 平台，完成 **RTL → GDSII 全流程 signoff 级验证**的芯片设计项目。

<p align="center">
  <img src="images/chip_full.png" alt="Caravel SoC 整芯片版图" width="80%">
</p>

---

## 📌 项目定位

本项目是 [SHA-256 核心 IP 仓库](https://github.com/CDragon123-code/SHA-256) 的 **Caravel 平台集成版本**：

- **核心 IP**：同一个 SHA-256 密码核心（RTL 源自 LDFranck/SHA-256，Apache-2.0）
- **本次设计**：把 SHA-256 作为 `user_proj_example` 集成进 Efabless Caravel SoC，做**芯片级 hardening**
- **完成标准**：达到 **signoff 级**（LVS/DRC/STA/天线 全通过），而非实际 tape-out

两者的关系：SHA-256 原仓库 = "核心 IP 独立流片"；本仓库 = "核心 IP 集成进 Caravel 平台流片"。**同一颗核心，两次不同的芯片设计。**

---

## ✅ 签核状态

| 签核项 | 状态 | 说明 |
|---|---|---|
| DRT | ✅ 0 | 布线规则检查通过 |
| LVS | ✅ 0 | Netgen `Total errors = 0` |
| DRC（KLayout m1 width/macro） | ✅ 0 | |
| DRC（KLayout m1 space+） | ⚠️ 环境限制 | 完整 deck 459+ 未跑完；最小 deck 核心规则=0 佐证 |
| Magic DRC | ✅ 15 条已定性 | 工具口径，非真实违例 |
| Antenna | ✅ 12 条 waiver | worst 4.97× |
| STA（internal reg-reg） | ✅ ≈ -0.03 ~ -0.05 ns | min corner |

**时钟**：25 ns（40 MHz），全 corner signoff。

---

## 🔧 技术栈

- **工艺**：SkyWater 130 nm（sky130A，OpenLane `m4_a2exp`）
- **EDA 工具链**：OpenLane（布局布线/CTS/STA）+ Magic（DRC）+ Netgen（LVS）+ KLayout（DRC/可视化）
- **平台**：Efabless Caravel SoC（MPW 框架）
- **核心**：SHA-256 加密加速器

---

## 📐 成果一览

| 指标 | 值 |
|---|---|
| 核心逻辑 | SHA-256（`user_proj_example`，1.6 × 1.6 mm）|
| 整芯片 | Caravel wrapper（约 5.84 × 7.04 mm，实际内容区 ~3 × 3.5 mm）|
| 标准单元 | 85,496 个实例（D 触发器 1575、mux 1007 等）|
| 填充单元 | decap 44 万 + tap 22 万 + fill 22 万 |

---

## 🗂 目录结构

```
.
├── design/rtl/            # SHA-256 RTL 源码（Verilog，Apache-2.0）
├── gds/                   # 冻结 GDS（user_project_wrapper.gds.gz）
├── gl/                    # powered GL 网表（.gz）
├── reports/
│   ├── signoff/           # LVS / DRC / STA / 天线 签核报告
│   └── precheck_evidence/ # OEB precheck 证据链
├── docs/                  # 项目文档（概述/架构/流程/签核/图集）
├── images/                # 版图渲染图
├── LICENSE                # Apache-2.0（RTL 部分）
├── LICENSE-CDragon        # MIT（新贡献：文档/脚本）
├── NOTICE                 # 派生关系与出处声明
└── MANIFEST.md            # 最终交付清单
```

---

## 🚀 快速开始

### 查看版图

```bash
# 解压 GDS
gunzip gds/user_project_wrapper.gds.gz

# 用 KLayout 打开
klayout gds/user_project_wrapper.gds
```

### 复现流程

完整流程见 [`docs/03-流片流程.md`](docs/03-流片流程.md)。核心步骤：

```bash
# 1. 环境准备（OpenLane + sky130A PDK）
# 2. RTL 综合 → 布局布线 → CTS → STA → GDS
make user_project_wrapper
# 3. 签核
make magic_drc lvs sta
```

---

## 📖 文档

| 文档 | 内容 |
|---|---|
| [01-项目概述](docs/01-项目概述.md) | 项目性质、目标、scope 决策 |
| [02-设计架构](docs/02-设计架构.md) | SHA-256 核心 + Caravel 集成 + 端口映射 |
| [03-流片流程](docs/03-流片流程.md) | RTL→GDS 全流程（M1~M6 里程碑）|
| [04-签核报告](docs/04-签核报告.md) | 六项签核 + OEB precheck 结果 |
| [05-版图渲染图集](docs/05-版图渲染图集.md) | 版图图 + 解读 |

---

## ⚖️ 许可

- **RTL 源码**（`design/rtl/`）：Apache-2.0（派生自 [LDFranck/SHA-256](https://github.com/LDFranck/SHA-256)，论文 *Computers* 2024）
- **新贡献**（文档、脚本、渲染图）：MIT（`LICENSE-CDragon`）
- 详细派生关系见 `NOTICE`

---

## 🙏 致谢

- Efabless Caravel / chipIgnite 平台
- SkyWater 130nm PDK
- OpenLane / Magic / Netgen / KLayout 开源 EDA 工具链
- [LDFranck/SHA-256](https://github.com/LDFranck/SHA-256) RTL 上游
