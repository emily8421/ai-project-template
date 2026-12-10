# GitHub Issue #665: TEMPLATE-UPGRADE：launcher registry 回写会话入口——对账漂移的独立补登点单词

> Source URL: https://github.com/emily8421/ai-project-template/issues/665
> State: CLOSED（2026-12-10 关闭附锚点：PR #666 squash `08cd782`（v1.86.6）；吸收范围见 `_governance/_archive/proposals/README.md` 索引表）
> Labels: proposal, from:tplmate
> Author: emily8421
> Created: 2026-12-10T01:36:26Z
> Updated: 2026-12-10T01:36:26Z
> Mirrored at: 2026-12-10 09:39（本地镜像，GitHub issue 为评论与关闭状态权威源）
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：launcher registry 回写会话入口——对账漂移的独立补登点单词

> 来源：tplmate（emily8421/tplmate）派生项目回流
> 提出日期：2026-12-10
> 状态：待维护者评审（本 issue 即提案正文）；模板改动合并并下行同步后本提案移入 `_governance/_archive/proposals/`
> 涉及模板文件（拟改）：新增 `ai/prompts/maintainers/19-registry-writeback.md`；`scripts/launcher-menu.json` 追加 1 条 session 条目
> Release impact：minor（AI 建议，待维护者确认——README 明列「用户入口场景」归 minor）
> Release strategy：单独发布，或与 launcher / registry 主题维护窗口聚合

## 1. 动机（去项目化）

1. 派生项目下行同步的标准闭环（`ai/prompts/maintainers/12-sync-template.md`）已含「同步完成后回模板仓更新 registry 的 point-in-time 字段和 path status」的即时回写步骤（步骤 6），且 A13 完成判据门禁对未回写强制标「部分完成」并列补登路径——同步轮内的回写已有固定位置。
2. 但**补登**（同步轮之外的事后回写）没有独立入口。当同步主链已收口、registry 回写被延后（派生仓侧先收尾、维护者未及回母仓是常态），之后只有 `scripts/check-registry-drift.ps1` 对账能发现漂移——而它是 advisory 只读，自述「只报不修」。维护者每次补登都要凭记忆手拼「gh 实查判据 → 行编辑 → 复跑对账」步骤，判据（PR MERGED + mergeCommit 吻合）全靠人记。
3. 实证场景（本提案的直接来源）：某派生仓 2026-12-09 完成同步主链（同步 PR 已 squash 合并），registry 行未即时回写；次日在派生仓侧对账实跑报 1 项 DRIFT，只能人工回忆判据补登。该漂移还会让派生仓侧以「全仓 MATCH」为基线的验证项出现环境性失败，构成持续噪音。
4. 缺口本质：**对账（发现）与回写（处置）之间缺一个可点选的处置入口**。模板菜单红线已明确「点选 ≠ 授权，会话类仅生成点单词，远端状态变更仍须会话内逐项确认」，因此补一个 session 条目不绕过任何写入确认——它只是把判据与步骤固化成 prompt，消除凭记忆操作这一风险源。

## 1.1 与既有规则的关系（去重）

- **`ai/prompts/maintainers/12-sync-template.md` 步骤 6 + A13 门禁**（现行）：管**同步轮内**的即时回写与「部分完成」标注。**互补不重复**——本提案补「同步轮之外的事后补登入口」；prompt 12 的回写发生在同步会话内，本入口面向对账发现漂移后（或 A13 标部分完成之后）的独立会话。
- **`scripts/check-registry-drift.ps1`**（advisory 只读，v1.79.5 起）：管发现漂移，「只读：不修改任何文件；漂移仅提示，处置由维护者决定」。**互补不重复**——对账是体检，本入口是处置；脚本零改动，只报不修的职责边界原样维持。
- **`scripts/launcher-menu.json` 既有 session 条目**（c1-triage / sync-round / post-sync-cleanup / submit-proposal）：同形先例（source 指向 prompts + brief + scope）。**机制不同**——按同一形态新增一条，不改任何既有条目、不改清单结构。
- **registry.md 行格式与头部「更新：」注记**（既有，含 web-ui 回写先例句式）：**指向**——prompt 固化既有格式与句式，不引入新格式。
- **`ai/prompts/maintainers/17-submit-proposal.md` / `18-submit-feedback.md`**：**对象不同**——那两条管派生 → 模板仓的提案上报通道；本提案是模板仓内部的维护动作入口。

