# TEMPLATE-UPGRADE: 领域层生命周期骨架与多领域管理连接件

> 来源：模板维护者
> 状态：已落地（v1.88.4，PR #728 squash `54823b1`，CI PASS 15s；2026-12-28 维护者拍板 P1-P4 全按 AI 建议；S1-S6 全部实施，见文末处理记录）
> 目标版本：待确认（AI 建议 PATCH）
> Release impact：patch（AI 建议，待维护者确认）——纯文档编辑（新增章节 / 台账表 / 路由行 / 状态订正），不改默认行为、不要求迁移、不加自检断言
> Release strategy：单独发布

## 1. 动机（去项目化）

三层领域模板机制（母模板 → 领域模板 → 领域派生项目）的核心语义已由 `TEMPLATE-UPGRADE-domain-layout.md`（已归档，v1.75.0 落地，C-001~C-005 维护者裁决）定型：一仓一领域、根级 `domain/` 保留名、L1 零迁移。2026-12-28 维护者评估确认：**骨架部件已齐，缺 5 个连接件**——

1. 生命周期主线没有一页图：孵化 → 判定 → 建仓 → 同步 → 回流散在 §2 / §4 / §5 / A20 四处，翻文档拼不出全貌。
2. 候选观察台账是散文段：多领域方向（agent / web / app / 工具类）并行积累例证时装不下。
3. 回流分级判据未成文：「领域知识 vs 通用」没有可操作尺子。
4. AI 入口路由无领域挂钩：`ai/index.md` 任务路由表 0 处领域字样，领域仓会话无路由指引（L2 仓 `ai/index.md` 实查同样 0 处）。
5. L2→L3 过渡期下行流程无成文标准：多级同步自动化落地前，每个领域仓都要靠这段流程，但它只有一句「沿用两端流程」。

另有状态滞后：`domain-templates.md` §0 / §8 仍标 Batch 2「待办」，而 agent-system-template 已实仓运行（2026-07 建仓、2026-09-10 完成 v1.75.0 布局迁移、`--domain-template` 同步至母仓 v1.86.10，registry 实查）。

本提案只补文档连接件与状态订正；不改任何目录结构、同步机制、清单与断言。

## 1.1 与既有规则的关系（去重）

- **TEMPLATE-UPGRADE-domain-layout.md**（`_governance/_archive/proposals/`，已落地 v1.75.0）：三层布局与多领域扩展语义的裁决源头。**互补不重复**——本提案全部内容在其 C-001~C-005 裁决框架内补连接件，不重开任何裁决；S1 生命周期总览是 §5.5「一仓一领域」语义的可视化收拢。
- **TEMPLATE-UPGRADE-domain-template-inheritance.md**（本收件箱，部分落地）：三层继承机制设计源头（Batch 3 多级同步自动化 / Batch 4 profile 自动化未落地）。**互补不重复**——本提案 S5 显式标注自动化仍归该提案；不触其 Batch 口径。
- **domain-templates.md §2 三条件 + 候选观察**（现行）：领域孵化判定标准。**机制相同、对象不同**——S2 只把散文台账结构化并登记新方向空行，不改判定标准、计数规则与「观察登记不构成评估结论」口径。
- **ai/global-rules.md §规则分层原则 / §5 根级命名空间**（现行）：规则四层（通用 / 基线 / 种子 / 领域专属）与 `domain/` 保留名。**指向**——S4 路由行只是指向既有分层定义的入口挂钩，不双写定义。
- **template-docs/scenario-guides.md A2 / A20**（现行）：建仓场景路由与 L1→L2 操作步骤。**互补不重复**——S5 在 domain-templates.md §4.1 补 L2→L3 过渡期操作细节；A2 路由行、A20 步骤不动。
- **收件箱存量 4 提案**（companion-console / domain-template-inheritance / governance-decoupling / governance-handbook）：**对象不同**——主题、拟改文件与本提案无交集，无冲突无依赖。

**本提案不重复它们**：空白 = 生命周期主线可视化、观察台账结构化、回流分级操作判据、领域入口路由挂钩、L2→L3 过渡期成文流程。差异化：全部是既有裁决框架内的文档连接件，零机制变更。

## 2. 拟改

