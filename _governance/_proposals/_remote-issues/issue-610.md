# GitHub Issue #610: TEMPLATE-UPGRADE：续接记录 §6.1 rollup 自动执行 + 登记合并纪律 + 指标口径修正——防提示型瘦身机制裁决拖延期无限膨胀

> Source URL: https://github.com/emily8421/ai-project-template/issues/610
> State: CLOSED
> Closed: 2026-12-01（吸收范围：v1.83.4 PR #621 (squash 704a4c6)；详见 issue 关闭评论）
> Labels: proposal, from:LUMEN_demo_T2.1
> Author: emily8421
> Created: 2026-12-01T06:15:48Z
> Updated: 2026-12-01T06:15:48Z
> Mirrored at: 2026-12-01T13:31:37Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：续接记录 §6.1 rollup 自动执行 + 登记合并纪律 + 指标口径修正——防提示型瘦身机制裁决拖延期无限膨胀

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流
> 状态：待 triage（2026-12-01 由来源派生仓提交；派生仓本地已按本提案口径先行执行，镜像以本 issue 为准）
> 证据强度：单次严重膨胀事故（9 天 44 条 / 约 5.4 万 token 级续接成本），机制提示 ×3 均因裁决排队搁置（结构性缺口，非偶发遗漏）

## 1. 动机（去项目化）

某派生项目维护态高频小批迭代期发生：续接文件（session-handoff）Latest checkpoint 自上次 rollup 后 9 天累计 44 条（另含按日 H2 节 16 个），文件达 506 行 / 约 5.4 万 token，每次会话续接整读成为最大单笔上下文成本。期间 §6.1 既有机制**提示了至少 3 次**（checkpoint 正文内自注「下次收尾先 rollup」、会话收尾正式提示、行动卡挂项登记），但机制为「提示型」——AI 提示后须用户裁决才执行，裁决被其他 backlog 挤压即无限拖延，膨胀在拖延期不受任何约束。

结构性根因有三：

1. **提示型机制在裁决拖延期无约束**：handoff 本是 AI 自动维护的本地 gitignored 文件（hotspot / pitfall 单条均「默认写入、不询问」），§6.1 rollup 却独占「提示 + 待裁决」口径，与其本地维护属性不对称。
2. **指标口径盲区**：§6.1 建议阈值「≥8-10 条或 ≥800-1000 行」。实测膨胀大头为**巨段单行**（元数据快照链单行十余 KB、checkpoint 条目单行数百字），行数口径严重漏报——事故文件 506 行未达行数阈值，而条数已达 45+；行数达标时 token 成本早已数倍于预期。
3. **机制只覆盖 checkpoint 区**：行动卡「前一卡」链与元数据「Updated at」快照链是同等量级的膨胀源（前者百余行、后者单行巨段持续追加），§6.1 未纳入 rollup 范围，瘦完 checkpoint 后它们继续无界增长。

## 2. 拟改（old → new 建议）

**改动一**（`ai/session-rules.md` §6.1）：触发后的处置从「提示 rollup」改为「AI 收尾直接执行」，并补登记合并纪律与手术安全口径。建议在「触发」条目后追加三条：

> **自动执行口径（裁决拖延期防膨胀）**：§6.1 触发条件满足时，AI 在当次任务收尾直接执行压缩归档（保留近 3-5 条原文 + 移入 `.ai/session-handoff-archive/` + 「历史阶段摘要」弧线），不再列为挂项等待用户裁决——handoff 为 AI 自动维护的本地 gitignored 文件，rollup 归入 §4 自动维护职责，与 hotspot / pitfall 单条「默认写入」同口径。手术安全三件套固定：术前 `.bak` 备份；手术按脚本文件执行（多字节文本纪律）；术后「源区非空行 ⊆ 归档 ∪ 新文件」完整性对账。
>
> **登记合并纪律（源头减量）**：同一会话 / 同一天多批次只在收尾追加**一条终态 checkpoint**；批间进展更新任务卡与行动卡，不逐批追加 checkpoint 条目。
>
> **指标口径修正**：触发指标为「自上次 rollup 新增 checkpoint ≥ N 条 **或** 文件 ≥ M 行」双口径并行；行数阈值应按「巨段单行」实际成本校准（行数口径对巨段单行严重漏报，维护者可另取字节 / token 量级辅助口径）；行动卡「前一卡」链与元数据快照链超长时随同 rollup 一并压缩为「Previous snapshot（historical）」行，不再只管 checkpoint 区。

