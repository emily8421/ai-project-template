# GitHub Issue #653: TEMPLATE-UPGRADE：伴生工具仓 / 轻量交付仓的裁剪声明与 UI 适用边界

> Source URL: https://github.com/emily8421/ai-project-template/issues/653
> State: CLOSED（2026-12-09 关闭附锚点：PR #659 squash `237661b`（v1.86.2，Batch B）；吸收范围见 `_governance/_archive/proposals/README.md` 索引表）
> Labels: proposal, from:LUMEN_demo_T2.1
> Author: emily8421
> Created: 2026-12-07T13:52:50Z
> Updated: 2026-12-07T13:52:50Z
> Mirrored at: 2026-12-09 13:21（本地镜像，GitHub issue 为评论与关闭状态权威源）
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：伴生工具仓 / 轻量交付仓的裁剪声明与 UI 适用边界

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流（2026-12-07 起草）

## 1. 动机

派生项目维护态常产生**伴生工具**需求（数据导入器 / 迁移器 / 本地处理器），实践中往往以独立轻量 git 仓承载（不套模板：无 docs 链 / 无 CI / 无下行同步）。某派生项目的数据导入伴生工具在首个 UI 交付批暴露失误链：

1. 「轻量」被沉默执行成「规范豁免」——裁剪未显式声明，UI 交付规范（本仓 `ai/doc-standards/frontend-interaction.md` + `ui-prototype-strategy.md`）漏适用；
2. UI 交付未声明基线、未对照交互惯例、实现还漏挂静态资源（用户看到无样式裸 HTML）；
3. 启动器 .bat 用 UTF-8 中文注释被 cmd 按 ANSI 代码页解析碎裂，双击启动失败——绕过入口直跑程序的验证形成「代码对、入口坏」盲区。

共性根因：**轻量交付仓的规范适用面靠 AI 临场裁量，裁量失守即规范失守**。既有规范自身有「豁免须写明理由」（`ui-prototype-strategy.md` §1）与「不应把布局基线从零抛给用户」（§5）的要求，但「适用边界」未覆盖「模板外交付仓」场景，裁剪声明无落点。

## 2. 拟改

1. **`ai/doc-standards/ui-prototype-strategy.md` §1 适用范围**：补一句「适用于任何仓库的 UI 交付物，含派生项目的伴生工具仓 / 轻量交付仓」。
2. **`ai/doc-standards/ui-prototype-strategy.md` §5 后新增小节「伴生工具仓 / 轻量交付仓的裁剪声明」**：
   - 不套模板的交付仓，其会话入口文件（CLAUDE.md / AGENTS.md 等）必须含「适用规范指针」：适用面 / 豁免面 / 豁免理由三栏；
   - 新交付物类型动手前先声明「适用 / 豁免 + 理由」，不得沉默裁剪；
   - 拍板 / 验证包 / 完成记录落回宿主派生项目任务卡（不建 docs 链也要可追溯）；
   - 推远端 / 发安装包等动作须宿主项目用户单步确认。
3. **`ai/doc-standards/ui-prototype-strategy.md` 新增「成品 vs 所选基线视觉自检最小清单」**（建议 + 默认，不设 CI 门）：信息层级 / 对齐与间距 / 密度对照所声明基线 / 空态与错误态齐备 / 焦点可见 / 点缀色 ≤2 / 静态资源可达冒烟（无样式裸 HTML 防线）。
4. **`ai/doc-standards/frontend-interaction.md` §1 触发条件**：补一条「伴生工具仓的 UI 交付同样触发」。

## 3. 版本影响 / 影响面 / 验证方式

纯规范文字增补；无脚本 / 无 CI 门（与 `template-docs/maintainer/rd-data-chain.md` §4「避免过度治理」口径一致）。预估 PATCH~MINOR。

- **影响面**：改动集中于 `ai/doc-standards/ui-prototype-strategy.md`（§1 一句、§5 后新增一小节、另新增视觉自检清单小节）与 `ai/doc-standards/frontend-interaction.md`（§1 一条）；适用对象为一切以独立轻量仓承载 UI 交付物的派生项目（伴生工具 / 数据导入器 / 迁移器等）；不新增流程与门禁，仅补「声明义务」。
- **验证方式**：维护者 triage 文字审阅；宿主派生项目已按本提案口径实战回归一轮（基线声明 + 逐条对照 + 视觉自检清单 + 入口链验证），补救措施实测有效（见 §5）。

## 4. 与既有规则关系（去重）

- 不新增模式、不新增流程——是 §1「豁免须写明理由」与 §5「不应把布局基线从零抛给用户」两条既有要求的**适用边界补全**；
- 与「派生项目自建目录 / 项目产出区直接写」既有口径不冲突（约束的是声明义务，不是目录结构）；
- 未重复 `frontend-experience-brief` / UI brief 链路（那是探索阶段规范，本提案管交付仓声明义务）。

## 5. 实证依据

某派生项目伴生工具（数据导入器，独立轻量仓）首个 UI 批失误链全录：裁剪未声明 → UI 规范漏适用 → 无样式交付 + 启动器编码故障；修复后的补救（基线声明 + 逐条对照 + 裁剪指针 + 入口链验证）实测有效，已沉淀为宿主项目任务卡可复用形态。
