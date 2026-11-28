# companion-console 图形交互管理台（独立解耦系统）

> 来源：模板维护者（2026-11-28 会话起草；用户点单立案）
> 状态：处理中（2026-11-28 C1 triage 完成：引用核实 7 过 / 校正 1 / 补强 1 均随批订正；用户拍板「立即建仓」+ 触发显式豁免 + 命名 **tplmate**——模板仓侧落地随 v1.79.6：建仓 + registry 登记 + README 指针 + 清单消费者声明；companion 仓 PRD / 一期 MVP 进行中，MVP 落地后归档）
> 目标版本：v1.79.6（模板仓侧 patch）
> Release impact：patch（C1 triage 确认——registry 登记 + 指针 + 清单声明均属可选能力不改默认行为；manifest schema 扩展未触发，per-repo 配置若未来实施届时另评 minor）
> Release strategy：单独发布
> 触发豁免：launcher-menu §6 companion 触发条件（dogfood 高频 + 控制台天花板实证 ≥2 次）由维护者**显式豁免**，理由见 §6 W-001

## 1. 动机（去项目化）

launcher-menu（v1.79.5）以控制台点选解决了「入口发现」，但维护者提出的下一步需求是**图形化人机交互载体**：按钮直接执行、状态一屏聚合、嵌入终端跑 AI CLI、机制台账可视化管理、未来新增机制自动出现在界面。

两个定位判断（本提案的立论基础）：

- **差异化价值在治理资产可视化，不在终端和按钮**。通用工具（Claude Code 桌面版 / VS Code 插件）已良好覆盖「终端 + 命令面板」；自建界面唯一不可替代的价值是把模板仓私有治理资产图形化聚合——MECH / TOOL 表、registry 对账、handoff 行动卡、pitfall / hotspot 阈值状态。这些任何通用工具给不了。
- **跨 CLI 中立只有独立本地应用能达成**。v1.77.1 跨 CLI 友好链（#522/#523/#525）确立不绑定单一 harness（Claude Code / Codex 并用）；编辑器插件绑定单一宿主，浏览器访问的本地 Web 应用是对所有 CLI / 终端 / 编辑器中立的唯一载体。

## 1.1 与既有规则的关系（去重）

- **launcher-menu**（TOOL-LAUNCH-001，v1.79.5 已落地已归档）：菜单清单权威源。**互补不重复**——companion 是 launcher-menu.json 的**纯只读消费者**，清单仍单一权威源；「遥控器（launcher）/ 仪表盘（状态台）/ 图形台（companion）」三层载体分工。其 §6 companion 触发条件由本提案显式豁免（§6 W-001），非提前兑现；该条款原文即预告「另立 companion 看板提案：独立项目、消费 registry / handoff 数据、不入模板同步清单，模板仓只留一行指针」——本提案正是该预告方向的落盘，豁免的仅是触发时点（C1 triage 2026-11-28 实核归档件 §92-94 逐字一致）。
- **status-dashboard 提案**（`_governance/_proposals/TEMPLATE-UPGRADE-status-dashboard.md`，untracked 留档）：五层只读面板设计。**互补不重复**——其 §2.2 五层面板规格直接复用为 companion 状态面板的设计输入；控制台轻量形态的自身触发（12-01 launcher dogfood 复盘点）维持不变，去留见 §7 W-5。
- **治理解耦提案 Phase 3 载体纪律**（`_governance/_proposals/TEMPLATE-UPGRADE-governance-decoupling.md`，Phase 1 已落地 v1.75.6 / Phase 2 R1 审计已执行 2026-11-16 / Phase 3-4 挂账，**提案未归档**——C1 triage 2026-11-28 订正，原稿误标「已入库归档」）：新载体「实证后动」、拆分配量化触发条件。**指向 + 显式豁免**——本提案原则上遵循该纪律，但维护者已显式豁免（豁免理由留痕见 §6 W-001），不构成对纪律本身的修改。
- **TOOL 表 / MECH 表**（`scripts/README.md` §2、`template-docs/capability-packages.md` §4）：机制与工具的静态登记台账。**对象不同**——companion 是运行时图形聚合载体，不是第 16 类机制；不新增 MECH 类别，companion 本身作为独立项目不进模板仓 TOOL 表，落点为 registry 登记行 + 模板仓一行指针。
- **「点选 ≠ 授权」红线**（launcher-menu §2.3 / status-dashboard §2.3 同款）：**移植**——companion 图形台的按钮 / 面板同样只读展示 + 本地直跑，远端与写入操作仍逐项显式授权（§2.4）。
- **跨 CLI 友好链**（v1.77.1，#522/#523/#525）：**互补不重复**——companion 为独立本地应用，对所有 AI CLI 中立，是该链的载体级延续。
- **派生建仓机制**（`scripts/new-project.sh` + registry）：**指向**——companion 仓按普通派生路线建仓（§2.1 W-1），成为 registry 第 12 仓，纳入既有对账 / 同步窗口 / 版本机制，零新增管理方式。

