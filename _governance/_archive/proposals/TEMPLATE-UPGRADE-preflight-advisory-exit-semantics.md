# TEMPLATE-UPGRADE：预检 advisory 退出码语义与未跟踪路径分类（#661 §3.4 残余重开）

> 来源：模板维护者（依据 `_governance/ai-records/mechanism-audits/2026-12-10-codex-cli-confirmation-friction.md` 现象 5 / 原因 4 立案）
> 状态：已落地归档（2026-12-10 随 v1.86.9 / PR #676 squash `c7b2c65` 实施；PATCH 终判；实施裁定：fetch 级相交判定留调用方，脚本仅本地 ref best-effort 如实标注）
> 目标版本：待确认
> Release impact：patch（AI 建议，待维护者确认；若维护者认定「默认退出行为变化」需 MINOR，以维护者终判为准）
> Release strategy：单独发布

## 1. 动机（去项目化）

`scripts/check-github-context.ps1` 在 #661 Batch 2（v1.86.5，PR #663）已实现 blockers / advisories 双列表与分组输出，但退出条件仍是任一告警非空即 `exit 2`（脚本约 L160）。后果：

- 已知、可解释、与远端操作无冲突的未跟踪路径（如仓内已登记的维护 worktree 目录、本地配置备份）与真实风险同权重，硬阻断下游动作。2026-12-10 实例：仅 `.ai/registry-worktrees/` 与一个 `.claude/` 备份即触发 `?? .ai/` 告警并 exit 2，阻断 `git pull --ff-only`，多消耗一轮解释与确认。
- 现有告警文本只报「有未提交改动」，不区分：①跟踪文件变更 ②未跟踪路径 ③未跟踪路径是否与目标操作（如 pull 目标文件）相交——调用方无法从输出判断风险等级。

#661 §3.4 原案即含「脏工作区降为 advisory、默认 exit 0、显式 `-RequireClean` 时升级阻断」；Batch 2 实施时保守保留退出语义不变。本提案重开该残余部分，引用 #661 为基线，属修订而非新议题。

## 1.1 与既有规则的关系（去重）

- **#661 §3.4 预检判定分级**（`_governance/_archive/proposals/`，已关闭）：原案来源。**合并入**——本提案吸收其未实施部分（advisory exit 0 / `-RequireClean`），并在其基础上增加未跟踪路径分类输出。
- **失败即停**（`ai/session-rules.md` §3.3 第 4 条，现行）：命令失败、告警待裁决时先停。**互补不重复**——本提案只调整 advisory 的退出码语义与输出分类，阻断项（身份不符、gh 缺失、认证失败）语义不变；告警仍须如实带出并逐项定级，不豁免人工裁决。
- **成功退出但伴随辅助能力警告的分流**（`ai/rules-core.md` §4，现行）：按警告影响逐项定级 pass / fail / not-checked。**互补不重复**——规则层管 AI 如何解读告警，本提案管脚本如何呈现风险分级，呈现更准则解读成本更低。
- **Codex CLI 确认与中断摩擦复盘**（`_governance/ai-records/mechanism-audits/2026-12-10-codex-cli-confirmation-friction.md`，未提交）：事实来源。**指向**——其「后续：局部脚本评估」条目即本提案；报告明确「仅建议评估，不在报告中直接改门禁」，本提案即该评估的立案载体。

**本提案不重复它们**：现有规则不规定脚本退出码；#661 已关闭且 Batch 2 未含退出码改动。差异化：把 advisory 从「与阻断同权重」改为「默认 WARN + exit 0、显式要求干净工作区时升级」，并让输出可区分未跟踪路径的风险类型。

## 2. 拟改

`scripts/check-github-context.ps1`（同步覆盖件，改动走模板仓 PR，本提案只给判定原则）：

1. **退出码语义**：`$advisories` 非空且 `$blockers` 为空时默认 `exit 0`，WARN 输出原样保留；新增 `-RequireClean` 类显式开关，调用方要求干净工作区时将未提交改动升级为阻断。`$blockers` 非空仍 `exit 2`。
2. **未跟踪路径分类**：工作区告警拆分输出——跟踪文件变更（M/D/R）；未跟踪路径（??）单列；具备条件时标注未跟踪路径与目标操作是否相交（如 pull 场景 `git diff --name-only HEAD..origin/main` 与未跟踪路径求交；该判定依赖 fetch，脚本须注明联网依赖，fetch 失败时该项标 not-checked，不虚标）。
3. **隔离 worktree 识别**：对 `git worktree list` 中位于仓内已知临时目录（如 `.ai/registry-worktrees/`）的 worktree，输出「已登记隔离 worktree」提示而非一般脏区告警。识别以 `git worktree list` 实查为准，不读取 gitignored 的续接文件。
4. **边界保持**：本脚本「只报不修」职责不变；输出仍分组打印，避免已知可解释项掩盖身份 / 认证问题。

## 3. 版本影响

- AI 建议 patch：自检增强与脚本参数增强，不改阻断项语义；advisory 默认退出码变化属「兼容性脚本行为澄清」范畴。若维护者认为默认退出行为变化影响下游调用方预期，可升 MINOR，以维护者终判为准。
- 脚本属同步覆盖件，改动随下版本下行。

## 4. 影响面

- `scripts/check-github-context.ps1` 单文件；调用方为 AI 会话预检流程与 `git-guide.md` §1.1 文档说明（如引用退出码，需随 PR 同步核对文档表述）。
- 下游动作（pull / push / PR 前预检）在「仅 advisory」场景不再被硬阻断，但仍可见 WARN 并须人工裁决。

## 5. 验证方式

1. 三场景构造与退出码核对（沿用 #661 验证方式第 3 条并扩展）：①真实未跟踪冲突路径 ②身份异常 / gh 认证失败 ③仅已登记隔离 worktree + 本地备份——预期分别为 advisory WARN、blocking exit 2、advisory WARN（分类输出可见）。
2. `-RequireClean` 开关下场景③应升级为阻断（exit 2）。
3. fetch 不可用（沙箱 / 离线）时相交判定输出 not-checked，不虚标。
4. `git-guide.md` §1.1 / `template-docs/profiles/remote-ci-sop-profile.md` 引用退出码的表述随 PR 核对更新。
