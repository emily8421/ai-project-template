# GitHub Issue #657: TEMPLATE-UPGRADE：Windows/Codex 多行内容写入通道——命令行参数传参复发补强

> Source URL: https://github.com/emily8421/ai-project-template/issues/657
> State: CLOSED（2026-12-09 关闭附锚点：PR #660 squash `bb8c3e6`（v1.86.3，Batch C）；吸收范围见 `_governance/_archive/proposals/README.md` 索引表）
> Labels: proposal, from:tplmate
> Author: emily8421
> Created: 2026-12-09T04:50:13Z
> Updated: 2026-12-09T04:50:13Z
> Mirrored at: 2026-12-09 13:21（本地镜像，GitHub issue 为评论与关闭状态权威源）
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：Windows/Codex 多行内容写入通道——命令行参数传参复发补强

> 来源：tplmate（emily8421/tplmate）派生项目回流
> 提出日期：2026-12-09
> 状态：待维护者评审（本 issue 即提案正文）；模板改动合并并下行同步后本提案移入 `_governance/_archive/proposals/`
> 涉及模板文件（拟改）：`ai/rules-core.md` §4「工具补丁 / 多行文本传参失败分流」；`template-docs/ai-cli-setup.md` §6「常见症状速查」对应行；可选：`AGENTS.md` Checkpoint 节拍一段
> Release impact：patch（AI 建议，待维护者确认）
> Release strategy：同主题维护窗口聚合；可与 Windows / CLI 相关维护窗口一并发布

## 1. 动机（去项目化）

1. 同类失败已多次出现：2026-11-07 母仓 pitfall（`.bat` wrapper `%*` 转发失真 → 直调原生入口成功）；2026-11-09 v1.77.3 新增 `template-docs/ai-cli-setup.md` §6 症状速查表「End Patch 类报错」行；2026-12-02 issue #629 → v1.83.7 新增 `ai/rules-core.md` §4「工具补丁 / 多行文本传参失败分流」。
2. 2026-12-09 在 Windows + PowerShell 5.1 + Codex CLI 环境中再次复发。本次会话在包装器 / 管道失败后，改直调原生入口并以最小 ASCII 补丁验证成功；再扩大到完整多行脚本时仍报 `Invalid patch: The last line of the patch must be '*** End Patch'`。
3. 本次补上了模板此前明确「未定位」的字节级证据：
   - PowerShell 5.1 在原生参数边界会剥离内嵌双引号：39 字符测试串到工具侧为 37 字符，双引号数量为 0；`""` 双写可保留。
   - 单个参数约 40,413 字符时报 Win32「文件名或扩展名太长」，即 Windows 命令行存在约 32K 量级硬上限（精确阈值未二分）。
4. 由此确认现有规则的具体缺口：**「先以最小补丁验证参数传递」只在最小补丁与实际内容风险特征一致时有效**。最小 ASCII 补丁通过，不能推出含双引号、多行或接近长度上限的内容也能通过。
5. 本质判断：这是 Windows 命令行作为多行 / 结构化文本传输通道的固有限制，不是 tplmate 业务问题，也不是已证实的 Codex 全局缺陷。模板文字只能作为护栏；真正防复发需要把「写前选写入通道」变成默认做法，并提供可复制的安全写入配方。

## 1.1 与既有规则的关系（去重）

- **`ai/rules-core.md` §4「工具补丁 / 多行文本传参失败分流」**（现行 v1.86.0，已存在）：管「失败后停止、保留证据、换原生入口、最小补丁验证」。**互补不重复**——本提案补「写前先选写入通道」与「最小补丁验证必须匹配内容风险特征」。
- **`template-docs/ai-cli-setup.md` §6 症状速查表「End Patch 类报错」行**（v1.77.3 起）：管「症状 → 可核验证据 → 安全处置」。**同一位置的细化**——补 PowerShell 5.1 引号剥离与约 32K 上限的具体证据，并把「小补丁验证后扩大」改为「含风险特征时改用文件写入 / 文件或 stdin 入口」。
- **issue #629 / v1.83.7 / v1.77.3**（已关闭 / 已发布）：前序修复。**指向 / 复发补强**——不重开旧提案，不重复其结论；本提案的新输入是本次实测的字节级机制与「最小补丁假通过」边界。
- **`ai/rules-core.md` §4 沙箱 / 权限 / 跨 Shell 条目**：**对象不同**——本提案不涉及 sandbox、权限或路径通配。
- **`AGENTS.md` Checkpoint 节拍（可选补强）**：**指向**——只加一行指针，不复制规则正文。

