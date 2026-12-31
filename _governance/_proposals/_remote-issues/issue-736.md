# GitHub Issue #736: Web 探针几何红线段 + 布局契约对照（容器模板 × 子元素失配族拦截）

> Source URL: https://github.com/emily8421/ai-project-template/issues/736
> State: OPEN
> Labels: proposal, from:LUMEN_demo_T2.1
> Author: emily8421
> Created: 2026-12-30T09:52:35Z
> Updated: 2026-12-31T03:33:38Z
> Mirrored at: 2026-12-31T21:37:40+08:00
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：Web 探针几何红线段 + 布局契约对照（容器模板 × 子元素失配族拦截）

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流（2026-12-30 起草，本地草案攒批）
> 去项目化声明：机制与断言谓词跨项目成立（grid/flex 与 CDP 均通用）；实例引用已泛化为症状描述，仅保留缺陷链路作可证伪锚点。
> 状态：本地草案（攒批提交待派生项目点单；提交前按惯例做 in:title 去重检索 + 双标签 proposal / from:<派生名>）。

## 1. 动机

Web 项目的布局契约天然散在两处：CSS 侧容器声明显式行/列模板（`grid-template-rows/columns` 非自动流），JSX 侧增删子元素——两者之间没有任何机制互相核对。而既有的行为类验证（单元测试、探针错误态段 / 主路径行为段）断言的全是「操作后状态对不对」，对「元素摆得对不对」零感知。后果是三类几何缺陷在全部验证环节（含独立上下文评审）系统性漏网：

1. **容器模板 × 孩子数失配**：容器用写死 N 行的 grid 模板，后续批次往里加子元素 → 多余孩子挤进 `1fr` 行被拉伸（视觉「中部漂浮」）或掉进隐式行（视觉「叠压」）；`overflow: hidden` 类容器把溢出**静默裁掉**，人工走查也难发现。
2. **层叠遮挡**：z-index / 命中测试缺陷，JS 合成 click 不受 hit-testing 影响故探针不报（v3.80.1 先例：设置面板被遮罩盖住，真实点击全部落在遮罩上）。
3. **平台几何差异**：env(safe-area-inset) 等宿主环境几何本地不可仿真（task-230 先例）——此类属平台差异面，真机复验纪律已单列，不在本提案范围。

派生项目实证（同族三例，均曾被完整验证链放行）：①容器模板失配——面板 5 行模板被后续批两个新孩子撑破，过滤条掉 1fr 行被拉高、密度条掉隐式行叠压（2026-12-30 真机复验发现，行为探针 20/20 全绿未拦）；②z-index 遮罩遮挡（v3.80.1，探针 JS click 不受 hit-testing 影响未拦，事后补真实鼠标断言）；③平台安全区（task-230，已立真机复验纪律）。修复批引入**探针几何红线段**并全量回归 20/20 PASS，机制成本一次 evaluate 谓词。

## 1.1 与既有规则的关系（去重，2026-12-30 实查）

| 对象 | 关系 |
|---|---|
| `ai/doc-standards/frontend-interaction.md`（实查 141 行） | **零覆盖**：该文件是设计文档结构标准（§0-§10 写法），不含实现期门禁概念；本提案不动它 |
| `template-docs/profiles/web-fullstack-profile.md` §9.4 工程化护栏 | **落点与格式先例**：已有同型条目（受控弹层可访问性核对：机制描述 + 探针断言钉住）；本提案为同格式新增条目，无重复 |
| `template-docs/templates/cdp-probe-pitfalls.md` | **近邻互补**：该文件管「探针运行后假信号判读」（隐藏 DOM 副本 / 无头 Enter / disabled 快照等），不管「标准断言段清单」；本提案加一条交叉引用，不改其内容 |
| 评审分层 / Tier 0 清单（#713/#719/#722、#725/#726 在途） | 正交：评审分层管方案文本评审，本提案管运行时几何断言；Tier 0 侧仅在容器触碰时的对照口径有一句衔接（见 §2） |

## 2. 拟改（两处，prose 增量约 20 行）

### 2.1 `template-docs/profiles/web-fullstack-profile.md` §9.4 新增条目（主落点）

内容要点（同「受控弹层」条目格式）：

- **布局契约对照（写探针前核）**：容器声明**显式行/列模板**（`grid-template-rows/columns` 非自动流）时，增删子元素必核孩子数与模板数；子元素数随条件渲染变化的容器禁用固定行数模板（改自动流）。依据：模板失配在 `overflow: hidden` 容器下静默裁切，行为测试与人工走查均难发现。
- **探针几何红线段（第三标准段）**：feature 级探针固定含错误态段、主路径行为段（既有两段）之外，**触碰容器类**（改容器模板 / 增删兄弟节点 / 改 overflow / 改定位）的探针追加几何段——①兄弟元素两两 `boundingRect` 不相交（叠压检测，交叠面积 > 容差即 FAIL）；②容器 `scrollHeight ≤ clientHeight`（溢出裁切检测）。一段 evaluate 谓词实现，成本一次探针内。
- **力度与机器门边界**：advisory 进探针样板、不进 CI（几何正确性属运行时判断，与六问 / 评审分层「语义判断不进 CI」同口径）；适用面 = 触碰容器类的增量批，不做存量全量回溯（回溯留独立专项裁决）。

### 2.2 `template-docs/templates/cdp-probe-pitfalls.md` 交叉引用（一句）

假信号清单追加一行方向：布局类缺陷（叠压 / 拉伸 / 裁切）在纯行为断言下不可见，红线段要求见 web-fullstack-profile §9.4。

## 3. 版本影响

- 下行同步面：`web-fullstack-profile.md` + `cdp-probe-pitfalls.md` 两文件 prose 增量；无脚本 / 无 CI / 无契约变更。
- 建议模板版本递增：MINOR（新增护栏条目，派生项目可感知）。
- 派生项目已按此机制运行（本批为首个实践批，探针全量 20/20 PASS），回流后派生侧零改动。

## 4. 影响面与风险

- 影响面：仅 Web 形态 profile 的护栏样板节；CLI / 纯后端形态不触发。
- 风险：几何断言阈值（容差 2px 级）需按项目 DPI / 字体渲染微调——样板写明容差可调；其余无。

## 5. 实证记录

- 同族三例缺陷链（见 §1，可证伪锚点方法同源 #726 口径）。
- 首个实践批：探针几何段新增后单套件 PASS（11s）+ 全量回归 20/20 PASS（2026-12-30）。
