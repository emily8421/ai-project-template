# GitHub Issue #628: TEMPLATE-UPGRADE：快速续接中 Git 辅助配置权限警告的分流

> Source URL: https://github.com/emily8421/ai-project-template/issues/628
> State: CLOSED
> Labels: proposal, from:LumiOne-Framework
> Closed: 2026-12-02（吸收范围：v1.83.6 PR #630 (squash 1bf9773；与 #627 同批合并实施)；详见 issue 关闭评论）
> Author: emily8421
> Created: 2026-12-02T02:06:19Z
> Updated: 2026-12-02T02:06:19Z
> Mirrored at: 2026-12-02T04:58:11Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

> 来源：LumiOne-Framework（emily8421/LumiOne-Framework）派生项目回流
>
> 状态：草案，待模板维护者评审；提出日期：2026-12-02
> Release impact：none（仅起草提案）；若实施，建议 patch，待维护者确认
> Release strategy：同主题维护窗口聚合；如多项目复现阻断，再评估提前处理

# TEMPLATE-UPGRADE：快速续接中 Git 辅助配置权限警告的分流

## 1. 问题现象与证据边界

一次派生项目的“读取续接点”中，本地只读 Git 检查出现 `warning: unable to access '.../.config/git/ignore': Permission denied`。包含多项检查的组合命令最终退出码为 0，但输出被截断，未分别记录各子命令退出码及完整输出。AI 按 `ai/rules-core.md` §4 的权限异常停报要求停下，随后将整次 Git 状态描述为“不能可靠核对”，未输出续接摘要。此次没有验证忽略文件的配置来源、权限成因，也没有确认各项 Git 事实的完整性。

该警告指向仓库外的用户级忽略文件；是否由 Git 的 `core.excludesFile` 配置或其他机制触发，尚待非受限环境核实。不能由组合命令的退出码推断每个子命令均成功，也不能仅凭警告断言分支、HEAD、工作区文件清单全部失效。忽略文件读取异常可能使未跟踪文件展示与正常环境不同；实际影响待验证。

## 2. 分析与动机

- `ai/session-rules.md` §3.1 要求逐项报告 Branch / HEAD / VERSION、工作区、stash / worktree；`ai/rules-core.md` §4 要求权限异常立即停报，以及关键事实与辅助能力按失败域隔离。
- 当 Git 返回成功状态但标准错误含辅助配置权限警告时，缺少可操作的衔接判据：AI 可能将可用事实一并判无效，也可能忽略警告，把未核实的工作区清单当作完整事实。
- 这是受限运行环境与 Git 用户级配置交互的通用风险，不依赖派生项目业务；目前只有一次组合命令观察，尚未证明跨项目复现或实际数据遗漏。

## 3. 拟改（供评审）

1. 在 `ai/rules-core.md` §4 既有“预检精确查询与失败域隔离”段落补充：逐项记录 Git 命令的退出码、标准输出和标准错误；不得用组合命令的总退出码代替逐项检查。
2. 在 `ai/session-rules.md` §3.1 或权威恢复契约 `ai/commands/resume.md` 补充分流：关键 Git 检查非零退出、关键字段缺失或事实冲突时立即停报；检查成功但辅助配置报权限警告时，先停报警告，列出已取得及待复核字段，不一概判定 handoff stale 或 Git 全部不可用。
3. 仅在用户确认后，按既有权限与沙箱规则选择非受限环境复核，或基于已确认事实给出明确标注缺口的恢复摘要；不得在同一 checkpoint 内自动重试同一失败点、修改全局 Git 配置、绕过忽略规则或无证据宣称工作区干净。若无法满足 `ai/commands/resume.md` 的最低事实字段，应说明恢复未完成。
4. 保留 `ai/commands/resume.md` 作为摘要格式唯一权威源；优先合并进现有规则，不增设独立规则、脚本或门禁。

## 4. 与既有规则的关系（去重）

- `ai/rules-core.md` §4 已要求权限异常停报、失败域隔离；本提案仅澄清“成功退出但标准错误有权限警告”的裁决，不削弱停止与确认门禁。
- `ai/session-rules.md` §3.1 已要求逐项标注状态、Git 事实优先；本提案不修改 handoff stale 判据或远端“未复核”边界。
- Windows 中文乱码的 UTF-8 重读规则解决输出编码问题，不适用于 `Permission denied`；两种异常不应混判。

## 5. 影响面与版本建议

本提案仅新增派生仓收件箱文档，`Release impact = none`，不修改 `VERSION`。若模板采纳且仅澄清既有分流，拟改 `ai/rules-core.md`、`ai/session-rules.md` / `ai/commands/resume.md` 的既有段落，建议 patch；若变更默认停报行为，应由维护者另行评估级别及风险。

## 6. 验证方式与待确认

1. 可控环境分别检查正常 Git 调用、单项非零退出、退出 0 但忽略文件权限警告、组合命令部分失败；逐项保存退出码、警告及可用字段。
2. 用“分支 / HEAD 可确认但工作区忽略结果待复核”和“关键 Git 事实不可得”两组样例核验回答：保留已知事实、停报警告，不虚报 `handoff fresh`，不静默重试、写文件或联网。
3. 待确认：目标 Git 版本及沙箱配置下的实际退出码、未跟踪文件展示影响，及是否存在可合并的同类模板提案。复核前不把可能影响写成已验证缺陷。

## 7. 处置建议

建议模板维护者先核对复现证据与既有提案，再决定是否纳入同主题维护窗口；不为单次警告增设全局豁免。本提案尚未提交模板仓或创建远端 issue。