**改动二**（联动，`ai/session-rules.md` §4 收尾自检清单）：「handoff rollup 自检」条目表述同步从「提示 rollup」改为「达阈值 → 当次收尾执行 rollup」。

## 3. 影响面与版本判断

- **影响文件**：`ai/session-rules.md` §6.1（主体）+ §4（触发点一行）；均为方法论文件，无脚本 / CI 断言（handoff 为 gitignored 本地文件，无法机械化检查，与 §4.2「无自检门禁」同口径）。
- **行为变化**：AI 侧 rollup 从「提示待裁决」变「收尾自动执行」——用户让渡一次裁决点，换拖延期防膨胀；保留近 3-5 条的机械规则 + 完整性对账 + 归档原文可回溯兜底风险。登记合并纪律约束写入密度，源头减量。不改变 §1 裁决链优先级，不新增门禁。
- **版本判断建议**：PATCH（既有小节口径收紧 + 条目追加，无新章；对照 #440 MINOR 因新增整节，本提案仅改写既有机制条目）。
- **验证方式**：人工——收尾自检核对阈值是否触发、rollup 是否当次执行；膨胀复发即证据升级重提。
- **风险与兜底**：自动压缩的保留段选择可能不当——兜底 = 保留近 3-5 条机械规则 + 完整性对账 + 归档可回溯（用户可随时要求恢复任一条原文）；指标误报代价为一次提前的例行压缩，可接受。

## 4. 与既有规则的关系（去重）

- **issue #314「handoff Latest checkpoint rollup 机制」（同源 CLOSED COMPLETED，2026-08-11）**：同源递进关系——#314 补的是「机制从无到有」（把 §4.2 rollup 形态移植到 handoff，即现行 §6.1 的落地来源）；本提案管「机制落地后实测失效的执行层收紧」（提示型 → 自动执行 + 指标口径盲区 + 覆盖面缺前卡链）。本提案不废除 #314 落地的压缩 / 归档 / 指针结构，非重复非替代。
- **`session-rules §6.1` 既有 rollup 机制**：不废除其压缩 / 归档 / 指针结构，只改「触发后处置」（提示 → 自动执行）并补指标口径与覆盖面——执行层收紧，非替代。
- **`session-rules §4`「AI 应主动维护续接文件，不等用户额外提醒」**：本提案是该原则对 rollup 的落地延伸（现 §6.1 与该原则不对称）。
- **`session-rules §4.1 / §4.2`「默认写入、不询问」**：handoff rollup 同为本地 gitignored 维护材料，口径对齐。
- **`TEMPLATE-UPGRADE-handoff-candidate-evidence-annotation`（本地草案，2026-11-03）**：彼提案管「续接记录写什么」（候选表述依据锚点），本提案管「续接记录长到多大致使何时瘦」——写入质量 vs 体积治理，互补不重复。
- **「历史阶段摘要」结构**：既有，不动。

## 5. 证据留档

事故全过程与手术留痕在来源派生项目：rollup（十四）执行记录（45 条归档 + 完整性对账零缺失，handoff 506→364 行）、pitfall 单条 `2026-12-01-line-surgery-keep-side-unasserted`（手术哨兵须删/留双向 + 对账固化尾步）、hotspot 阶段 U 模式③（handoff 5.4 万 token 级整读放大每次续接成本，压缩欠账与成本放大的量化关联）。本仓已按本提案口径先行执行（自动执行 + 登记合并纪律 + 双口径阈值写入项目专属规则 `ai/project-rules.md` §6），后续若二犯即升级证据重提。

## Comments

（截至镜像时刻 0 条评论。）
