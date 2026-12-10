# TEMPLATE-UPGRADE：registry 回写输入确认改为「先查后呈报」（prompt 19 第 0 步微调）

> 来源：模板维护者（依据 `_governance/ai-records/mechanism-audits/2026-12-10-codex-cli-confirmation-friction.md` 现象 1 立案）
> 状态：已落地归档（2026-12-10 随 v1.86.8 / PR #675 squash `e5cb5b4` 实施；措辞按提案 §2 示意文本拍板）
> 目标版本：待确认
> Release impact：patch（AI 建议，待维护者确认）
> Release strategy：单独发布

## 1. 动机（去项目化）

`ai/prompts/maintainers/19-registry-writeback.md` 第 0 步当前要求「向用户确认两个输入：目标仓名与目标版本……缺一或对不上先停下问，不猜」。该约束的意图是防止 AI 猜测项目归属，但把「可只读定位的输入」也一并交给用户填写：

- 目标仓名已在对账工具输出或用户点单语句中明确时，仍要求用户复述。
- 目标版本可通过只读定位获得（该仓 `TEMPLATE-BASE.md` 的 `Current synced template version`、registry `Project` 列与 Aliases 对照），无需用户记忆或翻查。

2026-12-10 首次使用 prompt 19 的实例中，AI 先要求用户提供目标版本，用户追问「不能自己查询吗？」后才通过本地资料查得——产生一次可避免的问答往返，且与 `ai/rules-core.md` §4「先定位后读取」的通用纪律相抵触。规则源冲突下 AI 只能按更保守的 prompt 文本执行，单靠执行习惯无法消除该往返。

## 1.1 与既有规则的关系（去重）

- **prompt 19 第 0 步**（`ai/prompts/maintainers/19-registry-writeback.md`，现行）：本提案即修其文字，不新增入口。**合并入**——直接改写第 0 步。
- **先定位后读取**（`ai/rules-core.md` §4，现行）：通用搜索与读取纪律。**互补不重复**——那是通用层要求，本提案把 prompt 19 内的步骤对齐到该纪律。
- **确认粒度治理**（#661，已关闭，PR #662 落地 v1.86.4）：阶段授权卡与确认分层总则。**互补不重复**——本提案只动 prompt 19 的输入发现步骤，不改确认层级。
- **Codex CLI 确认与中断摩擦复盘**（`_governance/ai-records/mechanism-audits/2026-12-10-codex-cli-confirmation-friction.md`，未提交）：事实来源。**指向**——本提案吸收其「后续：局部脚本评估」以外的现象 1 结论。

**本提案不重复它们**：现有规则只说「先定位」却没有修正 prompt 19 里与之冲突的具体步骤文本。差异化：把「先停下问」改为「先只读定位、查得后呈报确认；查不到或对不上才问」，保留不猜的红线。

## 2. 拟改

`ai/prompts/maintainers/19-registry-writeback.md` 第 0 步，建议由：

```text
向用户确认两个输入：目标仓名（registry `Project` 列，含 Aliases 对照）与目标版本（应等于该仓 `TEMPLATE-BASE.md` 的 `Current synced template version`）。缺一或对不上先停下问，不猜。
```

改为（示意，措辞以实施 PR 为准）：

```text
输入发现先只读、后确认：目标仓名与目标版本优先由 AI 只读定位（registry `Project` 列与 Aliases 对照、该仓 `TEMPLATE-BASE.md` 的 `Current synced template version`），查得后向用户呈报结果与来源，一次确认；查不到、对不上或有歧义时才停下问。不得在未定位时猜测项目归属或版本。
```

## 3. 版本影响

- AI 建议 patch（prompt 小修、不改入口结构、不改判据与红线）。
- 该 prompt 属同步清单文件（v1.86.6 随 files_all 下行），改动随下版本下行到派生仓。

## 4. 影响面

- 仅 prompt 19 文本；不涉及脚本、registry 行结构、A13 门禁或同步机制。
- 派生仓派生维护者下次补登时行为变化：少一次输入问答，多一次「呈报 + 确认」。

## 5. 验证方式

1. 下次 registry 补登任务复测：AI 先只读定位并呈报来源，用户一次确认即定输入；目标仓名有歧义时仍停下问。
2. 人工核对改后文本与 `ai/rules-core.md` §4「先定位后读取」无冲突表述。