**本提案不重复它们**：现有规则已覆盖「失败后怎么办」；缺的是「写前怎么选通道」与「最小补丁验证的有效性边界」。差异化即这两点 + 可复制安全写入配方。

## 2. 拟改（去项目化）

1. `ai/rules-core.md` §4：在既有条目开头补「写多行 / 含内嵌双引号 / 大段文本前先选写入通道」；在「最小补丁验证」后补「验证补丁必须与待写内容的风险特征一致；含内嵌双引号、多行或接近命令行长度上限时，最小 ASCII 补丁不构成参数验证；此类内容改用文件写入或文件 / stdin 入口」。
2. `template-docs/ai-cli-setup.md` §6：在对应行补可核验证据（PowerShell 5.1 剥离内嵌双引号；Windows 命令行约 32K 上限）与安全处置（多行 / 含引号 / 超长内容改用直接文件写入 UTF-8 无 BOM，或工具支持的文件 / stdin 入口；只有小型纯 ASCII 补丁才继续走原生补丁入口）。
3. 可选（待维护者裁决）：`AGENTS.md` Checkpoint 节拍增加一行指针「写多行 / 带引号文件前先选写入通道（见 `ai/rules-core.md` §4）」；只做指针，不复制正文。

具体 old→new 见 `TEMPLATE-UPGRADE-windows-multiline-write-path-patch.md`。

## 3. 版本与影响

- 建议版本：PATCH。理由：既有规则 / 症状表的判断口径补强；不新增机制、不改同步清单结构、不要求派生项目迁移、不改变默认行为。
- 下行影响：`ai/rules-core.md` 与 `template-docs/ai-cli-setup.md` 均在同步清单 → 派生项目随下次同步获得；`AGENTS.md` 若采纳同样随同步。
- 成本：两处文本 + 可选一行指针；无脚本、无 schema、无迁移。
- 边界：模板文字是护栏，不是保证；真正防复发靠写入通道选择。本提案不承诺「改完就不会再报错」。

### 3.1 验证方式

1. `scripts/check-template.sh --summary` + markdown clean + `git diff --check` 通过。
2. 人工核对 old→new 不改变既有条文语义、不与既有条目重复。
3. 可选：在临时目录用 PowerShell 5.1 / PowerShell 7 各跑一组「小型 ASCII / 含双引号多行 / 接近 32K」写入对照，记录 argv 保真度与退出码；测试不得改动仓库正式文件。
4. 下行同步后，派生项目能读到新条文与配方；不需要改 `template-sync.json`。

## 4. 影响面与适用性

- 适用：在 Windows 上使用 Codex CLI / PowerShell 或其他 CLI 的派生项目；写入多行、含引号或大段文本时。
- 不适用：纯 POSIX shell 且无命令行长度 / 引号问题的场景；但仍可受益于「写前选通道」原则。
- 不涉及：Codex CLI 内部实现修复、`.bat` wrapper 的具体实现、派生项目业务文件。

## 5. 待维护者裁决

1. 是否采纳可选的 `AGENTS.md` 一行指针（在「更少更硬」与发现面之间取舍）。
2. Release strategy：单独 PATCH，还是与下一次 Windows / CLI 维护窗口聚合。
3. 是否需要在症状表新增独立一行（PowerShell 5.1 引号剥离 / 32K 上限），还是在既有 End Patch 行内补证据（本提案倾向后者，避免表膨胀）。
4. 本提案已按 `submit-proposal` 提交远端 issue；维护者 triage 后落地。
