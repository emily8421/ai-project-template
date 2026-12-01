# TEMPLATE-UPGRADE-status-dashboard 状态台（维护状态一屏只读聚合）

> 来源：模板维护者（2026-11-18 会话起草；承接 launcher-menu W-004 决议「状态台不搭车，另立提案」）
> 状态：已落地（v1.83.1，PR #611 squash `ccbfd2b`，2026-12-01；W-001~W-004 + W-5 全决议见 §7）
> 目标版本：待确认
> Release impact：patch（AI 建议，待维护者确认）
> Release strategy：单独发布（草案先行；实施时机见 §6 / W-001，默认待 dogfood 证据或显式豁免拍板）

## 1. 动机（去项目化）

launcher-menu（v1.79.5）解决了「入口发现」，但「状态感知」仍散在多处：registry 账本（各派生仓同步版本与 MATCH / DRIFT）、handoff 行动卡（推荐下一步）、本地观察记录（pitfall / hotspot 未汇总计数）、VERSION、工作区（stash / worktree）。维护者每次想知道「现在整体处于什么状态」，需要跑对账工具 + 翻 handoff + 数记录文件，跨会话 / 跨人 / 跨 CLI 重复消耗；接手型会话（换机、并行会话、跨 CLI）的恢复成本尤其集中在这一步。

状态台 = 一个只读聚合命令，一屏回答「版本 / 账本 / 观察 / 会话 / 工作区」五层现状。定位类比（承接 launcher-menu）：启动器是遥控器，状态台是仪表盘——并列不重叠。状态台不做决策（行动卡仍是唯一决策入口）、不做编排、不建账本、默认不联网。

## 1.1 与既有规则的关系（去重）

- **TOOL-GOV-001 `check-registry-drift.ps1`**（`scripts/README.md` TOOL 表，Active）：registry ↔ 各仓 TEMPLATE-BASE 逐仓对账。**机制不同、互补不重复**——状态台「账本层」复用其对账结论（或直接调用该工具），不重新实现比对逻辑；对账单一权威源不转移。
- **launcher-menu（TOOL-LAUNCH-001，v1.79.5 已落地已归档）**：入口点选聚合。**对象不同、互补不重复**——W-004 拍板「不搭车，另立提案」即本文件；遥控器 / 仪表盘分工。状态台落地后若要挂为菜单项，是清单单行追加（单一清单源正常用法），与本提案互不依赖。
- **行动卡 Current Action Card**（`.ai/session-handoff.md`，session-rules §5）：快速续接默认决策入口。**层级不同**——状态台只读展示行动卡 `State` 行，不复制「推荐下一步」，不承载决策权、不与行动卡竞争（先例：行动卡本身也不授权执行动作）。
- **pitfall / hotspot SUMMARY §0 计数**（`_governance/ai-records/pitfalls/`、`_governance/ai-records/token-hotspots/`）：观察记录台账与 rollup 阈值口径。**互补不重复**——状态台只读其「未汇总计数」字段做阈值提示，不新增记录格式；SUMMARY 字段若迁移，状态台解析跟随。
- **R1 机制审计 MECH / TOOL 表**（MECH 表 = `template-docs/capability-packages.md` §4，15 类实数；TOOL 表 = `scripts/README.md` §2；triage 补强 2：原引用 MAINTAINERS.md 为失准落点，已订正）：机制与工具的静态登记台账。**对象不同**——状态台是运行时状态聚合，不是第 16 类机制；新增工具按 v1.79.4 固定步入 TOOL 表（登记与改动同批）。
- **governance-decoupling 提案 Phase 3 载体纪律**（`TEMPLATE-UPGRADE-governance-decoupling.md`，Phase 1 已落地 v1.75.6 / Phase 3 载体纪律挂账，**提案未归档**——C1 triage 2026-11-28 订正，原稿误标「已入库归档」）：载体变更「实证后动」，拆分候选配量化触发条件。**互补不重复**——本提案按该纪律分形态：控制台轻量形态（本文件）候选落盘；companion 图形看板（独立项目）维持 launcher-menu §6 触发条件挂账不放松。
- **launcher-menu §6 触发条件**（已归档）：companion 看板立案门槛（dogfood 高频 + 控制台形态天花板实证 ≥2 次）。**指向**——本提案不改变该触发条件；控制台轻量形态可否先行实施属 W-001 拍板范围（见 §6）。
- **rd-data-chain.md §4「无自检门禁、避免过度治理」**（`template-docs/maintainer/rd-data-chain.md`；triage 校正 1：原引用缺 `maintainer/` 层级，已订正）：**指向**——状态台对数据源的校验走 advisory（若需要），不设硬门禁。
- **归档先例 batch-1 状态词典**（`TEMPLATE-UPGRADE-batch-1-proposal-inbox-governance-status-dictionary.md`，已归档）：提案收件箱横切状态词表。**对象不同**——管提案状态词汇统一，不管运行时维护状态聚合。另有归档 batch-4 DB / API 契约状态门（项目专属旧批次），同样对象不同。
- **跨 CLI 友好性链**（v1.77.1，#522/#523/#525）：**互补不重复**——状态台为控制台只读输出，`.ps1` / `.sh` 双实现镜像（launcher 先例），不绑定单一 harness。

