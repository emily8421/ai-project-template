# GitHub Issue #668: 收口清单补「用户可见 UI 改动 → 用户手册对应节核对」挂钩

> Source URL: https://github.com/emily8421/ai-project-template/issues/668
> State: CLOSED（2026-12-10 关闭附锚点：PR #674 squash `f26533a`（v1.86.7——收口清单 §2 +1 行 + implementation-lifecycle-rules §7.1 +1 行）；吸收范围见 `_governance/_archive/proposals/README.md` 索引表）
> Labels: proposal, from:LUMEN_demo_T2.1
> Author: emily8421
> Created: 2026-12-10T05:25:48Z
> Updated: 2026-12-10T05:25:48Z
> Mirrored at: 2026-12-10
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：收口清单补「用户可见 UI 改动 → 用户手册对应节核对」挂钩

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流（2026-12-09 起草）
> 状态：本地草案，待提交模板仓 issue；采纳落地后随下行同步归档

## 1. 动机

某派生项目的用户操作手册（`docs/env/user-guide.md`，同时是应用内帮助速查的内容源）自上次专项刷新后**冻结 4 个月 / ~66 个版本**，期间 UI 大改（移动适配、空间模型、编辑器改造、设置面板、多标签等），累积失真：元信息已错误（仍写「不支持移动端」）、界面总览图与现状不符、整章缺失（设置面板 / 快捷键体系 / 空间模型）。

根因是机制缺口而非写作质量：

1. 收口回写职责权威表（`ai/implementation-lifecycle-rules.md` §7.1）只列 08 / 09 / CHANGELOG / VERSION——手册不在收口链上；
2. 派生项目收口速查清单虽挂了「手册」按需件，但触发词写「面向成员的新能力上线」——维护态高频的实战反馈批 / 交互反馈批 / 卫生批大量改动用户可见 UI 却不满足该触发词，挂钩 90+ 版从未开火。

## 2. 拟改

1. **`template-docs/templates/release-closing-checklist-template.md` §2 按需件表**：新增一行——
   触发条件「本批含用户可见 UI / 交互 / 流程改动（增强批 / 实战反馈批 / 交互反馈批同样触发；纯后端契约 / 测试基建 / 治理记录不触发）」→ 件「用户 / 团队手册对应节核对：界面词汇变了改章节名、流程变了改正文、截图失真重拍」→ 锚点「项目手册文件对应章节」。
   既有「用户入口变化」行（README / 阶段指针 / **手册元信息**）保持不动——那条管元信息，本行管内容对应节，两者并存不重复。
2. **`ai/implementation-lifecycle-rules.md` §7.1 回写职责表**：补一行——触发「用户可见 UI / 交互改动」→ 必须检查「用户 / 团队手册对应节」（与既有行同粒度一行；无 CI 门）。

## 3. 版本影响 / 影响面 / 验证方式

纯规范文字增补；无脚本、无 CI 门（与 `template-docs/maintainer/rd-data-chain.md` §4「避免过度治理」口径一致）。预估 PATCH。

- **影响面**：模板收口清单模板 §2 一行 + §7.1 一行；所有派生项目收口核对受益。
- **验证方式**：维护者 triage 文字审阅；宿主派生项目已按新触发词实战一轮——本提案起草批即手册全量重写批（宿主清单 #8 已同步强化，docs 直推先例），重写逐节核对即挂钩口径首跑。

## 4. 与既有规则关系（去重）

- 不与「入口刷新核对」（README / §1 阶段指针 / 手册**元信息**随批推进）重复——本提案管手册**内容对应节**；宿主项目速查清单 #5 / #8 两行并存。
- 不新增流程与门禁：Sprint 收口人工核对链自然吸收（一行核对项）；截图重拍以「失真才拍」为准，不强制每批全量重拍。
- 未重复 E6 反向同步 / docs-sync-from-code（那是代码事实回写 docs 00-09 链路；手册是 env 辅助留痕区，走清单核对）。

## 5. 实证依据

- 宿主项目 user-guide 冻结 v3.17.1（2026-08-29 刷新）→ v3.83.0（2026-12-09 重写）；逐节失真清单见宿主重写批任务卡（元信息错误 / 流程已重构未反映 / 整章缺失三类）。
- 漂移窗口内 ~90 个合并批次全部不满足旧触发词（「面向成员的新能力上线」）——挂钩形同虚设的实证。
