# GitHub Issue #590: TEMPLATE-UPGRADE：sync-methodology 命令文件与 12-sync-template Prompt 去重（单一权威源）

> Source URL: https://github.com/emily8421/ai-project-template/issues/590
> State: CLOSED
> Closed: 2026-11-28（吸收范围：v1.79.7 PR #595 (squash efc5bf1)；详见 issue 关闭评论）
> Labels: proposal, from:meeting-minutes
> Author: emily8421
> Created: 2026-11-21T05:16:06Z
> Updated: 2026-11-21T05:16:06Z
> Mirrored at: 2026-11-28T12:19:27Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：sync-methodology 命令文件与 12-sync-template Prompt 去重（单一权威源）

> 来源：meeting-minutes（emily8421/meeting-minutes）派生项目回流

- 提案基线版本：v1.75.4
- 日期：2026-10-27
- 类型：文档结构去重（双写漂移风险消除）
- 建议版本影响：PATCH（纯文档去重，不改行为、不新增能力层级、不改同步清单与自检断言）

## 动机（WHY）

`ai/commands/sync-methodology.md` 与 `ai/prompts/maintainers/12-sync-template.md` 存在大段内容双写：

1. **预检两阶段契约**：A/B 阶段定义、失败域隔离规则、`pass / fail / not-checked` 输出语义、精确路径查询要求——两文件各写一遍，且命令文件为压缩转写版，措辞已与 Prompt 出现细微分叉。
2. **A13 完成判据门禁**：判据矩阵字段、状态语义（完成 / 等价替代 / 轻量执行 / 未执行…）、「不得称完整闭环」的判定规则——两文件各含一张完整矩阵定义；`template-docs/templates/derived-sync-report-template.md` 中还有第三份矩阵表。
3. **执行流程步骤级细节**：命令文件「执行流程」含 15 步，其中大量步骤（版本读取方式、dry-run grep 口径、workflow 检查、提案收口规则）与 Prompt SOP 步骤 3–22 语义重复。

这违背命令索引自身的维护规则（`ai/commands/README.md` 维护规则第 1 条：「命令文件不得复制大段 Prompt 正文，避免与 ai/prompts/ 双写漂移」）。派生项目一次同步任务的实测成本：两文件合计约 320 行规则上下文，其中估算过半为重复语义；双写已在预检契约措辞上产生可见漂移，后续维护者改一处漏一处。

## 拟改（WHAT）

权威源划分建议：

| 内容 | 唯一权威源 | 其他位置 |
|---|---|---|
| 执行细节（预检契约、SOP 步骤、命令行为、停止清单） | `ai/prompts/maintainers/12-sync-template.md` | 命令文件删除，仅保留指向 |
| A13 判据矩阵字段与填写格式 | `template-docs/templates/derived-sync-report-template.md`（表格范式）+ Prompt（收尾门禁语义） | 命令文件压缩为一句话引用（字段要求 + 状态语义各一句） |
| 命令文件保留 | 用户说法、适用 / 不适用场景、必读文件、**高层步骤骨架**（仅角色 / 模式分诊与闭环环节顺序，不含步骤级细节）、写入风险、续接要求 | — |

配套：`ai/commands/README.md` 维护规则第 1 条可在同步命令上落地为自查口径（如「命令文件执行流程超过 N 步或复现 Prompt 段落即违规」），供维护者与 C1 triage 参考。

## 版本影响

- PATCH：仅文档去重，无行为变化、无新断言、无同步清单改动；两文件并行维护的存量项目不受影响（下次同步覆盖即收敛）。

## 影响面

- 全部派生项目的 `/run sync-methodology` 使用者：读取上下文成本下降，规则读取路径不变（仍从命令文件路由到 Prompt）。
- 模板维护者：双写维护点收敛为单点，C1 triage 不受影响（提案文件命名与目录约定不变）。
- `git-guide.md` §5 不在改动范围（其作为 SOP 权威文档的地位不变，Prompt 自述为「把该流程整理成可复制给 AI 执行的 Prompt」，本提案不动摇该链路）。

## 验证方式

1. 去重后 grep 复核：命令文件中不再包含预检契约完整段落与 A13 矩阵完整字段表（保留一句话引用）。
2. 路由完整性人工复核：仅读命令文件的新手仍能被正确引导至 Prompt 获取全部执行细节（必读文件清单未变）。
3. `scripts/check-template.sh` 全量自检通过（文件均在同步清单内，无断言新增）。

## 与既有规则关系（去重）

- `ai/commands/README.md` 维护规则第 1 条（命令文件不得复制大段 Prompt 正文，避免双写漂移）：**互补不重复**——该条是一般性禁令，本提案是它在同步命令上的具体落地执行方案（拟改表 + 自查口径建议），不新增平行机制。
- `ai/commands/sync-methodology.md` 与 `ai/prompts/maintainers/12-sync-template.md`：本提案的**改造对象**（双写消除），非竞争性提案；改造后权威源划分见拟改表，两文件均保留、职责收敛。
- `git-guide.md` §5：**指向关系不变**——其作为 SOP 权威文档的地位不动摇（Prompt 自述为该流程的可复制化整理，本提案不触碰该链路，已在影响面声明）。
- 同批 v1.75.4 系列其余三份提案（CI 样板库 / 文档生成与阶段门禁强化 / 主流性评审约定）：**对象不同**——分别针对 CI 附件、生成侧门禁、选型评审，均不涉及 sync 命令与 12 号 Prompt 文件结构，无重叠。
- C1 triage 流程（`ai/prompts/maintainers/11-template-proposal-summary.md`）：**不受影响**——提案文件命名与目录约定不变，本提案不改 triage 输入契约。

## 实证记录

派生项目 v1.75.4 同步任务（2026-10-27）实测：单次同步任务的规则上下文读取中，两文件重复段为主要成本之一，且预检契约压缩版与 Prompt 全文版已出现措辞分叉（命令文件步骤 1 的契约摘要 vs Prompt「执行要求」段）。详见该派生项目同步运行记录「可优化点归纳」条目（去项目化转写为本提案，运行记录本身含项目事实，不随提案上行）。
