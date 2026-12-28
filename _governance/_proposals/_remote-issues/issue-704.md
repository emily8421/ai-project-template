# GitHub Issue #704: TEMPLATE-UPGRADE：web-fullstack-profile 补「受控弹层可访问性核对」advisory（aria-modal 与焦点归还的受控用法实证）

> Source URL: https://github.com/emily8421/ai-project-template/issues/704
> State: CLOSED（2026-12-21 关闭附锚点：PR #709 squash `dbf5d40`（v1.87.2——`web-fullstack-profile.md` §10「承载方式默认判据」+1 advisory bullet：受控弹层可访问性核对，假信号判读互链 cdp-probe-pitfalls.md；吸收范围见 CHANGELOG v1.87.2 与 issue 关闭评论）；镜像曾 stale OPEN，2026-12-28 C1 刷新订正）
> Labels: proposal, from:LUMEN_demo_T2.1
> Author: emily8421
> Created: 2026-12-21T04:19:06Z
> Updated: 2026-12-21T12:51:52Z
> Mirrored at: 2026-12-21T10:21:29Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：web-fullstack-profile 补「受控弹层可访问性核对」advisory（aria-modal 与焦点归还的受控用法实证）

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流（2026-12-21 起草）

## 1. 动机

派生项目把浮层组件迁移到 headless 组件库后，「看得见」的部分（视觉、开合交互）一步到位，「看不见的可访问性行为」整族静默缺失：

1. **`aria-modal` 整族缺失**：迁移注记写「aria-modal 由库内置」，未经实证即进注释 / 文档；后续专项审计对照库实际版本行为，全部弹层均无 `aria-modal`，读屏语义断裂。实证成本仅一次 dist grep。
2. **受控用法下焦点归还失效**：受控 Dialog（自管 open 状态、不用库 Trigger）关闭后焦点落 body——库内置兜底（归还焦点到 Trigger ref）在受控组合下 ref 恒空、且其 preventDefault 抑制了库自身的归还路径；修复模式（onOpenAutoFocus 捕获触发元 / onCloseAutoFocus 先 preventDefault 再归还）需沉淀为复用 hook 才能覆盖全部弹层。
3. **开发态双调毒化**：React StrictMode 双调使 FocusScope 挂载捕获在 dev 环境必现失真、prod 构建不复现——「本地正常」不能作为该维度放行依据，实证应以 prod 构建为准。

共同根因：承载判据（§10 既有 bullet）回答「用不用 headless 库」，不回答「用库之后哪些行为仍须逐项实证」；「由库内置 = 无需验证」的注记未经实证即固化。此类缺陷 lint / 类型门不拦，行为断言缺位时静默存活（宿主项目实测探针三月未跑期间缺陷静默扩散至整族），发现时已是整族批量缺陷。

## 2. 拟改

`template-docs/profiles/web-fullstack-profile.md` §10「UI 组件库与样式承载声明」既有「承载方式默认判据」bullet 之后，增补一条 advisory bullet（同节既有粒度）：

> **受控弹层可访问性核对**：headless 库的焦点归还 / `aria-modal` / 外点与 Esc 关闭三类行为，在受控用法（自管 open 状态、不用库 Trigger、portal 组合）下可能失效或与库声明不符——采用受控弹层时逐项实证（打开焦点落弹层内 / 关闭焦点归还触发元 / `aria-modal` 在场），并配一条浏览器探针断言钉住；「由库内置」类迁移注记写入代码注释或文档前先实证（一次 dist grep 或对照官方文档）。开发态 StrictMode 双调可能使焦点行为 dev / prod 不一致，实证以 prod 构建为准。

## 3. 版本影响 / 影响面 / 验证方式

纯规范文字增补（advisory 一条 bullet；无脚本、无 CI 门，与 `template-docs/maintainer/rd-data-chain.md` §4「避免过度治理」口径一致）。预估 PATCH。

- **影响面**：`web-fullstack-profile.md` §10 +1 bullet；所有采用 headless 弹层库的派生项目在弹层迁移 / 新建弹层批次获得逐项核对清单。
- **验证方式**：维护者 triage 文字审阅；宿主项目实战一例（六弹层专项审计发现 `aria-modal` 全缺 + 受控 Dialog 焦点归还失效；修复 = 焦点归还 hook 六弹层接入 + 手工补 `aria-modal` + 探针断言钉住），pitfall 记录在案。

## 4. 与既有规则关系（去重）

- 与 §10 既有「承载方式默认判据」**互补不重复**：判据管选型（「看不见的行为买现成」），本条管选型后的行为实证核对（买来的也要逐项验）——同节相邻 bullet，粒度一致。
- 与 `template-docs/templates/cdp-probe-pitfalls.md` **对象不同**：那是探针运行后的假信号判读（隐藏 DOM 副本吞 focus、重渲染焦点丢失等），本条是应用代码 a11y 缺陷的预防核对；本条建议的探针断言正好消费该文档的判读纪律，互链不重叠。
- 与 global-rules「禁无证据宣称」**层级不同**：那是通用输出纪律，本条落为 Web 形态层的具体核对项。

## 5. 实证依据

- 宿主项目弹层批量迁移实战：迁移注记「aria-modal 由库内置」与 headless 弹层库 1.1.x 实际行为不符，专项审计发现全部弹层缺失；
- 受控 Dialog（无 Trigger）关闭焦点落 body：库内置兜底在受控组合下失效，hook 模式六弹层接入后修复；
- StrictMode 双调使 dev 必现、prod 不复现的判别事实；
- 探针长期未跑期间缺陷静默扩散（「跨批间隔状态失察」同源记录），发现时已整族化。