**本提案不重复它们**：现有体系覆盖了清单权威源、控制台形态、触发纪律与登记规则，未覆盖「图形化人机交互载体」本身。差异化：独立解耦的本地图形应用，manifest 驱动、纯只读消费治理资产、按仓差异化渲染。

## 2. 拟改（草案设计，triage 可裁）

### 2.1 定位与建仓

- **独立仓 + 模板派生**（AI 建议，W-1）：经 `new-project.sh` 普通派生路线建仓（非领域模板路线），继承全套治理设施——docs 链路、版本机制（own VERSION）、handoff 续接、pitfall / hotspot 台账、registry 登记与派生同步窗口。理由：companion 本身是需长期维护的软件项目，治理设施继承零成本；不派生则需为其发明独立管理方式，更重且脱离生态。
- 模板仓侧唯一落点：README（或 capability-packages.md）**一行指针** + registry 登记行；不改同步结构（companion 是普通派生仓，正常走同步，非模板仓增量）。

### 2.2 架构三层

| 层 | 归属 | 内容 |
|---|---|---|
| 权威层 | 模板仓（不动） | `launcher-menu.json` / TOOL 表 / MECH 表 / registry / handoff = 唯一事实源；companion 只读消费 |
| 界面层 | companion 仓 | 三面板分阶段（见下） |
| 执行层 | 各仓本机 | 脚本进程直跑（script 类）；组装点单词喂任意 AI CLI（session 类）；二期嵌入终端 |

**三面板分阶段**：

1. **一期 MVP——启动器面板 + 状态面板**：启动器面板消费 launcher-menu.json（script 类按钮直跑、session 类生成点单词）；状态面板复用 status-dashboard §2.2 五层规格（版本 / 账本 / 观察 / 会话 / 工作区）。
2. **二期——终端嵌入**：xterm.js + node-pty 跑任意 AI CLI。实施风险预登记：Windows 编码坑（PowerShell 5.1 无 BOM 事件先例，pitfall 台账在案）。
3. **三期——机制管理面板**：MECH / TOOL / manifest 台账可视化浏览先行；**UI 不直写权威层数据**——清单 / 登记改动仍走模板仓提案 → PR 链（防绕过登记纪律，v1.79.4「登记与改动同批」规则不受侵蚀）。

**技术选型**（AI 建议，W-2）：本地 Web App（本地服务 + 浏览器访问）优先于 Electron 打包——零安装、迭代快、CLI 中立；桌面壳刚需出现再评估 Tauri。VS Code 插件路线排除（绑定单一宿主，违背跨 CLI 中立立论）。

### 2.3 按仓差异化配置

`launcher-menu.json` 的 `scope` 字段（all / maintainer / derived）已具雏形；companion 读各仓 manifest（+ 各仓本地配置文件，格式另行设计）渲染差异化界面。schema 权威在模板仓，扩展 schema 走提案链，companion 跟随消费。

### 2.4 红线（移植 launcher / status-dashboard 同款）

- **按钮 ≠ 授权**：面板显示的候选 / 待办不构成执行授权；远端与写入操作逐项显式确认。
- **UI 不直写权威层**：manifest / registry / 登记表改动只走模板仓提案 → PR 链；companion 本地配置文件（如面板布局偏好）不受限。
- **默认不联网**：对账 / 状态聚合默认本地；联网能力（如 gh 查询）显式开关 + 逐项确认。

