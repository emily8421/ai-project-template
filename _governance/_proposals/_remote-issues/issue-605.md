# GitHub Issue #605: TEMPLATE-UPGRADE: 命令失败后的续接留痕不应被「失败即停」阻断

> Source URL: https://github.com/emily8421/ai-project-template/issues/605
> State: CLOSED
> Closed: 2026-12-01（吸收范围：v1.82.1 PR #607 (squash d32533f)；详见 issue 关闭评论）
> Labels: proposal, from:gmbl_project
> Author: emily8421
> Created: 2026-12-01T03:43:38Z
> Updated: 2026-12-01T04:12:07Z
> Mirrored at: 2026-12-01T13:30:00Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE-v1.82.0 命令失败后的续接留痕不应被「失败即停」阻断

> 来源：gmbl_project（emily8421/gmbl_project）派生项目回流
> 状态：待提交模板仓评估；基线版本 v1.82.0，目标版本由模板维护者裁决

## 1. 动机

`ai/session-rules.md` §3.3 第 4 条和 `ai/rules-core.md` §4 要求命令失败后立即停止、汇报，不连续重试或继续后续步骤；同一规则体系又要求长任务在失败或收尾时维护 `.ai/session-handoff.md`。两者未区分「继续执行原任务」与「安全记录失败现场」：AI 容易把写续接文件也视为禁止的后续步骤，导致失败之后最需要的可恢复状态反而无法落盘。用户反馈同类情况在多个 Codex CLI 项目中多次出现；跨项目频率为用户报告，尚未逐仓核验。

### 1.1 与既有规则的关系（去重）

- `ai/session-rules.md` §3.3 第 4 条：在现有「失败即停」句内区分停止任务执行与允许收尾留痕，不新增平行的重试机制，也不放宽 push、PR、安装依赖等确认门禁。
- 同文件 §3.3 第 7 条、§4 / §5：已规定续接与写入授权；本提案仅解决发生失败时二者的执行优先级，不重复定义续接字段或另建文件。
- `ai/rules-core.md` §4 与根 `AGENTS.md` Checkpoint 摘要：同步一句最小例外或引用权威条款，避免入口仍将安全留痕解释成违例；先合并既有规则，不增新规则章节。
- 与本仓 API 拒绝续接候选提案不同：彼案处理模型 API 拒绝的错误元数据与隐私边界；本案处理任意命令失败后「停止执行」与「允许安全收尾」的优先级，两者互补。

## 2. 本项目可核实实例（非通用规则正文）

2026-12-01，本仓在分支 `chore/sync-template-v1.82.0` 已完成 bootstrap 提交 `b89007d`、同步提交 `7d55560`，`check-derived-sync.ps1 HEAD` 验证 17 个模板文件合规，尚未推送同步分支或创建 PR。AI 准备把这些状态写到 Git 忽略的 `.ai/session-handoff.md`：

1. 第一次通过 PowerShell 调用 `apply_patch.bat`，补丁参数被拒绝，报 `Invalid patch: The last line of the patch must be '*** End Patch'`；AI 根据「失败即停」停止，未写续接。
2. 用户确认继续后，去掉补丁末尾换行仍报同一错误；再次停止并留下过期续接。
3. 用户明确要求写入续接点，改从标准输入传给 `apply_patch.bat`，报 `--codex-run-as-apply-patch requires a UTF-8 PATCH argument`；AI 第三次停止，未记录到文件。

已验证的是三次工具调用均非零退出、续接文件仍保持旧日期与旧分支快照、同步分支未推送；`apply_patch.bat` 包装器与多行参数 / 标准输入不匹配是排查线索，不应仅凭错误文案断定唯一根因。正常任务的风险步骤应继续停止；失败不应阻止安全诊断、一次不同方式的续接落盘与用户可复制的摘要。

## 3. 拟改与边界

- 在 `ai/session-rules.md` §3.3 第 4 条末尾补充：失败立即停止原任务及其后续状态变更，先汇报；**允许在已授权的本地、已知路径内做必要的只读定位，并以一次不同且安全的写入方式维护本地续接 / 错误观察记录**。这属于收尾，不构成对失败命令的自动重试或放行原任务。不得以此触发 push、PR、删除、依赖安装、未授权覆盖等操作。
- 本地记录失败时，只对定位出的接口差异允许一次有界替代（例如改用适合宿主 Shell 的补丁调用方式）；替代也失败则停止写入，在答复中给出可复制的最小续接摘要，明确标记「未落盘」，等待用户裁决；不循环重试，不把暂时失败伪装为完成。
- 在 `ai/rules-core.md` §4 及根 `AGENTS.md` 的摘要中引用该边界，收敛原有「命令失败即停」措辞，避免入口压过 §3.3 的例外。仅改已有条款，避免叠加新门禁。

## 4. 版本影响与影响面

- 建议由维护者按行为规则变化判为下一 MINOR（或认定为现有续接义务澄清时采用 PATCH），不预先指定具体发版号。
- 适用所有模板派生项目及 Codex CLI / 其他 Shell 会话；仅允许在失败后完成安全留痕，不改变正常同步、提交、远端操作的授权粒度。
- 不改同步机制、`template-sync.json`、项目业务文件；用户可在失败后的下一会话从 Git 事实与最小续接摘要恢复。

## 5. 验证方式

1. 模拟构建 / 网络 / 权限失败：AI 停止原任务、不自动重试、不推进 push / PR；本地可写时仍更新续接文件并标注失败原因。
2. 模拟补丁工具参数不兼容：先报告，再进行一次不同机制的安全写入；若仍失败，在答复中标明未落盘并给出可复制摘要，不声称「续接完成」。
3. 校验入口 `AGENTS.md`、`ai/rules-core.md` §4、`ai/session-rules.md` §3.3 / §4 语义一致；使用模板已有自检，不增加跨平台新强制门禁。

## 6. 待模板维护者裁决

- 如何表述「允许一次安全替代」以避免 AI 误读成原失败命令的连续重试；入口摘要是复述最小边界还是只保留指向 §3.3 的引用。
- 是否将 Windows `apply_patch.bat` 参数 / stdin 兼容问题另报 Codex CLI 工具缺陷；本提案不依赖工具缺陷修复即可成立。
