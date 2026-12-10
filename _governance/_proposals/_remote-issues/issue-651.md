# GitHub Issue #651: TEMPLATE-UPGRADE：global-rules §5 .ai/ 白名单补 rollup 归档目录（消除规则不同步）

> Source URL: https://github.com/emily8421/ai-project-template/issues/651
> State: CLOSED（2026-12-09 关闭附锚点：PR #658 squash `f9bff16`（v1.86.1，Batch A 与 #652/#654 同批）；吸收范围见 `_governance/_archive/proposals/README.md` 索引表）
> Labels: proposal, from:tplmate
> Author: emily8421
> Created: 2026-12-07T13:41:18Z
> Updated: 2026-12-07T13:41:18Z
> Mirrored at: 2026-12-09 13:21（本地镜像，GitHub issue 为评论与关闭状态权威源）
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：global-rules §5 `.ai/` 白名单补 rollup 归档目录

> 来源：tplmate（emily8421/tplmate）派生项目回流
> 提出日期：2026-12-07
> 状态：待提交（点单后按 submit-proposal 开 issue；模板改动合并并下行同步后本提案移入 `_governance/_archive/proposals/`）
> 涉及模板文件（拟改）：`ai/global-rules.md` §5「`.ai/` 内部白名单」一行

## 1. 动机（现象实例）

1. `ai/session-rules.md` §4.2 / §4.3 / §6.1 定义了 hotspot / pitfall / handoff checkpoint 的 rollup 归档目录（`.ai/token-hotspots-archive/`、`.ai/pitfalls-archive/`、`.ai/session-handoff-archive/`），并明确「用归档而非删除」「该目录由派生项目按需创建并自行 gitignore」。
2. 但 `ai/global-rules.md` §5「`.ai/` 内部白名单」只列 `token-hotspots/`、`pitfalls/`、`session-handoff-archive/`、`e2e-reports/` 四个子目录——**hotspot 与 pitfall 两个归档目录不在白名单**。§5 同节还有「清单外 = 审计对象」的准入审计口径，两规则因此不同步：派生仓按 session-rules 指引创建归档目录后，该目录即成「白名单外目录」，会被目录准入审计 / post-sync-cleanup 类检查命中误报。
3. 派生实例：tplmate 2026-12-02 首次 hotspot staging 归档时，`.gitignore` 半边缺失导致归档文件被 git 跟踪（已随模板 v1.85.2 同步修复 gitignore 行）；规则白名单半边至今未补——同一缺口的另一半。pitfall 观察记录（tplmate `_governance/ai-records/pitfalls/SUMMARY.md` #6「白名单跨规则不同步」）已登记。

## 2. 拟改（去项目化）

`ai/global-rules.md` §5「`.ai/` 内部白名单」行：子目录清单 `token-hotspots/`、`pitfalls/`、`session-handoff-archive/`、`e2e-reports/` 补 `token-hotspots-archive/` 与 `pitfalls-archive/`（与 session-rules §4.2 / §4.3 归档口径对齐；`session-handoff-archive/` 已在列，补齐后三归档目录口径一致）。

具体 old→new 见 `TEMPLATE-UPGRADE-ai-whitelist-archive-dirs-patch.md`。

## 3. 版本与影响

- 建议版本：PATCH（白名单清单行补齐，不新增机制、不改既有断言语义）。
- 下行影响：global-rules 属同步清单 → 派生项目随下次同步获得补齐；派生仓 `.gitignore` 为各项目自维护（模板 v1.85.2 起模板侧 `.gitignore` 已含两归档目录行，随同步下行的派生仓直接对齐；存量派生仓自行补）。
- 成本：一行清单变更，无迁移。

### 3.1 验证方式

1. 白名单行包含五子目录 + 顶层 session-handoff.md（人工核对）。
2. 任一派生仓创建两归档目录后，目录准入审计不再命中误报（一次真实 rollup 归档演练）。

## 4. 与既有规则的关系（去重）

- `ai/session-rules.md` §4.2 / §4.3 / §6.1：归档目录的定义源——本提案不改其语义，只让 §5 白名单与它对齐（消除「定义了目录但白名单不认」的不同步）。
- 与提案收件箱既有 `TEMPLATE-UPGRADE-review-scope-confirmation-and-semantic-review.md`（评审体系）无交集；已检索本仓收件箱未见同主题提案（triage 时请维护者复核模板仓收件箱）。
