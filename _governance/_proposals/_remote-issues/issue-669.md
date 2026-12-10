# GitHub Issue #669: 收口清单补「生产构建输入变更 → 部署构建冒烟核对」钩子

> Source URL: https://github.com/emily8421/ai-project-template/issues/669
> State: CLOSED（2026-12-10 关闭附锚点：PR #674 squash `f26533a`（v1.86.7——收口清单 §2 +1 行 + implementation-lifecycle-rules §7.1 +1 行）；吸收范围见 `_governance/_archive/proposals/README.md` 索引表）
> Labels: proposal, from:LUMEN_demo_T2.1
> Author: emily8421
> Created: 2026-12-10T05:25:53Z
> Updated: 2026-12-10T05:25:53Z
> Mirrored at: 2026-12-10
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：收口清单补「生产构建输入变更 → 部署构建冒烟核对」钩子

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流（2026-12-10 起草）
> 状态：本地草案，待提交模板仓 issue；采纳落地后随下行同步归档

## 1. 动机

某派生项目前端在构建期以 `?raw` 单源导入仓库根 docs 资产（手册 md + 截图目录），生产 Docker 构建上下文只 COPY 应用目录，docs 资产不在容器内——生产前端镜像构建失败，部署在首建镜像步（T1）阻断。此前本地 dev server / 单测 / 多门本地自检 / CI 全部绿：整条验证面没有一条覆盖「生产构建能否通过」，缺陷静默存活一个版本周期，直到部署实证才暴露。

根因是机制缺口而非单次疏忽：

1. 收口清单（`release-closing-checklist-template.md` §2 按需件表）没有任何一行以「生产构建输入变更」为触发条件——改 Dockerfile / 新增构建期资源引用 / 改依赖打包路径的批次，收口时无核对项可挂；
2. 回写职责表（`ai/implementation-lifecycle-rules.md` §7.1）同样不含部署构建维度；
3. CI 构建冒烟门属成本决策（CI 时长 / Actions 额度），应由各项目自裁——但收口核对链连一个人工钩子都没有，等于该风险只能靠部署当天暴露。

## 2. 拟改

1. **`template-docs/templates/release-closing-checklist-template.md` §2 按需件表**：新增一行——
   触发条件「生产构建输入变更（Dockerfile / 构建脚本 COPY 清单、构建期资源引用（如 `?raw` 静态资产导入）、依赖打包路径）」→ 件「部署构建冒烟核对：跑一次生产镜像构建（或等价生产构建命令）；无容器环境时，逐一核对新增引用是否落在构建上下文 COPY 清单内」→ 锚点「部署文档构建段 / Dockerfile COPY 清单」。
2. **`ai/implementation-lifecycle-rules.md` §7.1 回写职责表**：补一行——触发「生产构建输入变更」→ 必须检查「部署构建冒烟（生产镜像构建通过或 COPY 清单核对记录）」（与既有行同粒度一行；无 CI 门）。

## 3. 版本影响 / 影响面 / 验证方式

纯规范文字增补；无脚本、无 CI 门（与 `template-docs/maintainer/rd-data-chain.md` §4「避免过度治理」口径一致）。预估 PATCH。

- **影响面**：模板收口清单模板 §2 一行 + §7.1 一行；所有带容器部署 / 生产构建路径的派生项目收口核对受益。
- **验证方式**：维护者 triage 文字审阅；宿主项目已实战一例（构建期资源引用不在构建上下文 → 镜像构建失败 → 部署阻断，修复批任务卡与 pitfall 记录在案）；CI 构建冒烟门作为可选升级（成本另裁），本提案不强制、不引入 CI 断言。

## 4. 与既有规则关系（去重）

- 与 `remote-ci-sop-profile` 的 CI 门 / checks 体系**层级不同**：那是远端 CI 执行面，本提案是收口人工核对链一行钩子；CI 冒烟门由各项目按成本自裁，本提案不引入 CI 断言。
- 与收口清单既有「多端壳版本同步」行**机制不同**：那条管各端版本字段一致性，本条管生产构建可构建性，互补不重复。
- 与 docs-sync-from-code / 反向同步（`ai/implementation-lifecycle-rules.md` §8）**对象不同**：那是代码事实回写文档，本条是部署路径构建核对，不涉及文档事实链。
- 不新增流程与门禁：生产构建输入变更属低频批次，一行核对项由 Sprint 收口人工核对链自然吸收。

## 5. 实证依据

- 宿主项目实战一例：构建期 `?raw` 单源导入仓库根 docs 资产，生产 Docker 构建上下文未覆盖该路径 → 前端镜像构建失败 → 部署 T1 阻断；本地 dev / vitest / 多门自检 / CI 全绿未拦（缺陷静默存活一个版本周期）；修复 = 构建段补 COPY 两行。
- 缺陷引入批次（构建期资源引用）与修复批次分属两个版本：收口时若有本钩子，构建上下文核对可在合并前拦截，不必等部署实证。
