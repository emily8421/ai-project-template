# GitHub Issue #604: 提案：项目术语集（glossary）管理机制——落点、结构与派生执行触发点

> Source URL: https://github.com/emily8421/ai-project-template/issues/604
> State: CLOSED
> Closed: 2026-12-01（吸收范围：v1.83.0 PR #608 (squash 7c22d8b)；详见 issue 关闭评论）
> Labels: proposal, from:tplmate
> Author: emily8421
> Created: 2026-11-30T12:36:39Z
> Updated: 2026-11-30T12:36:39Z
> Mirrored at: 2026-12-01T13:30:00Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：项目术语集（glossary）管理机制——落点、结构与派生执行触发点

> 来源：tplmate（emily8421/tplmate）派生项目回流
> 提出日期：2026-11-30
> 状态：候选（待维护者 triage）

## 0. 提案摘要

模板当前有「模板方法论词汇索引 + 字段级数据词典 + 术语一致行为规则」三块散件，但**没有项目概念级术语集的落点、结构定义与执行触发点**：派生项目在整个文档生命周期中不会被任何规则触发建立或维护术语集，且 `docs-scaffold/02-srs.md` 存在指向不存在机制的悬空指针。本提案补齐该机制：项目术语集落 `docs/glossary.md`（概念级、项目产出区、唯一权威源），定义表结构，并在文档生成、编辑、评审三个环节加入触发点；力度为建议 + 默认，无 CI 断言（与反过度治理口径一致）。

已在提出方派生项目完成真实试点（需求阶段建种子 14 条术语，全部带来源锚点），试点观察见 §6。

## 1. 动机

现状盘点（四个散件、三个缺口）：

| 既有 | 性质 | 缺口 |
|---|---|---|
| `template-docs/glossary.md` | 模板方法论词汇索引（PLM / SC-ID / 状态词等），同步覆盖件 | 只解释模板自身词汇，人读参考，无项目术语写入路径 |
| `ai/doc-standards/06-db-design.md` 数据词典 | 字段级定义（可选增强） | 只覆盖数据字段，不覆盖概念级术语 |
| `ai/global-rules.md` §10 第 1 条 | 行为规则：术语首次出现给定义、后续名称一致 | 有要求、无载体——AI 与评审无可对照的权威物 |
| `template-docs/docs-scaffold/02-srs.md` | `- 定义：（术语表位置）` | **悬空指针**：指向一个不存在的机制 |

缺口归纳：

1. **无落点**：项目术语集应放在哪、结构是什么，模板未定义。
2. **无触发**：派生项目执行中（需求生成、文档编辑、评审、健康度复核）没有任何环节触发术语集的建立与维护——「派生执行不触发术语集管理」。
3. **无对照**：`16-docs-system-audit` / `24-docs-health-review` 的术语一致检查只能凭评审者注意力，没有权威对照物。

## 1.1 与既有规则的关系（去重）

| 既有规则 / 产物 | 关系类型 | 说明 |
|---|---|---|
| `template-docs/glossary.md`（模板词汇索引） | 对象不同 + 互补不重复 | 它解释模板方法论词汇；本提案的项目术语集承载项目概念术语。两个文件分层不混写，术语集头部声明分层边界。 |
| `doc-standards/06` 数据词典 | 层级不同 | 词典管字段级、术语集管概念级，互链不合并；无持久化项目词典不适用而术语集仍适用。 |
| `global-rules §10` 第 1 条（术语一致行为规则） | 机制不同（要求 vs 载体） | 本提案为既有行为要求提供权威对照物与登记路径，不重复定义行为本身。 |
| `16-docs-system-audit` / `24-docs-health-review` 术语一致检查 | 合并入 | 对照物升级：存在 `docs/glossary.md` 时以其为权威对照；不存在时维持现行为并建议补建。 |
| `document-lifecycle-rules §7`（横切事实与权威源） / §9（变更传播） | 指向 | 术语定义属横切事实：定义变更按 §9 传播，不另立变更规则。 |
| `global-rules §5`（docs 根目录白名单）与 `docs/README.md §4` | 合并入 | 白名单增补 `docs/glossary.md` 一个条目（连同 `docs/README.md §4` 同步措辞）。 |

