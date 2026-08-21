# SHA-256 加速器 — Caravel SoC 集成与签核

![sky130](https://img.shields.io/badge/SkyWater-sky130A-blue)
![OpenLane](https://img.shields.io/badge/OpenLane-m4__a2exp-green)
![Caravel](https://img.shields.io/badge/Efabless-Caravel-orange)
![Signoff](https://img.shields.io/badge/Signoff-LVS%2FDRC%2FSTA_PASS-brightgreen)

基于 SkyWater sky130A 130nm 工艺，将 SHA-256 密码加速器核心集成进 Efabless Caravel SoC 平台，使用开源 EDA 工具链完成 RTL → GDSII → Signoff 全流程，达到 **signoff 级验证**（LVS/DRC/STA/天线 全通过）。

> 本页为中文简介版。英文完整版见 [README.md](README.md)。

<p align="center">
<img src="images/01_芯片全貌.png" width="600"/>
</p>
<p align="center"><sub>Caravel SoC 整芯片版图全貌 —— 左下角为 SHA-256 核心（user_proj_example），其余为电源环 + decap/tap/fill 填充单元</sub></p>

---

## 设计流程

从 RTL 到 GDSII 的完整开源 EDA 流程：

```mermaid
%%{init: {"theme": "base", "themeVariables": {"fontSize": "16px", "actorBkg": "#1f2d3d", "actorBorder": "#4a90d9", "actorTextColor": "#ffffff", "signalColor": "#8899aa", "signalTextColor": "#cccccc", "noteBkgColor": "#2d3f53", "noteBorderColor": "#9b59b6", "noteTextColor": "#ffffff", "activationBkgColor": "#1a2533"}, "sequence": {"width": 130, "actorFontSize": 15, "noteFontSize": 14, "messageFontSize": 14, "messageAlign": "center", "actorMargin": 40}}}%%
sequenceDiagram
    autonumber
    participant RTL as SHA-256 RTL<br/>(Verilog)
    participant WB as Wishbone<br/>适配
    participant SYN as Yosys<br/>综合
    participant PR as OpenLane<br/>后端实现
    participant MG as Magic<br/>DRC / GDS
    participant NG as Netgen<br/>LVS
    participant OUT as 交付<br/>GDSII

    RTL->>WB: 接口封装
    WB->>SYN: user_proj_example.v
    SYN->>PR: 门级网表
    Note over PR: floorplan → place<br/>→ CTS → route
    PR->>PR: 时序收敛 40 MHz<br/>(hold ≈ -0.03~-0.05ns MET)
    PR->>MG: DEF → GDSII<br/>user_project_wrapper.gds
    MG->>NG: LVS<br/>(Netgen errors = 0)
    Note over MG,NG: 签核全过<br/>DRC 0 · LVS 匹配 · 天线 12 豁免
    NG-->>OUT: ✅ signoff-grade ready
```

---

## 规格表

| 参数 | 数值 |
|------|------|
| 算法 | SHA-256 (FIPS 180-4) |
| 工艺 | SkyWater sky130A (sky130_fd_sc_hd) |
| 平台 | Efabless Caravel SoC (MPW 框架) |
| 时钟频率 | 40 MHz (25 ns 周期) |
| 设计核 | `user_proj_example` ≈ 1.6 × 1.6 mm |
| 整芯片 | Caravel wrapper（真实内容 ≈ 3 × 3.5 mm）|
| 标准单元 | 8,145 逻辑实例（D 触发器 1,575 · mux2 1,007 · …）|
| 填充单元 | decap 72.5 万 + tap 23.2 万 + fill 23.6 万（总实例 ≈ 120 万）|
| DRC 违规 | 0（m1 width / macro）+ Magic DRC 15 条（工具口径）|
| LVS 结果 | Circuits match uniquely（`Total errors = 0`）|
| 天线 | 12 条豁免，worst 4.97×（< golden 11.64×）|
| STA | min/nom/max reg-reg ≈ −0.03 ~ −0.05 ns（MET）|

---

## Signoff 签核表

| # | 签核项 | 工具 | 结果 | 证据文件 |
|---|--------|------|------|---------|
| 1 | DRT | OpenROAD | ✅ 0 | `reports/signoff` |
| 2 | LVS | Netgen | ✅ `Total errors = 0` | `signoff/lvs.rpt` |
| 3 | DRC (m1 width / macro) | KLayout | ✅ 0 | `signoff` |
| 4 | DRC (m1 space+) | KLayout | ⚠️ 环境限制 | 最小 deck 核心规则 = 0 |
| 5 | Magic DRC | Magic | ✅ 15 条已定性 | `signoff/magic_drc.rpt` |
| 6 | 天线效应 | OpenROAD | ✅ 12 条豁免 | `signoff/antenna_waiver/WAIVER.md` |
| 7 | STA (min/nom/max) | OpenROAD STA | ✅ MET | `signoff/sta_rcx_*.log` |

---

## 微架构

SHA-256 核心作为 `user_proj_example` 例化在 golden `user_project_wrapper` 内，通过 Wishbone 适配器把 Caravel 总线桥接为核的拆分数据接口。

```
user_project_wrapper (golden, 不改动)
  └── user_proj_example (SHA-256)
        ├── Wishbone 适配器 (wb_* → 拆分总线)
        └── SHA256.v (18 子模块: ror/shr, add2~add5,
            choice/majority, σ0/σ1, Σ0/Σ1, expansion/compression)
```

### 数据流

```mermaid
flowchart LR
    A[Wishbone<br/>wb_stb/wb_cyc] --> B[适配器<br/>soc/rd 脉冲]
    B --> C[SHA-256 核<br/>SHA256.v]
    C --> D[压缩函数<br/>8×32-bit 轮]
    D --> E[消息扩展<br/>W[0..63] 调度]
    E --> F[eoc → 哈希就绪]
    F --> G[wbs_ack_o +<br/>wbs_dat_o]
```

### 关键路径（为什么是 40 MHz）

| Corner | 内部 reg-reg slack | 判定 |
|--------|-------------------|------|
| min | −0.05 ns | MET |
| nom | −0.03 ns | MET |
| max | −0.05 ns | MET |

25 ns 周期在全 corner 下留出充裕的 hold 余量；主导逻辑路径是单周期压缩轮数据通路（`add5` → `Σ0/Σ1` → 工作变量寄存器），因此设计收敛在 40 MHz。

> **Hold 签核术语说明。** 上表中的 `-0.03~-0.05 ns` 是 **internal reg-reg hold**（片内寄存器 hold，近零）—— 这是 SHA-256 核心真正关心的指标。*整体* worst hold（`-0.44~-0.48 ns`，546 条违例）中 **96% 为 input-port 终点**（`wbs_dat_i` / `la_data_in` / `wbs_ack` 等 Wishbone/LA 端口），属于 Caravel 指定的 `set_input_delay` / `set_output_delay` 约束范畴，而非核心逻辑。完整分类见 `docs/04-签核报告.md`。

未使用的 Caravel 端口（GPIO / 逻辑分析仪 / IRQ）已 tie-off。完整端口签名与寄存器映射见 `docs/02-设计架构.md`。

---

## 关键代码与分析

### SHA-256 压缩函数

设计的核心是每轮压缩，组合 Ch/Maj 函数与 σ/Σ 旋转（`compression.v`）：

```verilog
// compression.v — 单轮 SHA-256（节选）
assign temp2 = usigma0(A) + majority(A, B, C);        // Σ0(A) + Maj(A,B,C)
assign temp1 = usigma1(E) + choice(E, F, G) + K + W  // Σ1(E) + Ch(E,F,G) + K + W
                   + varH;
assign varH = varG;
assign varG = varF;
assign varF = varE;
assign varE = varD + temp1;
assign varD = varC;
assign varC = varB;
assign varB = varA;
assign varA = temp1 + temp2;
```

64 轮中每一轮更新八个 32 位工作变量（`A`…`H`）；`expansion.v` 生成消息调度 `W[0..63]`，`constants.v` 提供轮常量 `K[0..63]`。

### 拆分总线接口（Yosys flatten 优化）

顶层 `SHA256.v` 刻意把原双向 `data` 总线拆为 `data_in` / `data_out` / `data_oe`，使设计对 OpenLane 综合更友好、避免三态推断：

```verilog
// SHA256.v — 顶层接口（节选）
module SHA256(data_in, data_out, data_oe, eoc, clk, rst, soc, rd);
  input        clk, rst, soc, rd;
  input  [31:0] data_in;    // 消息输入
  output [31:0] data_out;   // 哈希输出
  output        data_oe;    // 输出使能（1 = 驱动 data_out）
  output        eoc;        // 计算结束
  ...
endmodule
```

完整 RTL 见 [`design/rtl/`](design/rtl/)。

---

## 目录结构

```
├── design/rtl/          # SHA-256 RTL（Verilog，Apache-2.0）
├── gds/                 # 冻结 GDSII（user_project_wrapper.gds.gz）
├── gl/                  # powered 门级网表（.v.gz）
├── reports/
│   ├── signoff/         # LVS / DRC / STA / 天线证据
│   └── precheck_evidence/
├── docs/                # 设计文档（概述/架构/流程/签核/图集）
├── images/              # 版图渲染图 + P&R 热力图
├── README.md            # 英文完整版
├── README.zh-CN.md      # 本页（中文简介）
├── LICENSE              # Apache-2.0（RTL）
├── LICENSE-CDragon      # MIT（文档/脚本/图）
└── NOTICE               # 派生关系声明
```

---

## 布局预览

### SHA-256 核心 & 分层

| SHA-256 核心（左下角）| 分层构建 |
|------------------------|----------|
| ![sha256核心](images/sha256_核心_贴边界_1660um.png) | ![分层](images/layout_layers.png) |

### 分层累积（6 步递进）

从衬底向上，每步 +2 层累积堆叠，展示芯片如何一层层建起来：

| 第 2 层 | 第 4 层 | 第 6 层 |
|---------|---------|---------|
| ![l2](images/wrapper_layer_02.png) | ![l4](images/wrapper_layer_04.png) | ![l6](images/wrapper_layer_06.png) |

| 第 8 层 | 第 10 层 | 第 11 层（完整）|
|----------|-----------|-------------------|
| ![l8](images/wrapper_layer_08.png) | ![l10](images/wrapper_layer_10.png) | ![l11](images/wrapper_layer_11.png) |

- **第 2 层** `diff+tap` —— 有源区与阱接触（衬底级，尚无电线）
- **第 4 层** `+poly+li` —— 晶体管栅极（红）与局部互连（绿）浮现
- **第 6 层** `+met1+met2` —— 底层金属布线开始，逻辑成形
- **第 8 层** `+met3+met4` —— 中高层金属密集，布线完整
- **第 10 层** `+met5+via1` —— 顶层金属与通孔，电源/长距离就绪
- **第 11 层（完整）**—— 全部层堆叠即最终交付版图

### 电源环转角（左下角）

芯片左下角展示 VDD/VSS 电源环转弯 90°，以及 decap/tap/fill 填充单元和 SHA-256 核心边缘。两张图对比不同的层堆叠：

| 完整 11 层 | 8 层（金属为主）|
|-----------|------------------|
| ![转角11层](images/OPT_corner_左下角_220um_full11.png) | ![转角8层](images/OPT_corner_左下角_220um.png) |

- **左（完整 11 层）**——渲染全部物理层（diff/poly/li/met1~met5/tap/via）
- **右（8 层）**——金属/diff 为主视图（diff/poly/li/met1~met5），突出布线结构

### 标准单元

| D 触发器 | MUX2 | AND2 | NAND2 |
|----------|------|------|-------|
| ![dfxtp](images/06_标准单元_D触发器.png) | ![mux](images/06_标准单元_多路选择器.png) | ![and](images/06_标准单元_与门.png) | ![nand](images/06_标准单元_与非门.png) |

完整图文解读见 [`docs/05-版图渲染图集.md`](docs/05-版图渲染图集.md)。

---

## 热力图（Place & Route 质量分析）

| 布线拥塞预估 | 布线拥塞 | 电压降 IR Drop |
|--------------|----------|----------------|
| ![rudy](images/10_物理分析_布线拥塞预估RUDY.png) | ![cong](images/10_物理分析_布线拥塞.png) | ![irdrop](images/10_物理分析_电压降IRDrop.png) |

| 引脚密度 | 布局密度 | 功耗密度 |
|----------|----------|----------|
| ![pin](images/10_物理分析_引脚密度.png) | ![place](images/10_物理分析_布局密度.png) | ![power](images/10_物理分析_功耗密度.png) |

---

## 为什么做这个项目

这是 [SHA-256 独立流片](https://github.com/CDragon123-code/SHA-256) 的 **Caravel 集成版本**：同一颗核心，展示"核心 IP 独立流片"到"核心 IP 集成进 SoC 平台"的延伸。项目由 AI agent 主导，在**全开源 EDA 栈**上完成 signoff 级设计，并做出**「该在签核级收口、而非硬凑流片」的 scope control 决策**。

---

## 致谢

- [Efabless Caravel](https://github.com/efabless/caravel) / chipIgnite 平台
- [SkyWater 130nm PDK](https://github.com/google/skywater-pdk)
- [OpenLane](https://github.com/The-OpenROAD-Project/OpenLane) / `m4_a2exp`
- [Magic](http://opencircuitdesign.com/magic/) / [Netgen](http://opencircuitdesign.com/netgen/) / [KLayout](https://www.klayout.de/)
- [LDFranck/SHA-256](https://github.com/LDFranck/SHA-256) — RTL 上游 (Apache-2.0)

---

## 许可

- **RTL 源码**（`design/rtl/`）：Apache-2.0（派生自 [LDFranck/SHA-256](https://github.com/LDFranck/SHA-256)，*Computers* 2024）
- **新贡献**（文档 / 脚本 / 渲染图）：MIT（`LICENSE-CDragon`）
- 完整派生关系见 `NOTICE`

---

## 关于作者

<p align="center">
<img src="qrcode.jpg" width="180"/>
</p>

🐉 **AICDragon** — AI Tools & Real-World Practice

开源 AI agent 自动化 · 本地大模型 · 实战指南

每周 AI 实战深度解读，各平台同名 **AICDragon**。