**本提案不重复它们**：现有机制已覆盖「同步内回写」与「漂移发现」；缺的是「漂移已发生时的独立补登 SOP + 可点选入口」。差异化即此一点。

## 2. 拟改（去项目化）

1. 新增 `ai/prompts/maintainers/19-registry-writeback.md`（19 号当前空闲，实查时点 2026-12-10）：单仓 registry 补登 SOP——输入仓名与目标版本 → 只读判据实查（PR MERGED + mergeCommit 吻合 + 该仓 TEMPLATE-BASE 版本一致 + Path status=verified）→ 回写该行 `Inherited` / `Last sync` / `Notes` 三字段 + 头部「更新：」注记一段 → 提交按写入确认点单 → 复跑 `check-registry-drift` 验证该仓转 MATCH。全文草案见 patch。
2. `scripts/launcher-menu.json` `items` 末尾追加 1 条单行 JSON session 条目：`key=registry-writeback`、`scope=maintainer`、`source` 指向上列 prompt、`brief` 一句话（含判据与停点）。严守清单既述解析约束：每条目单行 `{}`、字段顺序固定、值内禁双引号与换行、中文引号用「」。

具体 old→new 见 `TEMPLATE-UPGRADE-launcher-registry-writeback-patch.md`。

## 3. 版本与影响

- 建议版本：MINOR。理由：提案收件箱 README 明列「用户入口场景」为 minor 例——本提案新增一类可点选的维护者会话入口（新 prompt + 新菜单条目）；不改既有条目、脚本行为与同步机制。
- 下行影响：`scripts/launcher-menu.json` 与 `ai/prompts/` 均在同步清单内 → 派生仓随下次同步获得新条目；派生仓图形消费侧只读消费本清单，自动可点选。scope=maintainer 的显示判据为 MAINTAINERS.md 存在性（#522），模板仓必显；派生仓消费侧行为以各仓实现为准（先例：同为 scope=maintainer 的 registry-drift 条目已在派生仓图形界面正常点选执行）。
- 成本：1 个新 prompt 文件 + 菜单 1 行；无脚本改动、无 schema 变更、无迁移。
- 边界：本入口不改变「只报不修」哲学——回写仍是模板仓会话内、逐项确认的人工维护动作；prompt 固化的是判据与步骤，不是自动化。判据不吻合（PR 非 MERGED / mergeCommit 不一致 / Path status 非 verified）一律停止。

### 3.1 验证方式

1. `scripts/check-template.sh --summary`：launcher-menu 清单指向目标存在性 advisory 全绿（menu 条目与 prompt 文件同一 PR 落地）。
2. 菜单解析约束自查：新条目单行 `{}`、字段顺序 `key,type,title,source,brief,scope`、值内无双引号与换行。
3. 落地后在模板仓点选一次：生成的点单词内容完整、source 文件可定位。
4. 演练一次补登：对一笔已合并的同步 PR 走完判据 → 回写 → 复跑 `check-registry-drift` 该仓转 MATCH，记录退出码与输出尾。

## 4. 影响面与适用性

- 适用：模板仓维护者（scope=maintainer）；同步轮之外的对账漂移补登场景。
- 不适用：同步轮内的即时回写（继续走 prompt 12，本入口不接管）；派生仓会话内直接改母仓文件（继续被停点禁止，本入口的 prompt 明确写入该停点）；同步 PR 未合并或状态存疑的仓（先查明，不回写）。
- 不涉及：`check-registry-drift.ps1` 的任何修改、registry 行格式变更、同步机制与 A13 门禁变更。

## 5. 待维护者裁决

1. Release impact 取 minor 还是 patch（新增入口场景 vs 视为纯增量附加件）。
2. prompt 编号取 19，还是随当期 prompts 系列整体排号。
3. 菜单条目 title / brief 措辞。
4. prompt 中「更新：」注记是否固化固定句式（本提案按既有 web-ui 回写先例句式起草，未自创格式）。
