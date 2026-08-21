# MANIFEST — 最终交付清单（简化版）

> 完整签核 MANIFEST 见项目源目录 `caravel_project/MANIFEST.md`（含全部 MD5）。

## 交付物

| 类别 | 文件 | 说明 |
|---|---|---|
| 版图 | `gds/user_project_wrapper.gds.gz` | 冻结 GDS（原 158MB，压缩后 ~19MB）|
| 网表 | `gl/user_project_wrapper.v.gz` | powered GL（原 119MB）|
| STA | `gl/user_project_wrapper.nl.v.gz` | STA netlist（原 55MB）|
| RTL | `design/rtl/` | SHA-256 核心 Verilog（Apache-2.0）|

## 签核状态

| 项目 | 状态 |
|---|---|
| DRT | ✅ 0 |
| LVS | ✅ 0 |
| DRC（m1 width/macro）| ✅ 0 |
| DRC（m1 space+）| ⚠️ 环境限制 |
| Magic DRC | ✅ 15 条已定性 |
| Antenna | ✅ 12 条 waiver |
| STA | ✅ 全 corner |

## 原 GDS MD5（溯源）

- `user_project_wrapper.gds`：`4951b6dc5d0e5fe050fa42d65e6ba9a9`
- powered GL `.v`：`bca9b00e18abdec708de8ac6280870ca`
- STA netlist `.nl.v`：`25b509cd3329702afeabb7d5cd119f05`
