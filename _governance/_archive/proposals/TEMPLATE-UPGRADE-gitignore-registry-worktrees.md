# TEMPLATE-UPGRADE：`.gitignore` 补 `.ai/registry-worktrees/` 忽略线（源头减量）

> 来源：模板维护者（依据 `_governance/ai-records/mechanism-audits/2026-12-10-codex-cli-confirmation-friction.md` 现象 5 立案）
> 状态：处理中（2026-12-21 triage 复评拍板捞回并扩范围落地，随 chore PR 实施——原延后理由「收益仅为外观降噪」被同族噪音现役事实推翻，详见处理记录）
> 目标版本：none（.gitignore 不下行、不入版本递增）
> Release impact：none（AI 建议，待维护者确认——`.gitignore` 不在下行同步清单，不入版本递增）
> Release strategy：单独发布（微 PR，#642 先例同款）

## 1. 动机（去项目化）

模板仓 `.gitignore` 已忽略 `.ai/` 下的本地观察路径（session-handoff、token-hotspots 及归档、pitfalls 及归档、e2e-reports），但未忽略 `.ai/registry-worktrees/`——registry 回写等维护任务在仓内创建的临时 worktree 目录。该目录未跟踪导致：

- `git status` 在 worktree 存续期间长期显示 `?? .ai/`。
- 预检脚本把该已知状态当一般脏区告警并 exit 2，阻断 `git pull --ff-only` 等下游动作（2026-12-10 实例：当时未跟踪路径仅 `.ai/registry-worktrees/gmbl/`、`.ai/registry-worktrees/tplmate/` 与一个 `.claude/` 备份，`?? .ai/` 完全由前两者造成）。

在 `.gitignore` 补一行即可从源头消除该告警源，改动远小于「worktree 移出主仓」方案（后者有路径管理分散、脱离 `.ai/` 本地观察目录体系、gitignore 不再兜底等代价；`.ai/registry-worktrees/` 由 worktree 机制保证内容不进版本库，忽略线不产生掩蔽风险）。

## 1.1 与既有规则的关系（去重）

- **#642 gitignore 补线微 PR**（已合并）：同机制先例（补 `.ai/token-hotspots-archive/` 忽略线）。**互补不重复**——本提案是另一条路径，动作与验证方式同款。
- **预检 advisory 退出码语义提案**（`TEMPLATE-UPGRADE-preflight-advisory-exit-semantics.md`，已落地 v1.86.9）：**互补不重复**——该提案管脚本如何分级呈现与退出，本提案管减少告警来源；两者独立成立，本提案落地后脚本分类输出仍对其他未跟踪路径有效。
- **global-rules §5「.ai/ 内部白名单」**（`ai/global-rules.md`，已启用）：管「别往 `.ai/` 根堆文件」（运行日志进 `e2e-reports/` 或 `.tmp/`）。**指向**——纪律是源头规范，本提案是已产生噪音的兜底忽略；两者不互替（存量日志清理仍按纪律执行）。
- **Codex CLI 确认与中断摩擦复盘**（`_governance/ai-records/mechanism-audits/2026-12-10-codex-cli-confirmation-friction.md`，未提交）：事实来源。**指向**——其「后续：局部脚本评估」中「优先考虑把临时 worktree 放在主仓之外的已授权可写位置」的本仓低价替代方案。

**本提案不重复它们**：现有 `.gitignore` 覆盖了其余本地观察路径，唯独缺 worktree 目录；报告提出的「外置仓外」方案改动大且收益相同。差异化：一行忽略线消除该具体告警源。

## 2. 拟改（2026-12-21 复评扩范围）

`.gitignore`「本地会话 / 临时续接记录」区块追加 4 行：

```text
.ai/registry-worktrees/
.ai/*.bak-*
.claude/settings.local.json
.claude/*.bak-*
```

- 原主线 `registry-worktrees/` 行保留（仓内 worktree 已清、目录残留为空，防未来复发）。
- 扩范围两行 `*.bak-*` 窄规则：2026-12-21 `git check-ignore` 实查确认 `?? .ai/` 与 `?? .claude/` 的真实成因恰为两个备份文件（handoff rollup 术前 `.bak` 与 settings 本地配置 `.bak`），原提案「备份形态窄规则」候选转正选；`.ai/*.log` 已被本文件既有全局 `*.log` 行覆盖，不重复添加。
- `.claude/settings.local.json` 行：Claude Code 官方本地私有配置（本机现由用户全局 ignore 文件覆盖，入仓忽略线消除跨机依赖）；窄规则不忽略整个 `.claude/`，保留未来可提交配置（如 `.claude/settings.json`）空间。

## 3. 版本影响

- AI 建议 none：`.gitignore` 不纳入下行同步清单（各派生项目自行维护，见 `ai/session-rules.md` §4.1 同款口径），不入版本递增。
- 派生仓如需同款忽略线，随各仓下一次同步轮自行补（不在本提案范围）。

## 4. 影响面

- 模板仓 `.gitignore` 单文件单行；worktree 的创建、登记、清理流程不变（登记责任仍在 `ai/session-rules.md` §8）。

## 5. 验证方式

1. 改后运行 `git status --porcelain`：`?? .ai/` 与 `?? .claude/` 不再出现（备份文件与本地配置均被覆盖）。
2. 未来创建仓内 worktree 时 `git worktree list` 正常列出（忽略线不影响 worktree 机制）。
3. `scripts/check-template.*` 自检 EXIT=0（`.gitignore` 变更不触发同步清单断言）。

## 处理记录

- 2026-12-10：triage 拍板延后（动机场景随当日仓内 worktree 清理消失；v1.86.9 advisory 退出语义落地后剩余收益评估为外观降噪；下次实际创建仓内 worktree 时复评——原头部状态行注记）。
- 2026-12-21：C1 triage 复评拍板「捞回 + 扩范围」（用户点单），同批实施。triage 阶段初判噪音源为 check 日志 + `.bak` + `.claude/`，实施前 `git check-ignore` 精确核实校正：`.ai/*.log` 已被全局 `*.log`（.gitignore :25）覆盖、`settings.local.json` 已被用户全局 ignore 文件覆盖，`?? .ai/` 与 `?? .claude/` 真实成因恰为两个 `.bak-*` 备份文件——与原提案 §2「备份形态窄规则」候选吻合，转正选。实施：`.gitignore` +4 行 + 本提案状态更新（chore PR）；Release impact = none（`.gitignore` 与 `_governance/_proposals/` 均不下行、不入版本递增）。存量 `.ai/` 顶层 check 日志违反 global-rules §5「.ai/ 内部白名单」纪律，但已被 gitignore 兜底，物理清理待用户点单（不阻塞本批）。
