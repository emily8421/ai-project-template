# GitHub Issue #587: TEMPLATE-UPGRADE：派生项目 CI 样板库与可选件挂钩片段（样例库，非预置门禁）

> Source URL: https://github.com/emily8421/ai-project-template/issues/587
> State: CLOSED
> Closed: 2026-11-28（吸收范围：v1.80.0 PR #598 (squash b582027)；详见 issue 关闭评论）
> Labels: proposal, from:meeting-minutes
> Author: emily8421
> Created: 2026-11-21T05:15:43Z
> Updated: 2026-11-21T05:15:43Z
> Mirrored at: 2026-11-28T12:19:27Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：派生项目 CI 样板库与可选件挂钩片段（样例库，非预置门禁）

> 来源：meeting-minutes（emily8421/meeting-minutes）派生项目回流

- 提案基线版本：v1.75.4
- 日期：2026-10-28
- 类型：样例库增补（纯文档 / 片段，无行为变化、无断言）
- 建议版本影响：PATCH

## 0. 与 #332 的关系（先说清楚，避免翻案嫌疑）

本提案**不主张**为派生项目预置固定质量门三件套——那正是 #332 被退回重写的方案，现行 `implementation-lifecycle-rules.md` §6.2「适用性裁剪 + 显式声明」是刚落定的正确口径，本提案完全接受。

本提案补的是 §6.2 留白之后**没有跟着给的东西**：声明可以写了，但从零手写 CI 的起步成本没人管。定位一句话：**§6.2 管"该配什么"，本提案给"怎么配"的抄得走的样例**。

## 1. 动机（WHY）

派生项目实证（2026-10-28，单日两个场景）：

1. **启用可选机制时，挂钩片段缺失**：该派生项目启用 §13「图表生成式镜像」时，规则写明前提是"CI 有 `--check` 同步校验"，但**没有任何文档告诉派生项目这一步长什么样**。执行 AI 先是误判前提为"需要构建型 CI"而建议不启用（误判），实际通读 `project-check.yml` 后发现已有 Actions 工作流**加一步即可**。前提→落样之间缺一页说明书。
2. **留白层的起步成本**：`new-project.sh` 生成的底线工作流（`git diff --check` + 版本一致性 + 同步边界检查）覆盖了通用项，但进入编码 Sprint 前，派生项目按 §6.2 声明质量门时必须从零手写 workflow——每个栈、每个项目重写一遍。

## 2. 拟改（WHAT）

### CI-1 栈样板库

新增 `template-docs/ci-snippets/`（或并入现有 `template-docs/env-setup.md` / 形态 profiles，由维护者定），按形态提供**可复制改写**的 workflow 片段：

- `android.md`：Gradle test + lint（+ instrumented 提示），JDK / SDK 版本与 `libs.versions.toml` 锁定衔接
- `web-node.md`：npm test + lint + build（含 type check 已被 build 覆盖时的不重复单跑示例——正好演示 §6.2 的裁剪声明怎么写）
- `python.md`：pytest + ruff（+ 破坏性 DB 测试 guard 的测试侧位置提示，衔接 implementation-lifecycle §6.1）

每份片段头部强制三句话：① 这是样例不是门禁，复制后按项目改写；② 启用了哪些质量门、豁免了哪些，必须按 §6.2 在 `project-rules` §5 或 `docs/05` 声明；③ 栈未定的新项目不要照抄，先完成选型。

### CI-2 可选件挂钩片段

同目录 `optional-hooks.md`：记录"启用某个可选机制时，CI 需要追加的步骤"。

- 首条即实证项：**图表镜像同步校验**——`node scripts/extract-diagrams.mjs --check`（来源项目真实提交片段：在既有 project-check.yml 中 whitespace 检查后追加一步，GitHub runner 自带 Node，零依赖）
- 结构留扩展位：后续可选机制（如未来引入的其他生成式镜像 / 抽查脚本）按同格式登记

### 边界（本提案不做什么）

- 不改 `new-project.sh` 默认生成物（底线三查维持现状）
- 不新增任何 check-template / CI 强制断言
- 不预置任何栈的命令到模板根配置
- 片段过期不设 CI 校验（样例库性质，由各形态 profile 或后续同步维护；如维护者希望加样例 freshness 检查，另行提案）

## 3. 版本影响

PATCH：纯样例文档增补，无行为变化、无断言、无同步清单改动。

## 4. 影响面

- 派生项目进入首个编码 Sprint 时的质量门配置（起步成本下降）
- 可选机制（镜像等）启用时的挂钩配置
- 模板维护者：新增一个样例目录的维护责任（随模板版本演进更新片段）

## 5. 实证记录（来源项目，供 triage 参考）

1. **误判案例**：2026-10-28 该项目评估"是否启用图表镜像"时，执行 AI 以"本项目无构建 CI"为由建议不启用——后实际通读 `project-check.yml` 发现已有 Actions 工作流，加 4 行即满足前提。**若有挂钩片段，此弯路不会发生**。
2. **落地案例**：同日按修正后判断落地——`project-check.yml` 追加 `node scripts/extract-diagrams.mjs --check` 步骤，CI 首跑 success（本地 + 远端双重验证）。该步骤原文可直接进 `optional-hooks.md` 首条。
3. **踩线案例**：同项目同步流水线中，`.ps1` 脚本被本机权限策略拦截（`-ExecutionPolicy Bypass`），改用官方 `.sh` 入口解决——样例库的片段建议默认给跨平台写法（CI 侧 ubuntu 天然规避，本条主要提示本地执行场景），已在该项目 pitfall 记录。

## 6. 验证方式

1. 维护者 triage 评审。
2. 来源项目 Sprint 1（首个编码 Sprint）时按 android 片段实际配置质量门，回填 §6.2 声明，作为样例的第一次真实使用反馈。
3. 不引入 CI 校验样例本身。

## 7. 与既有规则关系（去重）

- 与 #332 现行 §6.2 完全同向：样例库是"裁剪声明"的执行辅助，不恢复固定三件套。
- 与 §6.1（DB 测试 guard）、§13（镜像前提）、git-guide §5.4.1（底线工作流）互补：那些定义"是什么 / 为什么"，本提案给"怎么配"的片段。
- 片段本身引用既有规则，不复制规则正文。
