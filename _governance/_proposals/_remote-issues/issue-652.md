# GitHub Issue #652: TEMPLATE-UPGRADE：生成侧定向自检与声明面补强（五条合并，含派生 pitfall 实测）

> Source URL: https://github.com/emily8421/ai-project-template/issues/652
> State: CLOSED（2026-12-09 关闭附锚点：PR #658 squash `f9bff16`（v1.86.1，Batch A 与 #651/#654 同批）；吸收范围见 `_governance/_archive/proposals/README.md` 索引表）
> Labels: proposal, from:tplmate
> Author: emily8421
> Created: 2026-12-07T13:41:35Z
> Updated: 2026-12-07T13:41:35Z
> Mirrored at: 2026-12-09 13:21（本地镜像，GitHub issue 为评论与关闭状态权威源）
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：生成侧定向自检与声明面补强（五条合并提案）

> 来源：tplmate（emily8421/tplmate）派生项目回流
> 提出日期：2026-12-07
> 状态：待提交（点单后按 submit-proposal 开 issue；模板改动合并并下行同步后本提案移入 `_governance/_archive/proposals/`）
> 涉及模板文件（拟改）：`ai/document-lifecycle-rules.md` §11（生成后自检清单补一条）；`ai/implementation-lifecycle-rules.md` §4.1（事实基线补两条提示）+ §5.1（六问 ④ 补一条核对提示）；`ai/global-rules.md` §2.1 L0 或形态 profile（类型形态声明补一条提示）

## 1. 动机（现象实例与共同根因）

五条候选来自同一派生项目 24 条 pitfall 观察记录（tplmate `_governance/ai-records/pitfalls/SUMMARY.md`，2026-11-30 ~ 12-07 实测）中占比最大的家族——**「AI 生成 / 接线 / 声明时少做一步定向核查，缺陷由后续门禁或走查兜住」**。单条修复成本均低，但跨批次复发（禁用词一次复发即 19 处返工）。逐条现象：

| # | 现象（派生实例） | 当场兜住它的层 | 少做的那一步 |
|---|---|---|---|
| 1 | 公文腔禁用词跨批次复发：04 批修 4 处、08 批修 15 处，生成时无定向检查 | 人工评审 / 后续审计批量回扫 | 生成后自检对**禁用词**做一次定向 grep |
| 2 | backend 与 tests 分离布局下工具链三重约束（ESLint 9 base path / prettier 向上查找 / typescript-eslint 包解析）三轮返工，lint 收缩 backend-only | 三轮试错后人工收敛 | 布局 / 配置类任务开工前对工具机制做最小试跑，并在任务卡登记布局约束 |
| 3 | Sprint-2 新增工厂注入点未检索既有消费方，menu.ts 依赖断链——单元测试全绿，API 级测试当场抓住 | API 级集成测试 | 新增注入点 / 工厂参数时 grep 既有消费方同步接线 |
| 4 | 三批同类 TypeScript 静态形状试错（必填属性接口 × 索引签名容器不可赋值 / `'x' in result` 窄化在联合 unwrap 的 .then 回调失效 / antd 组件 props 签名） | typecheck / build 门当轮拦截（无运行期漏网，成本可控但可前移） | 实现方案声明阶段写明 client 层联合响应形状 / 容器输入类型的静态形态 |
| 5 | 配置 schema 字段 authorityRoot 四域消费但全系统无写入口（API / service / UI 三层均未设计设置方式），Sprint-7 走查被手工设置掩盖，Sprint-8 空登记才暴露为设计缺口 | 真实走查 | 六问 ④「数据进出」除读路径外追问「每个字段的写入口在哪」 |

共同根因：这些核查都是「机械、定向、低成本」的步骤，但模板规则只写了原则（生成后自检 / 事实基线 / 六问），**没有把已验证有效的定向核查项固化为清单条目**——AI 每次靠当次会话自觉，质量不稳定。

## 2. 拟改（去项目化，均为清单条目级补强，不新造机制）

1. **`ai/document-lifecycle-rules.md` §11（AI 生成后自检）**：自检输出清单补一项——「禁用词定向检索：按项目 / 模板禁用词清单对新增文本做一次定向 grep（与既有「语言表述自检」并列；命中即改写后再交付）」。禁用词清单本身由项目侧维护（如 `ai/project-rules.md` §5 或术语集禁用别名列），本条只固化「生成后跑一次」的步骤。
2. **`ai/implementation-lifecycle-rules.md` §4.1（开工前技术事实基线）**：示例提示补两条——「工具机制类假设（配置查找链 / 包解析 / 布局约束）先最小试跑再入基线」「新增依赖注入点 / 工厂参数时，检索既有消费方并同步接线」。
3. **`ai/implementation-lifecycle-rules.md` §5.1（设计可驱动性六问）**：④「数据进出」问句扩为——「数据从哪里来、经过什么处理、到哪里去，**以及每个持久化字段的写入口在哪**（读有源、写有属；无写入口 = 设计缺口登记，不得默认手工编辑解锁）」。
4. **`ai/global-rules.md` §2.1 L0-12（先契约后实现）或形态 profile 对应节**：补一条应用提示——「client 层对多端点联合响应形状、容器输入类型的静态类型形态，在实现方案声明阶段写明（窄化技巧在回调形态可能失效；必填属性接口不可赋值给索引签名容器）」。落点建议放形态 profile（Web 全栈）而非 L0 正文，避免通用层膨胀——由维护者 triage 定夺。

## 3. 版本与影响

- 建议版本：MINOR（四处均为既有节内的清单 / 问句扩展，不改既有断言与门禁语义；力度维持「建议 + 默认」，不引入 CI 断言，与反过度治理口径一致）。
- 下行影响：四个文件均在同步清单 → 派生项目随下次同步获得；既有项目不追溯。
- 成本：每次生成 / 声明多一次定向 grep 或一句声明文字；派生实例中对应缺陷的返工成本（19 处禁用词回扫 / 三轮工具链试错 / 一次 API 级断链 / 三批类型试错 / 一次设计缺口专项批次）远高于前置成本。

### 3.1 验证方式

1. 四处条目落点核对（各文件节内出现对应文字）。
2. 随下行同步后在任一派生项目跑一个含配置 schema 的 Sprint 声明：六问 ④ 输出应含「每个字段的写入口」应答；生成批次自检输出应含禁用词检索行。

## 4. 与既有规则的关系（去重）

- `ai/commands/docs-system-audit.md` 等评审链的「状态词翻转 grep」候选（tplmate 审计批提出）已由 ai-project-template#646（评审体系提案）承载——本提案第 1 条是**禁用词**（词汇风格检查），与状态词（状态一致性检查）不同类，不重复立案。
- `ai/global-rules.md` §2.1 L0-4（失败必须可见）/ L0-12（先契约后实现）：本提案第 4 条是其静态类型场景的应用提示，不新立原则。
- `ai/implementation-lifecycle-rules.md` §5.1 六问：本提案第 3 条是 ④ 问句的原位扩展，不新增第五问。
- 已检索本仓收件箱未见同主题提案（triage 时请维护者复核模板仓收件箱）。

## 5. 实例材料

- tplmate pitfall 观察汇总：`_governance/ai-records/pitfalls/SUMMARY.md`（§3 重复坑模式 1 / 2 / 5 与本提案五条一一对应；单条记录含逐例现象与修复方式）。
