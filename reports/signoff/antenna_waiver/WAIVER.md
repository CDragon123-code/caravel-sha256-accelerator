# WAIVER_A2_P1 — A2-P1 天线（Side-area）违例豁免申请

> 依据：项目「与 golden wrapper 同基准比较」的 antenna waiver 方法。
> 状态：A2-P1 routing 结果，DRT=0；LVS=0（Total errors=0，七之六十二）。

## 摘要

| 指标 | run19 基线 | A2-P1 | 变化 |
|---|---|---|---|
| Antenna violators | 35 | 12 net / 13 记录 | -66% |
| 最大 Side-area ratio | 12.91× | **4.97×** | -62% |
| ≥5× 严重违例 | 12 | **0** | 全消除 |
| DRT | 0 | 0 | 保持 |
| hold buffer | 540 | 258 | -52% |
| RSZ-0064 | 1 次级 | 1 次 | 未恶化 |

## 冻结版 GDS 绑定

本 waiver 仅适用于以下冻结版 GDS，不适用于任何重新生成的 GDS。

```text
Final GDS:            user_project_wrapper.gds
Size:                 158,569,942 bytes
MD5:                  4951b6dc5d0e5fe050fa42d65e6ba9a9
Antenna:              12 violations
Worst Side-area ratio: 4.97×
Golden reference:      11.64×
Severe violations ≥5×: 0
```

> 若 GDS 重新生成，必须重新计算 MD5，并重新确认 antenna 结果与 waiver 绑定关系。同一 DEF 经 Magic 二次生成，GDS MD5 会因生成元数据/输出顺序变化而漂移（已实测）。

## 结论

A2-P1 剩余全部 12 条 Side-area 违例的**最大 ratio = 4.97×**，**显著低于历史 golden wrapper 最严 Side-area ratio 11.64×**（官方 golden wrapper 本身存在同类 antenna 违例并最终流片）。按项目既有 waiver 框架，这些剩余违例可豁免。

## 逐条 violators 列表（12 net / 13 记录）

| # | Net | Pin | Layer | Partial area | Required area | Ratio |
|---|---|---|---|---|---|---|
| 1 | la_data_in[64] | mprj/la_data_in[64] | met3 | 1989.02 | 400.00 | 4.97× |
| 2 | la_data_in[64] | mprj/la_data_in[64] | met4 | 1147.05 | 400.00 | 2.87× |
| 3 | la_oenb[64] | mprj/la_oenb[64] | met4 | 1975.68 | 400.00 | 4.94× |
| 4 | wb_clk_i | mprj/wb_clk_i | met3 | 1252.95 | 400.00 | 3.13× |
| 5 | wbs_cyc_i | hold258/A | met4 | 709.74 | 400.00 | 1.77× |
| 6 | wbs_dat_i[0] | hold158/A | met4 | 677.53 | 400.00 | 1.69× |
| 7 | wbs_dat_i[3] | hold162/A | met4 | 659.42 | 400.00 | 1.65× |
| 8 | wbs_dat_i[4] | hold130/A | met4 | 639.30 | 400.00 | 1.60× |
| 9 | wbs_dat_i[6] | hold134/A | met4 | 419.92 | 400.00 | 1.05× |
| 10 | wbs_dat_i[7] | hold170/A | met4 | 403.92 | 400.00 | 1.01× |
| 11 | wbs_stb_i | hold113/A | met4 | 520.15 | 400.00 | 1.30× |
| 12 | net210 | hold89/A | met1 | 1364.23 | 400.00 | 3.41× |
| 13 | net247 | hold17/A | met3 | 567.09 | 400.00 | 1.42× |

## 附注

- 违例位置：12 net 中 9 个为 hold buffer 的 A 端（输入端），3 个为 macro 输入端口（mprj/la_data_in[64]、mprj/la_oenb[64]、mprj/wb_clk_i），2 个为内部 net（net210、net247）。
- 最严重历史条目 `wbs_dat_i[24]/hold485/A = 12.91×` 已消除。
- 硬门槛状态：LVS=0 已达成（Total errors=0，七之六十二）；本 waiver 绑定冻结版 GDS（MD5=`4951b6dc5d0e5fe050fa42d65e6ba9a9`）。

---

*生成：TRAE | 日期：2026-08-19（2026-08-20 补绑冻结版 GDS） | 依据节点：CARAVEL-SOC-PLAN.md 七之六十/七之七十二*
