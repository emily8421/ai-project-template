# GitHub Issue #636: TEMPLATE-UPGRADE-v1.83.4 观察记录（hotspot / pitfall）本地提炼 staging 自动执行——summary 入库「识别并询问」边界不变

> Source URL: https://github.com/emily8421/ai-project-template/issues/636
> State: CLOSED
> Closed: 2026-12-02（吸收范围：v1.85.2 PR #638 (squash 564b11e)；详见 issue 关闭评论）
> Labels: proposal, from:gmbl_project
> Author: emily8421
> Created: 2026-12-02T05:50:51Z
> Updated: 2026-12-02T05:50:51Z
> Mirrored at: 2026-12-02T05:56:32Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE-v1.83.4 观察记录（hotspot / pitfall）本地提炼 staging 自动执行——summary 入库「识别并询问」边界不变

> 来源：gmbl_project（emily8421/gmbl_project）派生项目回流
> 状态：候选（本地起草，2026-12-02；待提案方审阅后决定是否提交模板仓 issue；基线版本 v1.83.5）

## 1. 动机

v1.83.4（issue #610，2026-12-01 落地）把 **handoff rollup** 从「提示」改为「自动执行口径」，动机原文是「防提示型瘦身机制裁决拖延期无限膨胀」——该裁决正确且有效。但同类提示型机制在 **hotspot / pitfall 的阶段汇总（rollup）** 上仍然存在：`ai/session-rules.md` §4.2 / §4.3 现行口径为「累计 ≥3 份未汇总即**提示**……并**询问**是否把提炼结论写入入库路径」。其结果是：

1. **挂项反复复发**。达阈值后若用户当次不入库，下一批记录很快再次达阈值，「已有多份记录，建议生成 summary」的提示逐会话重复出现，形成与 #610 所解决的 handoff 膨胀完全同构的「裁决拖延期无限挂项」。
2. **入库的人工摩擦被放大**。现行形态下，用户即使决定入库，AI 也要重新读取全部原始记录做一遍提炼（提示时点 ≠ 提炼完成时点），决策成本高——这正是用户倾向拖延、挂项复发的直接原因。

v1.83.4 明确把 hotspot / pitfall 的 **summary 入库**排除在自动执行之外（「仍保持『识别并询问』边界，不受本条影响」）——理由是入库写的是 git 跟踪文件（`_governance/ai-records/`），需要人工确认走 PR。这个排除本身正确，但它把「本地提炼」（纯 gitignored 本地操作）也一并留在了提示型。拆开看，两个环节的治理属性完全不同：**本地提炼 = AI 自动维护的本地观察材料（与单条「默认写入」同口径）；入库 = 需人工确认的正式记录**。前者可以自动化，后者应当维持人工。

### 1.1 与既有规则的关系（去重）

- **v1.83.4 / #610（§6.1 自动执行口径）**：同族机制、相邻环节——彼案管 handoff（纯本地文件，已自动化）；本案管 hotspot / pitfall 的 **staging 段**（本地段自动化），并显式不触碰彼案明确保留的入库人工边界。互补不重复、不放宽任何确认门禁。
- **§4.2 / §4.3 现行「提示 + 询问」口径**：本提案把达阈值处置从「提示并询问是否提炼」改为「当次收尾自动执行本地提炼 staging + 一行汇报 + 草稿就绪提示」；**入库的「识别并询问」边界原样保留**，仅形态优化（审草稿代替重新提炼）。
- **§4 单条记录「默认写入」口径**：staging 与单条写入同属本地 gitignored 观察材料的自动维护职责，同一治理逻辑的自然延伸，不新增平行机制。
- **§6.1 手术安全三件套**：staging 同样适用（提炼前草稿文件自备份或追加式写入、归档而非删除原文、覆盖清单对账），不另立手术规则。

## 2. 提案方可核实实例（非通用规则正文）

本仓 handoff 挂项记录：「token-hotspots 本地 3 份达 rollup 阈值待用户裁决」（2026-11-16）、「hotspot 本地 6 份 / pitfall 本地 5 份均达 rollup 阈值待裁决」（2026-12-01）等——2026-11-16 至 2026-12-02 期间 ≥5 个 checkpoint 携带该挂项；阶段汇总 Rollup 5 / 6 / 7 全部由用户逐次点单才执行。2026-12-02 收尾时本地计数再次达双阈值（hotspot 8 份 / pitfall 7 份），用户显式反馈「这也是经常会出现的，每次都要手动说处理」。

## 3. 拟改与边界

- `ai/session-rules.md` §4.2 / §4.3 各改一处「累计汇总触发」条目，达阈值处置改为：
  1. **本地提炼 staging 自动执行**：达阈值时 AI 在当次收尾直接提炼，结论草稿写 `<对应目录>/pending-summary-draft.md`（gitignored，结构与 §4.2 的 SUMMARY 最小结构一致）；已提炼单条标注「已纳入本地草稿（待入库）」并归档至 `<对应目录>-archive/`（类比 §6.1 归档而非删除）；后续新增记录再次达阈值时在既有草稿上追加，不重建。
  2. **计数口径随动**：rollup 触发阈值改为「未被 staging 草稿纳入的本地记录 ≥3 份」——staging 后本地计数清零，挂项不再复发。
  3. **收尾汇报一行带过**：staging 完成份数 + 草稿路径 + 「可随时点单入库」提示；不设独立确认步骤。
  4. **入库维持人工**：`_governance/ai-records/*/SUMMARY.md` 的写入保持「识别并询问」不变——用户确认入库时，AI 以 staging 草稿为底稿提交审阅（去敏核对 + PR），不再重新提炼；草稿与入库 SUMMARY 的一致性由入库时人工核对兜底。
  5. **登记合并纪律同款适用**：同一会话 / 同一天多批次只做一次 staging，不逐批执行。
- 边界：不改入库「识别并询问」边界（v1.83.4 裁决原样保持）；不引入 check-template 断言或 CI 门禁；不改单条记录「默认写入」口径；§6.1 handoff rollup 不动；不新建目录规范（`pending-summary-draft.md` 与归档目录均在既有 gitignored 观察目录内）。

## 4. 版本影响与影响面

- 建议由维护者按「既有机制同族收尾、本地流程自动化、无断言 / 同步结构 / 入库边界变化」判 PATCH（与 v1.83.4 同族判据一致）；不预先指定发版号。
- 适用所有启用 hotspot / pitfall 观察记录的派生项目；未启用观察记录的项目行为不变。

## 5. 验证方式

全量自检（`check-template.sh --summary`）+ md-clean 触达面 + `git diff --check`；L3 e2e 豁免（PATCH 口径）。落地后提案方仓库可直接作为运行实例对照：staging 自动执行后收尾汇报仅一行、本地未汇总计数清零、入库仍需用户一句确认。