| # | 文件 | 变更 | 拍板 |
|---|---|---|---|
| S1 | `template-docs/profiles/domain-templates.md` | 新增「领域层生命周期总览」节（状态机一页图 + 每阶段入口 / 出口判据 + 责任文件指针），并含 S7 判分线 | P1 |
| S2 | 同上 §2 | 候选观察散文段 → 台账表：web 类迁入；**新增 App 类 / 工具类空行**（P4 拍板即登记，登记日期 = 实施日） | P4 |
| S3 | 同上 §4 + `template-docs/maintainer/domain-derived-scenarios-template.md` | 回流分级判据成文（touch-set 尺子，见 §3.3） | P1 |
| S4 | `ai/index.md` | 任务路由表 +1 行领域条件路由（advisory，见 §3.4） | P2 |
| S5 | 同 S1 文件 §4.1 | L2→L3 过渡期标准流程成文（见 §3.5） | P1 |
| S6 | 同 S1 文件 §0 / §8 | 状态订正：Batch 2 标已落地（agent-system-template 实证）；其余行维持 | P1 |

### 3.1 S1 生命周期总览（草案）

```text
普通派生（直连 L1，积累实例）
   └─ 同方向预期多项目 → 候选观察登记（§2 台账；例证 = 项目名 + 形态一句话 + 日期）
        └─ 例证 3-5 例 → 正式 TEMPLATE-UPGRADE 提案，过 §2 三条件
             ├─ 不达标 → 维持观察 / 形态 profile 兜底（§5.5 判分）
             └─ 达标 → A20 建 L2（母模板结构 + domain/ + ai/domain-rules.md）
                  └─ L2 演进（自有 VERSION / CHANGELOG / scaffold / 自检）
                       ├─ L3 派生（读 L2 的 domain/scenarios.md 剧本；L3 = L2 结构 + 项目产出）
                       └─ 回流分级（§4 touch-set 判据）
```

判分线（S7 并入）：**形态 profile 先行**（web-fullstack-profile 等随 files_all 下发全部项目，够用不建领域模板）；**领域后置**（§2 三条件达标才建仓）。

### 3.2 S2 候选观察台账表（草案）

| 领域方向 | 状态 | 登记日期 | 例证清单（项目名 + 形态一句话 + 日期） | 计数 |
|---|---|---|---|---|
| Agent 类 | 已建 L2（agent-system-template） | —（先于观察机制） | agent 类系统；L3 实例 my-agent | — |
| Web 类系统 | 观察中 | 2026-09-09（issue #451） | zhiyan-digital-cs-platform（数字客服平台：管理后台 + 客户 H5 双端，2026-09-09）；flowkit / lumen 为代号位，形态待补 | 1 实证 + 2 代号位 |
| App 类（移动端） | 观察中（2026-12-28 拍板登记） | <实施日> | （暂无例证） | 0 |
| 工具类（CLI） | 观察中（2026-12-28 拍板登记） | <实施日> | （暂无例证） | 0 |

计数规则原文保留（例证须「项目名 + 形态一句话 + 登记日期」齐备方计入；观察登记不构成评估结论、不建仓、不改两层主线）。

### 3.3 S3 回流分级判据（touch-set，草案）

- **L3→L2**：领域派生项目的可通用改进先回流所属 L2。分级判据：改动涉及 `template-sync.json` 任一清单（files_all / files_domain / files_ordinary）内文件 → 属母模板通用层，L2 提炼去项目化后经 `submit-proposal` 上浮 L1（头部标来源）；仅涉 `domain/*`、`ai/domain-rules.md`、`domain-template-sync.json` 等 L2 自有件 → L2 自治吸收，不上浮。
- **L2→L1**：同尺子。L2 演进中落在母模板同步清单内的改动 → 上浮 L1 提案。
- 判断依据 = 机器事实源（同步清单）；提案须注明触碰文件清单供 C1 复核。

### 3.4 S4 路由行（草案，插 `ai/index.md` §3 任务路由表）

| 领域路线仓（仓库存在 `ai/domain-rules.md` 或根级 `domain/`） | 在领域模板 / 领域派生项目内执行任务 | 对应通用任务包 + `ai/domain-rules.md`（L2）；或通用任务包 + `domain/scenarios.md` 剧本 + `ai/project-rules.md` 领域实例（L3） |

advisory 定位：普通直连仓不含上述文件，该行不触发；不新增断言。

### 3.5 S5 L2→L3 过渡期标准流程（草案，落 §4.1）

