# GitHub Issue #629: TEMPLATE-UPGRADE：Codex CLI 在 PowerShell 下的多行补丁参数失败分流

> Source URL: https://github.com/emily8421/ai-project-template/issues/629
> State: CLOSED
> Labels: proposal, from:LumiOne-Framework
> Closed: 2026-12-02（吸收范围：v1.83.7 PR #631 (squash b877d4a)；详见 issue 关闭评论）
> Author: emily8421
> Created: 2026-12-02T02:07:01Z
> Updated: 2026-12-02T02:07:01Z
> Mirrored at: 2026-12-02T04:58:11Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

> 来源：LumiOne-Framework（emily8421/LumiOne-Framework）派生项目回流
>
> 状态：草案，待模板维护者评审；提出日期：2026-12-02
> Release impact：none（仅起草提案）；若实施，建议 patch，待维护者确认
> Release strategy：同主题维护窗口聚合；不与 Git 续接警告混合修复

# TEMPLATE-UPGRADE：Codex CLI 在 PowerShell 下的多行补丁参数失败分流

## 1. 问题现象与本次验证

在 Windows PowerShell 的 Codex CLI 会话中，用户反馈 `apply_patch` 写入失败反复出现。本次起草文档时，首次以 here-string 管道传给 `apply_patch`，报 `--codex-run-as-apply-patch requires a UTF-8 PATCH argument`；改为 here-string 字符串参数后报 `Invalid patch: The last line of the patch must be '*** End Patch'`。缩减为只有一个标题的最小补丁，仍报相同结束行错误。两次失败均未写入目标文件。

随后只读检查发现当前环境中 `apply_patch` 解析到 `.bat` 包装器，包装器以 `%*` 将参数传给 Codex 的可执行文件。PowerShell 中构造的最小补丁字符串本身以 `*** End Patch` 结尾；改由包装器指向的可执行文件直接调用同一 apply-patch 入口并传入多行字符串，最小补丁成功新增文件，退出码为 0。再用同一入口补全本提案及另一份提案。该对照说明**当前调用路径**存在参数传递差异；不能仅据此断言所有 Codex CLI 版本均有同一缺陷，也不能把 UTF-8 与结束行报错直接定性为两个独立根因。

## 2. 初步分析

- 可观察事实：最小补丁文本在 PowerShell 变量内结束行正确；调用 `.bat` 包装器失败；直接调用其指向的 apply-patch 入口成功。
- 待验证推断：Windows 批处理 `%*` 转发或 PowerShell 对批处理的参数处理，可能改变多行文本或 Unicode 的传递形式。尚未定位实际被转发的原始参数字节，也未对不同 PowerShell、Codex CLI 版本交叉验证。
- 此为工具调用 / 平台适配问题，与 Git 用户级忽略文件权限警告独立。重复撞失败并一次次改写项目规则，不是合适的止损方式。

## 3. 拟改（供评审）

1. 在模板既有 `ai/rules-core.md` §4 的失败分流附近，增加简短跨 Shell 提醒：出现补丁参数编码或结束行错误时，先停止并保留**命令形态、目标路径、退出码和最小错误片段**，不得把写入失败误报为“文档已落盘”，也不得在同一 checkpoint 连续重试。
2. 在维护者可复用的工具运行说明中，建议以“优先调用环境提供的原生 patch 工具；若仅有批处理包装器，先对最小补丁验证参数传递，再选择经过验证且获授权的等效写入入口”为原则。不要把本机绝对路径、某一版本的二进制位置或临时目录写成通用命令，也不要要求 AI 无条件绕过沙箱。
3. 若在模板仓有合适的现有条目，合并上述说明而非新增一套写入规则；若调查证明为上游 Codex CLI 缺陷，附最小复现向上游反馈。提案不要求在派生项目里改写同步规则。

## 4. 与既有规则的关系（去重）

- `ai/rules-core.md` §4 已规定“命令失败立即停报，不连续重试”，本提案保留此门禁，仅补充如何准确记录、隔离 Windows 批处理补丁传参失败。
- `ai/session-rules.md` §3.1 的 UTF-8 重读说明只针对中文规则**读取**乱码，不等于已经处理多行补丁**写入**参数；无需在续接规则中重复写工具层处理。
- 与 `TEMPLATE-UPGRADE-resume-git-auxiliary-warning.md` 症状、风险和验证方式不同，应拆开评审与实施。

## 5. 影响面与版本建议

本提案仅新增派生仓收件箱文档，`Release impact = none`。若模板只补写入失败诊断说明且不改变默认行为，建议 patch；若需改变工具集成或增加脚本，应由维护者另外评估维护范围、版本级别和上游归属。

## 6. 验证方式与待确认

1. 在隔离临时目录，以 ASCII / 中文各一份最小多行补丁，在目标 PowerShell 与 Codex CLI 版本上分别测试原生 patch 接口、`.bat` 包装器参数及其实际可执行入口，记录退出码、stderr、目标文件是否存在及内容。测试不得改动仓库正式文件。
2. 对比 PowerShell 5.1 与 7（如环境具备），并核实是否为特定包装器、调用方式或版本差异；仅在可复现后决定是否向上游反馈。
3. 验收文档应能区分“失败、未写入”“成功、已核对落盘”，避免从输出编码错误直接推断项目文件损坏；凡涉及非沙箱执行仍须先获授权。

## 7. 处置建议

先把本次经过验证的调用路径保留为个案证据，评审是否值得在既有失败分流中补一条最小诊断说明；模板提案与 Codex CLI 产品缺陷反馈分开处理。本提案尚未提交模板仓或创建远端 issue。
