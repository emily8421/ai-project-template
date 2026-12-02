# GitHub Issue #625: TEMPLATE-UPGRADE：CDP 浏览器探针通用坑清单——四则高频假信号防误判口径

> Source URL: https://github.com/emily8421/ai-project-template/issues/625
> State: CLOSED
> Labels: proposal, from:LUMEN_demo_T2.1
> Closed: 2026-12-02（吸收范围：v1.85.0 PR #634 (squash a8260c5)；详见 issue 关闭评论）
> Author: emily8421
> Created: 2026-12-01T14:14:04Z
> Updated: 2026-12-01T14:14:04Z
> Mirrored at: 2026-12-02T04:58:11Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：CDP 浏览器探针通用坑清单——四则高频假信号防误判口径

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流
> 状态：**用户已拍板回流**（2026-12-01 token 消耗分析驱动；四坑均为单轮 15-30k token 量级的调试循环根因）
> 证据强度：单日单派生四坑同日实锤（各 2-8 轮调试取证），且三坑属「探针断言假信号」族（产品代码无缺陷仍 FAIL），跨项目复现概率高

## 1. 动机（去项目化）

派生项目当日四个 UI 批次的浏览器探针（CDP）调试中，四则**非项目特有**的坑合计造成 ~15 轮探针重跑（每轮起浏览器 + 全量断言，15-30k token 量级）：

1. **隐藏 DOM 副本吞噬焦点**：应用存在移动抽屉等隐藏渲染副本时，`querySelector` 首个命中可能是 display:none 元素——对隐藏元素 `focus()` **静默失败**（无异常、activeElement 不变），而 `.click()` 仍触发框架 handler——产生「点击生效但焦点从未落上」的假象，导航类断言全盘失真。防：探针行元素查询一律可见性过滤（offsetParent / getClientRects）。
2. **无头 CDP 真实键事件不触发 button 原生激活**：`Input.dispatchKeyEvent` Enter 到达页面（keydown 监听可证）但 button 默认激活不发生。Enter 语义断言降级为 JS `.click()`（与原生激活走同一框架 handler 路径），并注明路径等价理由。
3. **框架重渲染替换焦点节点 + 提交瞬间 disabled 快照**：交互引发重渲染时焦点节点被重建（焦点丢回 body），且新节点可能以 `disabled` 快照渲染一至数帧——单帧 / 双帧 rAF 重聚焦不可靠，需固定帧数逐帧补聚焦并跳过 disabled 帧。
4. **computed 样式字符串 ≠ 生效值口径**：`background-image` 声明恒在但 `background-size` 为 0 时不渲染——「引导线是否存在」类断言应以**实际生效属性**（size / rects）为准，不以声明字符串为准。

共性根因：探针对「无头环境语义降级 / 隐藏 DOM 副本 / 框架提交时序 / computed 值口径」四个维度的假设未先取证。模板探针三查（断言数据源核真 / DOM 定位语义属性 / 触发条件调用点先行）管「写探针前的设计」，本清单补「跑探针后的假信号判读」——两道闸互补。

## 2. 拟改（new 建议）

模板 `template-docs/profiles/web-fullstack-profile.md` 浏览器 smoke / 探针相关段落附录一行指针 + 新增 `template-docs/templates/cdp-probe-pitfalls.md`（四坑各一条：现象 / 判别 / 防御写法，各 ≤5 行，含最简代码口径）：

> **CDP 探针假信号四则**：①隐藏 DOM 副本吞噬 focus（防：可见性过滤查询）；②无头 CDP Enter 不触发 button 激活（防：JS click 等价路径断言并注明理由）；③重渲染替换焦点节点 + disabled 快照（防：固定帧数逐帧补聚焦跳过 disabled）；④computed 声明字符串 ≠ 生效值（防：以 size / rects 类生效属性断言）。共性 = 先取证假设再跑全量断言（每轮重跑 15-30k 成本）。

## 3. 影响面与版本判断

- **影响文件**：新增 `template-docs/templates/cdp-probe-pitfalls.md` + `web-fullstack-profile.md` 一行指针。不涉脚本 / CI。
- **行为变化**：无强制——判读参考卡，探针三查（执行权威）不变。
- **版本判断建议**：MINOR（新增模板文件 + 指针）。
- **验证方式**：人工——下一批探针踩到同族坑时对照清单判别；无脚本断言（判读语义）。
- **风险与兜底**：清单过时风险 = 框架 / CDP 行为演进；以「派生实锤新坑回流追加」持续维护（同收口清单维护约定）。

## 4. 与既有规则的关系（去重）

- **派生探针三查**（断言数据源 / DOM 定位 / 触发条件先行）：管「编写前设计核对」，本清单管「运行后假信号判读」——两道闸互补不重复；本清单可被三查的宿主文档引用为附录。
- **pitfall observation log（session-rules §4.3）**：管「坑记录流程」，本清单是四坑经 triage 后的**泛化产物**（去项目化）——记录 → triage → 泛化回流，链路关系非重复。
- **rd-data-chain §4 无自检门禁口径**：本清单为判读参考不设断言，同口径。