## 2. 拟改（5 处）

1. **`ai/global-rules.md` §5 + `docs/README.md` §4**：docs 根目录白名单增补 `docs/glossary.md`；一句话定位——项目概念级术语唯一权威源，与 `template-docs/glossary.md`（模板词汇索引）分层不混写。
2. **`template-docs/docs-scaffold/02-srs.md`**：「（术语表位置）」落点明确为 `docs/glossary.md`；同步核查 `ai/doc-standards/02-srs.md` 是否有对应审计字段需补。
3. **`ai/prompts/docs/00-generate-or-complete-docs.md` + `ai/prompts/docs/04-edit-single-doc.md`**：各增一条——新概念首次出现时查 `docs/glossary.md`；无则登记候选条目（定义 + 来源锚点）；歧义 / 高频术语须人工确认后转已确认。需求阶段（00-03 生成）从 inputs 提取候选术语建种子，交用户确认核心项。
4. **`ai/prompts/review/16-docs-system-audit.md` + `ai/prompts/review/24-docs-health-review.md`**：术语一致检查对照物升级（见 §1.1）。
5. **`ai/document-lifecycle-rules.md`**：增小节定义术语集生命周期（落点 / 结构 / 触发点 / 变更传播指向 / 力度），并在 §5 生成矩阵 `docs/inputs/*` 行下游影响中补 glossary 提及。

## 3. 结构建议

复用 `template-docs/glossary.md` 已验证表格式，五字段：

```text
| 术语 | 定义 | 同义词与禁用别名 | 来源锚点 | 状态 |
```

- 状态词典复用 `document-lifecycle-rules §7.1`（候选 → 已确认），不新造状态词。
- 来源锚点指向 inputs 章节、裁决 ID 或上游文档章节，保证术语可追溯（§6 追溯链精神）。
- 力度：建议 + 默认；Lean 剖面可裁剪为只登记高歧义术语；不引入 check-template 断言或 CI 门禁（反过度治理口径一致）。

## 4. 版本影响

- **MINOR**：新增下游行为要求（全部派生项目的文档生成 / 编辑 / 评审增加术语登记与对照动作）+ docs 根目录白名单变化。
- 预期 L3 e2e 豁免（文档规则增补 + 白名单一行，无骨架 / 同步机制结构触达）。

## 5. 影响面

- 触达文件：global-rules、document-lifecycle-rules、2 个生成 Prompt、2 个评审 Prompt、02-srs scaffold（及 doc-standards/02 核查）、docs/README.md、template-sync.json 登记（docs/README.md 已在清单内，无新增同步文件——glossary.md 本身是项目件**不入**同步清单）。
- 存量派生项目：不追溯改写，渐进适用（下次文档生成 / 评审时按触发点生效）。
- 与同步机制关系：`docs/glossary.md` 是项目产出区文件，不入 `template-sync.json`；模板侧只改规则与 scaffold。

## 6. 验证方式与试点反馈

- 提出方派生项目已完成真实试点：需求阶段建种子 14 条项目术语（全部带来源锚点与状态），覆盖「生成时登记」「评审对照」「分层边界」三个触发场景；未发现与模板词汇索引的混淆案例。
- 模板侧落地后：`check-template.sh --summary` 全量自检不回归；下行同步到一个活跃派生项目执行一次 00-03 生成，验证触发点实际生效。
- 试点观察：来源锚点采用「inputs 章节 / 裁决 ID」双锚点，登记成本低；分层声明有效避免与模板词汇索引混淆。

## 7. 提交前自检

- [x] 去项目化：正文不含提出方业务术语内容、路径、账号等敏感信息（试点仅描述为「一个派生项目」）
- [x] 来源标识：头部已标 `> 来源：tplmate（emily8421/tplmate）派生项目回流`
- [x] 字段完整：动机 / 拟改 / 版本影响 / 影响面 / 验证方式
- [x] 去重声明：§1.1
