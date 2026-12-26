# GitHub Issue #712: web-fullstack-profile §5.3 补「文件膨胀阈值棘轮」参考实现（声明单源 + 基线 reason 机制）

> Source URL: https://github.com/emily8421/ai-project-template/issues/712
> State: CLOSED（2026-12-26 关闭附锚点：PR #715 squash `1fbd9a4`（v1.88.0——web-fullstack-profile §5.4 棘轮参考实现（可选接入）+ `file-size-ratchet-playbook.md` 新增进同步清单 + release-closing 按需件行双指针；playbook 纳入拍板与谱系承接说明见 issue 关闭评论）；吸收范围见 `_governance/_archive/proposals/README.md` 索引表）
> Labels: proposal, from:LUMEN_demo_T2.1
> Author: emily8421
> Created: 2026-12-25T04:59:31Z
> Updated: 2026-12-25T04:59:31Z
> Mirrored at: 2026-12-26T02:53:11Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：web-fullstack-profile §5.3 补「文件膨胀阈值棘轮」参考实现（声明单源 + 基线 reason 机制）

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流（2026-12-25 起草）
> **状态：2026-12-25 跨仓提交**——本地实证批（LUMEN task-221 `fa1c3c91` / task-222 `7405ab00`）已落地，用户点单攒批提交（同批评审分层提案按用户裁决改挂 Tier 1 实证回填后再提交）；提交前收件箱与既有 issue 去重复核已过（「棘轮 / ratchet in:title」零命中）。

## 1. 动机

模板 `web-fullstack-profile.md` §5 已有文件治理三层体系（L1 职责表 → L2 结构检查 → L3 阈值信号），其中 L3 只给了阈值约定表（250 / 300 整数惯例）——**只有「何时该拆」的信号，没有「不许继续膨胀」的机器约束**。派生项目的实际行为分两族：

1. **各自发明**：LUMEN 本地实战出「阈值棘轮」机制（拦「新增超限文件」+「既有超限文件继续膨胀」，棘轮只进不退）并运行 ~4 个月，实证有效——38 条超限登记全部被机器约束钉住，无一处静默膨胀；但机制细节（阈值规则内嵌脚本、基线只记行数不记理由）是迭代出来的，第二批项目要重踩一遍才能收敛。
2. **悄悄放弃**：没有现成机制时，「阈值超标 → 该拆了」只停留在文档信号层，批次间超标文件静默变长，最终退化为「没人看」。

共同缺口：L3 层缺一个**可复制的机器棘轮参考实现**，以及配套的「何时登记基线 vs 何时拆分」成文标准。另外 LUMEN 实战发现：阈值规则内嵌在脚本里、文档表另行维护时，两处必然漂移（LUMEN 本地已实查到漂移）——单源声明是机制的一部分，不是可选项。

## 2. 拟改

`template-docs/profiles/web-fullstack-profile.md` §5.3「阈值信号（L3，兜底）」阈值表之后，增补一小节「棘轮参考实现（可选接入）」：

> **文件膨胀阈值棘轮（可选接入，参考实现）**：在 L3 信号之上加一道机器约束——拦「新增超限文件」与「既有超限文件继续膨胀」，棘轮只进不退：
>
> 1. **阈值声明单源**：路径模式 → 阈值 → 理由 → 处置入口的规则表放一份机器可读声明文件，检查脚本与项目文档表都从它派生；规则内嵌脚本 + 文档另行维护必然漂移。
> 2. **超限基线 + reason 必填**：既有超限文件登记进基线文件；基线条目必须含「为何超限」的理由字段，检查脚本校验非空（缺理由 = 失败）——「登记」不是免责，是把债务写成可审计的欠条。
> 3. **登记标准**：拆分优先（超限先对照 L1 职责表拆分，登记是例外）；登记须理由 + 批次锚点；cap 只升不降；文件降至阈值内可摘除条目（随批登记）。
> 4. **形态与力度**：脚本骨架由派生项目按栈自实现（模板不给跨语言通用脚本）；本节为参考实现说明，不强制接入、不引入 check-template 断言——项目在 `docs/05` 或同等技术规格文档声明是否接入及理由。

配套（可选，同批或后续）：`template-docs/templates/` 增补一份 `file-size-ratchet-playbook.md`，收录 LUMEN 实战的脚本结构要点（自身路径定位仓库根 / 换行符计数口径 / 覆盖面摘要输出 / reason 校验失败文案给处置入口）与登记标准全文。

## 3. 版本影响 / 影响面 / 验证方式

规范文字增补 + 可选模板文档一份；无脚本、无 CI 门、无 check-template 断言（与 `rd-data-chain.md` §4「避免过度治理」口径一致）。预估 MINOR（新增 template-docs 文件 + profile 小节）。

- **影响面**：`web-fullstack-profile.md` §5.3 +1 小节；（可选）`template-docs/templates/` +1 文件。采用派生项目获得一份实战验证过的防膨胀机制图纸；未采用项目零影响。
- **验证方式**：文档存在性 + §5.3 小节指针（人工 / 模板收尾自检，不设机器门）；机制本身的验证由各接入项目的检查脚本自担。

## 4. 与既有规则的关系（去重）

- `web-fullstack-profile §5` 三层体系：本提案是 L3 层的**落地机制补全**，不动 L1/L2；「规范 + 机器约束成对」与模板既有治理偏好一致。
- `implementation-lifecycle-rules §6.2` 质量门口径（适用性裁剪）：本提案明确「可选接入 + 项目声明」，不新增强制 Gate。
- LUMEN 本地实证材料：`docs/research/2026-12-25-governance-candidates-evaluation.md`（候选②③）；本地机制落地批 = LUMEN task-221（声明单源 + reason 校验）/ task-222（god class 拆分实战受益例）。

## 5. 提交前置清单（到时执行）

1. task-221 / task-222 落地并在 CHANGELOG / 09 留痕（实证材料就位）。
2. 对照模板仓收件箱与 issue 列表去重复核。
3. 用户点单 → `ai/commands/submit-proposal.md` 跨仓开 issue（标题 / 双标签单次核验）。
