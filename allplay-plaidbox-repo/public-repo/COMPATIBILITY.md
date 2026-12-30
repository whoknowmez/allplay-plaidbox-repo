# PlaidBox 开源软件源兼容性审计报告（自动生成）

> 生成时间：`2026-12-30 09:55:08Z` · 架构标准：**纯 Chromium WebApp (`L1~L4`) + Host Bridge / Top StatusBar API**

## 软件源：AllPlay 车友签名源 (`allplay-pages`)

- **签名状态**：ECDSA P-256 已签名 (`95b156ea1bbdb8...`)
- **应用与版本**：`1` 款应用 / `1` 个发行版本包

| 应用 ID | 名称 / 版本 | 形态 (`surfaces`) | 权限 | 处理器平台 (`infoz` AMD / `ice` Intel) | 固件版本范围 | 最低 Chromium | 车型 / 横竖屏 | 审计结论 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `allplay.carplay` | AllPlay 无线 CarPlay `v1.0.0` | 开关 *(免刷新)* | `L4` | 仅 AMD (`infoz`) | 全固件通用 | 不限 | 3,Y,S,X,CT (横/竖屏) | Intel MCU2 将自动回退兼容版或触发提示；要求 PlaidBox >= v2.7.0；建议补充 fw_min 标定 |

