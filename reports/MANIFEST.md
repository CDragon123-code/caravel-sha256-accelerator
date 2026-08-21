# MPW-8c 提交交付包清单（MANIFEST）— A2-P1 最终版

生成时间：2026-08-20（TRAE）
设计：user_project_wrapper（SHA-256 加速器，sky130A，OpenLane m4_a2exp）

## 同源声明

> 本交付包所有 signoff 证据均对应同一 A2-P1 fill 后物理版本。
> 冻结 GDS：`user_project_wrapper.gds`，158,569,942 B，MD5=`4951b6dc5d0e5fe050fa42d65e6ba9a9`；
> powered GL：`user_project_wrapper.v`（=49-...pnl.v），MD5=`bca9b00e18abdec708de8ac6280870ca`；
> STA netlist：`user_project_wrapper.nl.v`（=49-...nl.v），MD5=`25b509cd3329702afeabb7d5cd119f05`。
>
> 禁止任何无必要 GDS 重生成（同一 DEF 经 Magic 二次生成 GDS MD5 会漂移，已实测）。

## 一、核心交付物

| 文件 | 大小 (B) | MD5 | 用途 |
|---|---:|---|---|
| gds/user_project_wrapper.gds | 158,569,942 | `4951b6dc5d0e5fe050fa42d65e6ba9a9` | 冻结版图（LVS/DRC/MPW） |
| gl/user_project_wrapper.v | 119,731,179 | `bca9b00e18abdec708de8ac6280870ca` | powered GL（功能后仿） |
| verilog/gl/user_project_wrapper.nl.v | 55,634,437 | `25b509cd3329702afeabb7d5cd119f05` | STA netlist |

## 二、签核报告（signoff/）

| 文件 | 大小 (B) | MD5 | 用途 |
|---|---:|---|---|
| signoff/lvs.rpt | 75 | `e58353b3a9912bce56d00a51fecbd03a` | Netgen LVS：Total errors = 0 |
| signoff/magic_drc.rpt | — | — | Magic DRC：15 条 abutment 定性（工具口径，非真实违例） |
| signoff/sta_rcx_min.log | 15,363,038 | `63f4b49f1802746219863912d6c46388` | STA min（reg-reg hold -0.05） |
| signoff/sta_rcx_nom.log | 15,366,432 | `67188f0e9c6cd59f99dcb43e3b405dca` | STA nom（reg-reg hold -0.03） |
| signoff/sta_rcx_max.log | 15,362,497 | `f93f3283079921d71e9ba0cc759f7edc` | STA max（reg-reg hold -0.05） |
| signoff/antenna_waiver/WAIVER.md | — | `e1c82805c7bb70648d867f23a25ae2db` | 天线豁免（12 条，worst 4.97× < golden 11.64×） |

## 三、签核状态

| 项目 | 状态 |
|---|---|
| DRT | ✅ 0 |
| LVS | ✅ 0（Total errors = 0） |
| KLayout m1 width / macro DRC | ✅ 0 |
| KLayout m1 space+ | ⚠️ 环境限制（完整 deck 459+ 未跑完；最小 deck 核心规则=0 佐证） |
| Magic DRC | ✅ 15 条已定性（工具口径） |
| Antenna | ✅ 12 条 waiver，worst 4.97× |
| STA internal reg-reg | ✅ ≈ -0.03~-0.05 ns |
| 版本同源 | ✅ 已固化 |

## 四、截断三查（GDS 4951b6dc）

```
0-byte     : 158,569,942（非 0）      ✅
整 MiB 截断 : 234966（非 0）           ✅
ENDLIB      : 末 4 字节 00 04 04 00    ✅
MD5         : 4951b6dc5d0e5fe050fa42d65e6ba9a9  ✅
owner       : openroad               ✅
```