**本提案不重复它们**：现有体系回答了「账本在哪、谁对账、决策从哪来、机制有哪些」，未回答「一屏只读聚合现状」。差异化：只读聚合展示 + 复用既有工具结论，零新机制、零写入、默认零联网。

## 2. 拟改（草案设计，triage 可裁）

### 2.1 载体

`scripts/status-dashboard.ps1`（Windows 主）+ `scripts/status-dashboard.sh`（bash 镜像）。`.ps1` 纯 ASCII 源码、中文文案外置（launcher 先例，规避 Windows PowerShell 5.1 无 BOM 编码坑）。数据源全部为既有文件与既有工具输出，不建新数据格式、不建平行账本。

### 2.2 五层只读面板

| 层 | 数据源 | 展示 |
|---|---|---|
| 版本层 | 本仓 `VERSION`；各派生仓 `TEMPLATE-BASE.md` | 本仓版本 + 各派生仓实况继承版本 |
| 账本层 | TOOL-GOV-001 `check-registry-drift.ps1` 调用结论（W-003 决议：复用既有工具，不直读 registry.md 重新比对） | 各仓登记 vs 实况 MATCH / DRIFT 汇总行 |
| 观察层 | 本地 `.ai/pitfalls/`、`.ai/token-hotspots/` 单条记录（gitignore，按 `汇总状态：未汇总` 枚举）+ 两份 SUMMARY §0 起点 / §4.2 阈值口径（triage 补强 1：SUMMARY §0 无实时计数字段，权威计数在本地单条枚举） | 未汇总计数 + 是否达 rollup 阈值（3 份）提示 |
| 会话层 | `.ai/session-handoff.md` | 行动卡 `State` 行 + Updated-at 条数（§6.1 rollup 阈值提示） |
| 工作区层 | `git status --short --branch` / `stash list` / `worktree list` 只读 | 全净 / 脏、stash 数、附加 worktree |

默认本仓视角；跨仓聚合层（账本 / 版本层跨仓部分）+ 观察层（依赖本地 gitignore 单条记录）均定性**模板仓专用不下行**（W-002 决议，依据 = 数据源实查双重证据：registry.md 与派生仓本地路径 + 本地不入库观察记录）。数据源缺失降级显示不报错（launcher 环境前置降级先例）。

### 2.3 红线：只读 + 查看 ≠ 授权

- 不写文件、不修改任何数据源；默认不联网（open issue 数不进默认面板；如需 `--online` 显式只读参数，triage 裁，不随默认实现）。
- 行动卡只读 `State` 行，不复制「推荐下一步」——防仪表盘抢决策权（行动卡决策权归属 session-rules §5 不变）。
- 展示 ≠ 授权：状态台显示的任何「候选 / 待办」不构成执行授权，远端与写入操作仍走逐项显式授权（launcher「点选 ≠ 授权」同款红线）。

### 2.4 登记与清单随动

TOOL 表新增 `TOOL-STATUS-001`（v1.79.4 固定步：登记与改动同批，不留「已上线未登记」中间态）；`scripts/README.md` §1 分组计数随动；`template-sync.json` 不动（W-002 决议：模板仓专用不下行，files_all 无增量）；`launcher-menu.json` 可选 +1 行菜单项（脚本类，scope=maintainer，advisory 天然覆盖）。

### 2.5 形态分层（触发条件衔接）

