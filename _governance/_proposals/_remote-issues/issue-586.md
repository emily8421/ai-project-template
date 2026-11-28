# GitHub Issue #586: TEMPLATE-UPGRADE：设计文档内流程触发词与状态机边的交叉一致性核对

> Source URL: https://github.com/emily8421/ai-project-template/issues/586
> State: CLOSED
> Closed: 2026-11-28（吸收范围：v1.79.7 PR #594 (squash 092d0f4)；详见 issue 关闭评论）
> Labels: proposal, from:meeting-minutes
> Author: emily8421
> Created: 2026-11-21T05:15:41Z
> Updated: 2026-11-21T05:15:41Z
> Mirrored at: 2026-11-28T12:19:27Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

> 来源：meeting-minutes（emily8421/meeting-minutes）派生项目回流

# TEMPLATE-UPGRADE：设计文档内流程触发词与状态机边的交叉一致性核对

- 提案日期：2026-11-19
- 状态：收件箱（未上行；拟与既有提案批合并上行，走 `/run submit-proposal` 跨仓单独确认）
- 实证：meeting-minutes Sprint 6 真机验收——同一设计文档内，Flow-D-003 写明触发「用户点击生成 / 再生成」，但 §3 状态机将 SUCCEEDED 定为终态且无「succeeded→pending」边，再生成触发被状态机 fail-fast 拦截且 Worker 兜底同样不可达（succeeded→failed 亦非法），UI 静默无反应（DEV-P-005，`docs/design/asr-llm-pipeline.md` §9）。三层审核均未拦截：六问 ③ 检查「有无答案」不查「互相一致」；状态机单测从当时的状态机图翻译而来（忠实断言了缺边）；编译期与机械校验均照不到。

## 动机

状态机是常见设计要素（任务 / 订单 / 审批流），「流程描述与状态机图各自正确、互相矛盾」是通病：每个要素单独看都有答案，六问式的「有无答案」检查抓不到两者之间的矛盾；单测与图镜像等从属物从主稿翻译而来，主稿内部不一致会被忠实继承。触发路径在状态机上无可达边时，缺陷只在运行时暴露。

## 拟改（一句话，advisory 级）

`ai/implementation-lifecycle-rules.md` §5.1 设计可驱动性六问，③ 算法逻辑项补交叉核对口径：

> - ③ 算法逻辑定位后，须与同文档内状态机 / 流程图**交叉核对**：每个业务流程的触发路径在状态机上都有可达边（如「再生成 / 重试 / 取消」等触发词），流程描述与状态机边互相矛盾时先补设计再开工；改状态机图须同步其从属物（单测断言、图镜像）。

## 版本影响建议

PATCH（六问 ③ 增补一句交叉核对口径，不新增独立检查项、不引入 check-template 断言——「触发路径是否都有边」是语义判断，无法机械化；与「避免过度治理」口径一致）。

## 与既有规则的关系（去重）

- 六问 ③ 现行粒度是「定位到具体产物位置」（有无答案）；本项是同文档内**要素间一致性**核对，是 ③ 的补强而非重复。
- `implementation-lifecycle-rules.md` §8「实现偏离文档」：管实现与文档不符的处置链；本项管文档内部要素矛盾在设计期的预防，前置互补。
- 图镜像同步校验（CI docs-mirror）：管主稿与镜像的一致；本项管主稿内部业务要素的一致，正交（两者在实证中先后生效，互不覆盖）。
- 状态机单测：保证代码与图一致；本项保证图与业务流程一致——三层各管一段。

## 验证方式（若采纳）

设计评审 / 六问执行时按此口径跑一遍即产出证据（触发词-边对账记录）；不引入 CI 门禁。从属物同步（单测 / 图镜像）由既有机械机制承接。
