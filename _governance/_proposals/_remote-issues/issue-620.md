# GitHub Issue #620: TEMPLATE-UPGRADE：文档评估 Prompt 的同会话增量读取指针（19-docs-evaluation）

> Source URL: https://github.com/emily8421/ai-project-template/issues/620
> State: CLOSED
> Closed: 2026-12-01（吸收范围：v1.83.5 PR #622 (squash 9dd3098)；详见 issue 关闭评论）
> Labels: proposal, from:tplmate
> Author: emily8421
> Created: 2026-12-01T13:24:34Z
> Updated: 2026-12-01T13:24:34Z
> Mirrored at: 2026-12-01T13:31:37Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：文档评估 Prompt 的同会话增量读取指针（19-docs-evaluation）

> 来源：tplmate（emily8421/tplmate）派生项目回流
> 提出日期：2026-12-01
> 状态：候选（待维护者 triage）

## 0. 提案摘要

`ai/prompts/review/19-docs-evaluation.md` 的「请先阅读」节要求阅读全部规则文件，但未与 `ai/session-rules.md` §3.2（同会话规则复用边界）打通：同一会话内已完成其他任务链（如同步收尾、需求确认）后再执行评估的 AI，按字面指令会全量重读已加载的规则包，产生可避免的大额上下文成本。执行 AI 只能靠自行判断引用 §3.2 才能裁剪——Prompt 自身未授权这一步。本提案在读取清单处补一条同会话增量读取指针，复用既有 §3.2 机制，不新增机制。

## 1. 动机

实测观察（一个派生项目同会话执行「模板下行同步全链 → 阶段评估」组合）：同步链已按任务路由最小必读集读取 `ai/session-rules.md`、`ai/rules-core.md` 等规则；随后执行 E2 阶段评估时，评估 Prompt 字面要求「先阅读 ai/index.md 列出的全部规则文件」，全量规则面（global-rules / document-lifecycle-rules / implementation-lifecycle-rules / project-rules / doc-standards 00-05）合计数千行——其中同会话已读且未变更的部分重读纯属重复成本。该场景对所有派生项目的「同会话多任务链 + 评估」组合普遍成立，且会话越长成本放大越明显。

## 1.1 与既有规则的关系（去重）

| 既有规则 / 机制 | 关系类型 | 说明 |
|---|---|---|
| `ai/session-rules.md` §3.2 同会话规则复用边界 | 复用，不重复定义 | §3.2 已定义复用条件与失效条件；本提案仅在评估 Prompt 读取清单挂指针，让字面指令与 §3.2 打通，不新增第三套口径。 |
| `ai/index.md` 任务路由表章节级标注（评估场景可只读 §x / §y） | 互补，正交 | 路由表管「单个文件读哪些章节」；本提案管「同会话已读过的文件不重复读」——两个正交的降本维度，叠加使用。 |
| 同步 Prompt「同步提交后对被同步改写的规则文件做 diff 定向重读（替代同步前整读回退包）」 | 同源先例 | 12-sync-template 路由标注已有「定向重读替代整读」先例；本提案把同类口径延伸到评估场景，保持一致性。 |

## 2. 拟改（1 处）

`ai/prompts/review/19-docs-evaluation.md`「请先阅读」节首行之后补一条：

```text
- 同会话内已按 `ai/index.md` 任务路由读取、且此后未被修改的规则文件，按 `ai/session-rules.md` §3.2 复用，不重复整读；本清单按「本会话增量」执行（首次进入评估任务、规则文件被修改或同步后，仍按全量读取）。
```

## 3. 结构建议

不新增结构；仅在既有清单补一个条目，措辞与 §3.2 失效条件对齐（规则 / 入口文件被修改或同步、跨任务 / 跨仓库后来源不确定时回退全量读取）。

## 4. 版本影响

- **PATCH**：Prompt 读取指令补强（指针 + 边界重申），无新增下游行为触发点、无同步结构变化、无自检断言变化。
- 预期 L3 e2e 豁免（PATCH 口径）。

## 5. 影响面

- 触达文件：仅 `ai/prompts/review/19-docs-evaluation.md`（同步清单内覆盖件，随模板下行同步分发）。
- 下游受益：所有派生项目使用 19（整体 / 阶段 / 单文档三粒度）做评估的场景；单会话多任务链越常见收益越大。
- 16-docs-system-audit 是否需要同款指针：不在本提案范围（保持最小变更），可由维护者在 triage 时单独评估。
- 存量派生项目：无迁移，下次评估任务自然生效。

## 6. 验证方式

- 提出方派生项目已按此口径实践一次（同会话同步链 → 阶段评估：复用判断有效，未命中 §3.2 失效条件，评估结论完整）。
- 模板侧落地后：`check-template.sh --summary` 全量自检不回归 + md-clean 触达面。

## 7. 提交前自检

- [x] 去项目化：正文不含提出方业务内容、私有路径、账号等敏感信息（实测观察仅描述为「一个派生项目的同会话同步链 → 阶段评估组合」）
- [x] 来源标识：头部已标 `> 来源：tplmate（emily8421/tplmate）派生项目回流`
- [x] 字段完整：动机 / 拟改 / 版本影响 / 影响面 / 验证方式
- [x] 去重声明：§1.1

## Comments

（截至镜像时刻 0 条评论。）
