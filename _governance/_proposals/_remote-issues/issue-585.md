# GitHub Issue #585: TEMPLATE-UPGRADE：Sprint 引入新系统能力时的平台权限 / 清单声明核对

> Source URL: https://github.com/emily8421/ai-project-template/issues/585
> State: CLOSED
> Closed: 2026-11-28（吸收范围：v1.79.7 PR #594 (squash 092d0f4)；详见 issue 关闭评论）
> Labels: proposal, from:meeting-minutes
> Author: emily8421
> Created: 2026-11-21T05:15:39Z
> Updated: 2026-11-21T05:15:39Z
> Mirrored at: 2026-11-28T12:19:27Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

> 来源：meeting-minutes（emily8421/meeting-minutes）派生项目回流

# TEMPLATE-UPGRADE：Sprint 引入新系统能力时的平台权限 / 清单声明核对

- 提案日期：2026-11-19
- 状态：收件箱（未上行；拟与 v1.75.4 提案批合并上行，走 `/run submit-proposal` 跨仓单独确认）
- 实证：meeting-minutes Sprint 5 真机首轮联网即全败——设计文档完整声明了 LLM 出站调用（含契约 / 红线 / 重试），但 AndroidManifest 缺 `INTERNET` 权限（Sprint 0 权限清单未随能力演进复核），六问检查未覆盖平台声明层（偏差 DEV-P-004，docs/design/asr-llm-pipeline.md §9）

## 动机

能力设计 ≠ 平台声明。移动端项目（Android / iOS / 桌面）中，系统能力（网络 / 传感器 / 存储 / 相册 / 通知等）通常要求平台清单显式声明权限；现有规则链（六问查设计文档完备性、run-dev-task 查输入齐备性）都不检查「本次 Sprint 引入的系统能力是否已在平台清单登记」，首触能力 Sprint 会以运行时失败的形式暴露。

## 拟改（一句话，advisory 级）

`ai/implementation-lifecycle-rules.md` §5「单任务执行规则」方案要素中补一条检查项：

> - 平台声明核对：任务引入新的系统能力（网络 / 传感器 / 存储 / 相册 / 通知 / 定位等）时，编码前核对平台权限与清单声明（AndroidManifest / Info.plist / entitlements 等）已登记；设计文档不重复声明，但实现前须过此检查，缺失时先补清单再开工。

## 版本影响建议

PATCH（新增一条 advisory 检查项，不改变既有强制语义；不引入 check-template 断言——「是否新能力」是语义判断，无法机械化，与模板「避免过度治理」口径一致）。

## 与既有规则的关系（去重）

- 六问（implementation-lifecycle §5.1）：查设计文档能否驱动编码；本项查平台声明层，互补不重叠。
- run-dev-task 使用前准备：查输入文档 / 评估 / UI 齐备；本项属实现侧平台事实核对，同层补位。
- L0「先契约后实现」：管接口契约；本项管系统权限声明，正交。

## 验证方式（若采纳）

实现「新系统能力 Sprint」时按此检查项走一遍即产出证据（清单登记 + 提交 diff）；不引入 CI 门禁。