本提案仅覆盖**控制台轻量形态**。companion 图形看板（独立项目、消费 registry / handoff 数据、不入模板同步清单、模板仓只留一行指针）维持 launcher-menu §6 触发条件不变——状态台落地后若控制台形态天花板实证 ≥2 次，才另案立案。

## 3. 版本影响

落盘 none。实施 **PATCH**（W-004 拍板确认）：可选只读工具、默认行为不变、不要求下游采用（兼容性默认规则）；模板仓专用不触同步结构（W-002 决议），「新增用户入口场景」的 minor 要素不适用。

## 4. 影响面

- **模板维护者**：状态感知一屏直达，免多处翻找；接手型会话恢复提速（与 resume 快速续接读 handoff 的既有流程互补，不替代）。
- **派生项目**：视 W-002 scope 裁定——单仓视角若下行则受益；跨仓聚合层不下行。
- **不改**：`ai/` 规则、行动卡决策权、check-template 硬断言、CI 门禁、发版流程、registry 数据格式。

## 5. 验证方式

- 全量自检非沙箱直跑 + md-clean 触达面 + `git diff --check` + CI Template Check；PATCH 豁免 L3 e2e（无骨架 / 规则文件触达）。
- 冒烟：五层数据源齐备时输出样本面板（母仓视角）；数据源缺失项降级显示。
- **只读红线验证**：运行前后 `git status` 零变化、无新文件产生（只读承诺的可验证口径）。

## 6. 时机：与 launcher-menu §6 触发条件的关系

launcher-menu §6 的 companion 看板触发条件（dogfood 证明高频 + 控制台形态天花板实证 ≥2 次）针对**独立项目载体**，本提案不改变、不提前兑现。控制台轻量形态（本提案）的 dogfood 证据现状：launcher 于 2026-11-17 落地，dogfood 仅开始。故本文件仅为**草案落盘（候选）**，不构成实施授权；实施须单独拍板（W-001：补 dogfood 证据，或显式豁免并陈述理由）。

**W-001 决议（2026-11-18 拍板）**：候选留档，实施不排期——触发 = launcher dogfood 复盘点（约 2026-12-01）凭使用证据再拍板，或维护者显式豁免。

## 7. 待确认项（2026-11-18 已全部拍板）

| ID | 待确认项 | 决议 |
|---|---|---|
| W-001 | 实施时机：dogfood 仅 1 天、§6 触发未满，控制台形态可否先行实施 | **候选留档，实施不排期**（拍板：按 AI 建议）——触发 = launcher dogfood 复盘点（约 2026-12-01）凭使用证据再拍板，或显式豁免 |
| W-002 | scope：模板仓专用 vs 下行（含单仓视角） | **模板仓专用（不下行）**（拍板：按 AI 建议）——数据源实查双重证据 |
| W-003 | 账本层取数：调用 check-registry-drift vs 直读 registry.md | **复用既有工具结论**（拍板：按 AI 建议），状态台只做聚合展示 |
| W-004 | 版本级别 patch vs minor | **patch**（拍板：按 AI 建议） |
| W-5 | 12-01 launcher dogfood 复盘点：launcher 判据①（母仓 + 派生仓各实战 ≥1 次）②（高频免翻文档）**未达成**（两周零实战使用——AI 会话天然走命令路由）、③（advisory 漂移告警 0）**达成**；「凭使用证据」路径不可行 | **显式豁免，随批实施**（拍板：按 AI 建议）——豁免依据 = 状态感知痛点有独立实证（12-01 单日 3+ 次手动五层聚合）+ PATCH 轻量只读 + 与 tplmate 互补（§2.5 分层）；launcher 判据①②未达成不构成反证（对象不同）；launcher 机制维持 Active 留观（tplmate REQ-001 消费方在途），dogfood 未达标结论记入复盘留痕 |
| T-1 | triage 校正 1：rd-data-chain 引用路径缺 `maintainer/` 层级 | **采纳**，随批落盘（§1.1 已订正） |
| T-2 | triage 补强 1：观察层数据源订正（SUMMARY §0 无实时计数，权威计数在本地 gitignore 单条枚举 → 强化模板仓专用判据） | **采纳**，随批落盘（§2.2 观察层行 + W-002 依据） |
| T-3 | triage 补强 2：MECH 表权威落点订正（capability-packages.md §4，非 MAINTAINERS.md） | **采纳**，随批落盘（§1.1 已订正） |
