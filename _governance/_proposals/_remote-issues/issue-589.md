# GitHub Issue #589: TEMPLATE-UPGRADE：技术选型主流性评审规则与形态 profile 选型推荐约定

> Source URL: https://github.com/emily8421/ai-project-template/issues/589
> State: CLOSED
> Closed: 2026-11-28（吸收范围：v1.82.0 PR #600 (squash 5a3a358)；详见 issue 关闭评论）
> Labels: proposal, from:meeting-minutes
> Author: emily8421
> Created: 2026-11-21T05:16:04Z
> Updated: 2026-11-21T05:16:04Z
> Mirrored at: 2026-11-28T12:19:27Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：技术选型主流性评审规则与形态 profile 选型推荐约定

> 来源：meeting-minutes（emily8421/meeting-minutes）派生项目回流

- 提案基线版本：v1.75.4
- 日期：2026-10-28
- 类型：规则增补（选型评审要求）+ 模式推广（形态 profile 选型推荐）
- 建议版本影响：MINOR（新增行为要求与约定，不改默认流程、不新增自检断言；终判由维护者 triage 定级）

## 动机（WHY）

多项目管理者实证痛点：各派生项目技术栈组合各异带来三类风险——

1. **AI 生成质量**与栈主流度相关：主流栈训练语料充足，AI 生成缺陷率低；冷门栈等于放弃这层保障。
2. **维护者认知切换成本**：每个项目一套栈，跨项目 review、排障、安全审计全部重学。
3. **选型经验不可跨项目复用**：A 项目踩过的选型坑，B 项目无机制地重踩。

当前模板缺口：

- 04 ADR 表有「理由 / 替代方案 / 取舍」字段，但**无主流优先原则**——选冷门方案而不留主流性论证也合规。
- `tech-env-evaluation` 只评「环境能不能跑」，不评「选型该不该这么选」（主流性、社区活跃度、官方支持、AI 语料熟悉度）。
- `web-fullstack-profile` §10 的「选型默认判据」模式（v1.75.3 #474）未推广为通用约定；Android 等其他形态无对应 profile。

派生项目实证：一次 Android 选型评审中，AI 主动做了主流性核验（发现官方已官宣某栈为唯一推荐方向、另一候选运行时新增 NPU 支持与多个新模型家族），但模板规则不要求此步骤——核验结论无处强制落盘，换一个项目可能就不做了。

## 拟改（WHAT）

### P1 主流性评审规则

建议落点：`ai/global-rules.md`（L0 通用层，紧跟现有选型相关条款）+ `ai/doc-standards/04-architecture.md` §5（ADR 最低字段表）：

- **默认主流优先**：技术选型默认取该领域主流方案（官方推荐 / 社区事实标准 / 活跃维护）。
- **偏离须论证**：不选主流时，必须记录「主流方案为何不适配（过于复杂 / 与需求冲突 / 约束排除）+ 更优理由」，并作为待确认项供用户选择，不得静默偏离。
- **ADR 增「主流性评估」记录要求**：主流性结论 + 核验时点 + 核验来源（官方文档 / 社区数据 / 评估报告）。
- **评审落盘不新增类型**：主流性评审结论记录于 ADR 字段或既有 `tech-env-evaluation` 报告，不新设独立报告类型。
- **渐进适用**：新选型适用；存量项目既有选型不追溯改写。

### P2 形态 profile 选型推荐约定

建议落点：`template-docs/profiles/` + `ai/global-rules.md` §5 引用一句：

- 推广 `web-fullstack-profile` §10 模式：各形态 profile 含「主流栈基线 + 选型判据 + 偏离登记」节。
- 新形态按需建 profile（如 `android-app-profile`）；来源项目的 Android 选型记录可作首份实证素材回流。
- 跨项目选型经验回流沿用既有提案通道（global-rules §9.1），由维护者 triage 时人工沉淀进对应 profile。

### P3 缓行项（明确不做，记录理由）

**跨项目技术栈自动收集汇总机制**：不首期建设。理由：具体技术名过时快（实证：单次选型评审核验即发现某运行时半年内新增多个模型家族与硬件加速支持）；模板级「权威目录」会成为高维护负担与过时误导源，且与模板技术栈中立原则冲突。既有提案通道 + 维护者人工沉淀已覆盖需求；运行 ≥3 个项目 / ≥6 个月后按实际摩擦再评估是否机制化。

## 版本影响

MINOR：新增行为要求与约定；不改默认流程、不新增 check-template 断言、不改同步清单；下游采用面为全部派生项目的新技术选型决策。

## 影响面

- 全部派生项目的新技术选型决策与 04/05 文档生成行为。
- 形态 profile 维护者（新增约定与沉淀入口）。
- 存量项目既有选型不受影响（渐进适用）。

## 验证方式

1. 维护者 triage 评审本提案。
2. 试点样例：来源项目的 Android 选型 ADR 已按「主流性评估 + 偏离论证 + 同族对比验证」格式改写，可作对照样例随提案参考。
3. 不引入 check-template 自检断言（与「无自检门禁、避免过度治理」既有口径一致）。

## 与既有规则关系（去重）

- 与 `web-fullstack-profile` §10（v1.75.3 #474）同向：把该模式从 Web 形态推广为通用约定并补主流性维度，不重复定义。
- 与 `tech-env-evaluation` 互补：该评估管「环境能不能跑」，本提案管「选型该不该这么选」；落盘复用其报告，不新增报告类型。
- 与 `ai/global-rules.md` §5.4 UI 默认基线同构：从 UI 风格推荐基线推广到技术栈选型。