- 前置：L2 仓 `domain-template-sync.json` 为唯一下发清单（机器事实源）；L3 有领域派生 lineage 的 `TEMPLATE-BASE.md`。
- 流程：L3 侧建同步分支 → 按 `domain-template-sync.json` 清单覆盖同步（`domain/` 为覆盖同步区不得直改）→ 校验（`check-derived-sync` 领域分支如适配）→ PR → 运行记录。
- 边界：L1 不直接触碰 L3；L3 不直连 L1；多级自动化落地前本流程即标准做法（自动化评估归 inheritance 提案 Batch 3）。
- 首轮实战：my-agent 试点（P3 拍板：随下次真实需求，不在本提案实施范围）；试点后按实况把本节升级为经验证 SOP。

### 3.6 S6 状态订正（草案）

§0「领域模板层尚在候选 / 演进中」条与 §8 Batch 2 行改为：**已落地**（agent-system-template 实仓：2026-07 建仓、2026-09-10 完成 v1.75.0 根级 `domain/` 迁移、`--domain-template` 同步至母仓 v1.86.10，registry 实查）；Batch 3 / Batch 4 状态行维持；Web 类 L2 建仓（domain-layout Batch D）维持待办。

## 4. 版本影响

PATCH（AI 建议）：全部为同步范围内文档的增补与订正，不改默认行为、不要求迁移、不加断言；`ai/index.md` 路由行是 advisory 文字增量，不构成新下游采用面（对比 minor 判据：无新能力层级 / 新同步结构）。

## 5. 影响面

- `template-docs/profiles/domain-templates.md`（files_all）
- `ai/index.md`（files_all——下次同步到达全部仓，普通仓多一行不触发的 advisory）
- `template-docs/maintainer/domain-derived-scenarios-template.md`（files_domain，仅领域路线）

## 6. 验证方式

- `scripts/check-template.sh` 全量自检（index.md 编辑过一致性断言则随断言核对）+ diff-check + md-clean。
- 下行同步后 L2 实查：路由行与台账表到达；files_domain 仓核对剧本骨架增补。
- 无新增断言；L2→L3 流程节以 my-agent 首轮试点为验证点（另案）。

## 7. 明确不做

- 不在 L1 新建领域目录（C-003 R0+ 已裁决，维持）。
- 不动三层布局、`domain/` 保留名语义、同步清单与 files_domain 组。
- 不做多级同步自动化（维持 inheritance 提案 Batch 3 待评估口径）。
- registry 不加 Domain 列（第 2 个 L2 建仓时随批评估——YAGNI）。
- 不加自检断言（文档约定，避免过度治理口径）。
- my-agent L2→L3 试点不在本提案实施范围（P3：随下次真实需求）。

## 8. 拍板记录（2026-12-28，维护者）

| # | 拍板点 | 结论 |
|---|---|---|
| P1 | 骨架语义不变，补 5 连接件 | ✅ 按建议 |
| P2 | `ai/index.md` 领域路由行 | ✅ 是 |
| P3 | my-agent L2→L3 试点时点 | ✅ 随下次真实需求 |
| P4 | App 类 / 工具类候选观察空行 | ✅ 提案实施时登记 |

## 9. 待确认项

无——P1-P4 已拍板。实施批按规则改造口径读完整规则回退包执行，单批单 PR。

## 处理记录

- 2026-12-28：评估 → 多领域骨架补充 → 维护者拍板 P1-P4 全按 AI 建议 → 提案落盘收件箱 → C1 triage（与远端 #725/#726 同轮，9 节报告交付，本提案排 Batch 2）→ 实施 PR #728 squash `54823b1`（v1.88.4，CI PASS 15s；自检 2183·0）：S1 §2.0 生命周期一页图 / S2 §2 候选观察台账表（Web 迁入 + App·工具类空行登记）/ S3 §4 回流 touch-set 判据 + scenarios template §6 同源判据 / S4 index.md §3 +1 领域条件路由行（P2）/ S5 §4.1 L2→L3 过渡期标准流程 / S6 §0·§8 Batch 2 状态订正。实施中自检拦截 2 项失败（路由行 L2 专属件反引号指针触发「AI 规则索引」断言）→ 改描述性书写 + CHANGELOG 口径注记，检查器零改动。挂账：my-agent L2→L3 试点（P3，随下次真实需求）；registry Domain 列评估（第 2 个 L2 建仓时随批）。2026-12-28 归档（归档移动与索引表登记同批）。
