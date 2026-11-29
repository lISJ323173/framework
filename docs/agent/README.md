# AI Agent 协作记录

本目录归档开发过程中与大模型编程 Agent 的会话导出（PDF）。这些文件用于说明
**需求拆解、方案取舍、调试过程**是如何一步步推进的，与仓库里的提交历史互为补充。

## 已归档的会话

| 文件 | 内容 | 大小 |
|---|---|---|
| [design-gimbal-plan.pdf](design-gimbal-plan.pdf) | 自稳云台方案的整体设计与任务拆解 | 12.9 MB |
| [framework-agent-session-1.pdf](framework-agent-session-1.pdf) | framework 分层（bsp / port / device / module / application）与构建链路的会话记录之一 | 4.6 MB |
| [framework-agent-session-2.pdf](framework-agent-session-2.pdf) | framework 会话记录之二：外设驱动、FreeRTOS 任务与健康监测 | 6.5 MB |
| [webots-embeddedai-agent-session.pdf](webots-embeddedai-agent-session.pdf) | webots 仿真与 EmbeddedAI 子项目相关的会话记录 | 4.4 MB |

四个文件合计约 28 MB，均未超过单文件限制。

## 未能附上的记录

需要说明的是，本项目实际使用 Agent 的跨度远大于这四份文档。以下记录**没有**随本目录提交：

- **过于分散的片段**：大量会话是围绕单个编译错误、一次寄存器读数、一条串口日志展开的
  短对话（往往只有几轮），单独导出没有上下文，汇总导出又会产生大量重复内容；
- **已归档到别处的记录**：部分会话随对应子项目（`projects/yaw-pitch-gimbal`、
  `projects/EmbeddedAI`、`projects/webots-`）分别留存，没有再复制一份到本仓库，
  以避免同一份内容在多处出现版本不一致；
- **无法导出的记录**：一些调试过程发生在串口终端与调试器的实时操作中，
  只留下了结果（见各子项目的 `docs/` 与提交信息），原始交互没有可导出的文本。

因此本目录可以视为**代表性样本**而非全量存档。判断工作过程时，建议以
`git log` 的提交粒度（每个功能点单独提交，提交信息写明改动与验证结果）为主，
本目录的 PDF 为辅。

## 阅读建议

1. 先看 [design-gimbal-plan.pdf](design-gimbal-plan.pdf) 了解目标与拆分；
2. 再看两份 framework 会话，对照 `docs/architecture.md` 的分层图；
3. 最后看 webots 与 EmbeddedAI 部分，了解子项目如何接入。

> 会话内容由大模型生成，其中的代码片段可能早于仓库最终版本；
> **以仓库当前代码与 `docs/` 下的实测记录为准**。