## 3. 版本影响

- companion 仓：自建 own version（v0.1.0 起），按其仓内规则独立发版。
- 模板仓：落盘 none；实施 **patch**（registry 登记 + 一行指针 + launcher-menu.json description 补一句 companion 消费者声明；不触同步结构、不动 `ai/` 规则）。若实施时需为 per-repo 配置扩展 manifest schema → 届时单独评估 minor。

## 4. 影响面

- **模板维护者**：图形化一屏管理 12 仓治理资产；新机制按既有登记纪律入 manifest / TOOL 表后**自动出现在界面**（manifest 驱动的免费收益）。
- **派生项目**：零强制采用。未安装 companion 的仓零影响；安装的仓按各自 manifest 渲染。
- **不改**：`ai/` 规则、check-template 硬断言、CI 门禁、发版流程、registry 数据格式（登记行沿用现有列）。

## 5. 验证方式

- companion 仓：按其 own 规则自建测试 / 验收（PRD 会话定）。
- 模板仓侧：全量自检非沙箱直跑 + registry 对账 12 仓 MATCH + CI Template Check；PATCH 豁免 L3 e2e（无骨架 / 规则文件触达）。
- **只读红线验证**：companion 常规操作前后各仓 `git status` 零变化（只读承诺可验证口径，沿 status-dashboard §5）。

## 6. 时机与触发豁免

launcher-menu §6 的 companion 看板触发条件（dogfood 高频 + 控制台形态天花板实证 ≥2 次）原封未动；本提案经维护者**显式豁免**该触发（治理解耦 Phase 3 纪律允许「显式豁免并陈述理由」路径，status-dashboard W-001 先例同款）。

**W-001 决议（2026-11-28 用户拍板）**：豁免理由 = ①跨仓治理资产聚合是通用工具给不了的刚需，图形化需求已明确，无需等待控制台天花板实证；②launcher 落地 11 天 dogfood 样本不足以反映真实频率，与其等低质量证据，不如以维护者显式判断替代。实施排期待 triage 后定。

## 7. 待确认项（triage / 拍板用）

| ID | 待确认项 | AI 建议 | 建议依据 |
|---|---|---|---|
| W-1 | 建仓路线：模板派生 vs 纯独立仓不派生 | **模板派生**（new-project.sh 普通路线，registry 第 12 仓） | 治理设施继承零成本；对账 / 同步窗口 / 版本机制现成；与 11 仓生态一致（用户 2026-11-28 已倾向派生，待 triage 确认细节） |
| W-2 | 技术栈：本地 Web App vs Electron / Tauri | **本地 Web App** | 零安装、CLI 中立、迭代快；桌面壳刚需出现再评估 Tauri；VS Code 插件排除（违跨 CLI 立论） |
| W-3 | 仓命名 | **tplmate**（2026-11-28 拍板）——首轮候选 govboard / mechboard / companion-console 被否：gov 前缀有 government 误读风险（govmate 占用核查实查 4 同名仓、含 AI 政务应用，语义撞车）；改锚定 template 语义——tplmate 与 litmate 同构 mate 家族，且 tpl 前缀 GitHub 极稀（tpldeck 零占用 / tplmate 仅 1 模糊匹配） | litmate 先例：候选名 GitHub 占用核查后再拍板 |
| W-4 | MVP 范围：面板先行 vs 含终端嵌入 | **面板先行，终端二期** | 终端刚需已被 Claude Code / VS Code 覆盖；companion 不可替代价值在治理资产可视化，先兑现差异化 |
| W-5 | status-dashboard 控制台态去留 | **维持其自身触发不变（12-01 复盘点）**，不因本提案立案自动激活或取消 | companion 未就绪期间控制台态仍是可用过渡品；若 companion 一期落地快，12-01 可顺势改判「取消」收敛载体数量 |
| W-6 | 模板仓指针落点：README vs capability-packages.md | **README**（使用者视角一行指针） | capability-packages.md 是机制台账，companion 非第 16 类机制；README 是入口层 |
