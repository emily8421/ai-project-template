# TEMPLATE-UPGRADE：发版三件套显式化——MAINTAINERS 发版 checklist 与 CONTRIBUTING 版本纪律措辞补全

> 来源：模板维护者（三犯立案：发版三件套漏件家族第三次触发，2026-12-01 立案）
> 状态：已落地（v1.83.2，PR #614 squash `112fcbf`，2026-12-01；#613 三犯立案当轮同会话 triage → 实施）
> 目标版本：待确认
> Release impact：patch（AI 建议，待维护者确认）
> Release strategy：单独发布（小文案补强，可随下一维护窗口聚合）

## 1. 动机（去项目化）

模板发版的版本事实三件套 = 根 `VERSION` + `CHANGELOG.md` + `CHANGELOG-PLAIN.md`。自检断言（v1.75.5 `changelog-plain-version-assert` 已落地）能在提交前拦下漏件——家族三次触发全部被 fail-visible 正向拦截，无一流入 CI / main（2026-11-09 首轮自检 2 失败 / 2026-11-15 L3 e2e 红 4 项中 2 项 / 2026-12-01 首轮自检 2 失败，三次均为「断言拦截 → 补齐 → 复跑全绿」）。但**写入侧的执行入口没有把三件套说全**：`MAINTAINERS.md` §3 发版 checklist 第 6 条只写「更新 `CHANGELOG.md`」、`CONTRIBUTING.md` §4 版本纪律同句也只点名 CHANGELOG——执行节点按 checklist 字面执行就正好漏掉第三件。检测侧已闭环，写入侧措辞是残留缺口；行为约束要接入执行节点的口径（规则只靠检测不够，要进 checklist 字面）在三犯后达到立案线。

### 1.1 与既有规则的关系（去重）

| 既有规则 / 产物 | 关系类型 | 说明 |
|---|---|---|
| v1.75.5 `changelog-plain-version-assert`（已归档） | 互补不重复 | 它管**检测侧**（check-template 断言：PLAIN 含当前 VERSION + 最新三段式版本在顶部）；本提案管**写入侧** checklist 措辞。三犯实证：检测在位，写入仍漏——两者叠加才闭环。 |
| `ai/implementation-lifecycle-rules.md` §7.1 回写职责表 | 层级不同 | 派生侧 Sprint 回写已有「存在 `CHANGELOG-PLAIN.md` 时同步」条件措辞；本提案管模板仓发版侧（MAINTAINERS §3 / CONTRIBUTING §4），对象与受众不同。 |
| `MAINTAINERS.md` §3 发版 checklist 本体 | 合并入 | 本提案改其第 6 条措辞，不新增平行文档、不新增步骤。 |
| `CONTRIBUTING.md` §4 版本纪律 | 合并入 | 同句补 PLAIN，与 MAINTAINERS 同批措辞（单一语义源两处同步，防双写漂移）。 |
| `ai/global-rules.md` §10.7（CHANGELOG-PLAIN 属说明性文档） | 对象不同 | 管语言风格，不管发版清单完整性。 |
| pitfall 观察日志（三犯立案口径） | 指向 | 本提案即该口径的兑现：家族第三次触发 → 提案链立案，立案 ≠ 实施授权。 |

**本提案不重复它们**：现有体系有检测（断言）、有派生侧措辞（§7.1）、有三次拦截记录（pitfall），未回答「模板仓发版执行入口的 checklist 字面只写两件套」。差异化：把写入侧执行节点（MAINTAINERS §3 / CONTRIBUTING §4）措辞补全为三件套显式。

## 2. 拟改（2 处）

1. **`MAINTAINERS.md` §3 发版 checklist 第 6 条**：「若递增版本，更新 `CHANGELOG.md`，确保包含当前 `VERSION`；同主题多 Batch 用短摘要 + 子弹列表，不把候选池写入已发布成果」→「若递增版本，**发版三件套同批更新**：根 `VERSION` + `CHANGELOG.md` + `CHANGELOG-PLAIN.md`（三处顶部版本一致）；同主题多 Batch 用短摘要 + 子弹列表，不把候选池写入已发布成果」。
2. **`CONTRIBUTING.md` §4 版本纪律末条**：「递增版本后，必须在 `CHANGELOG.md` 新增对应条目，并保持 `VERSION`、CHANGELOG、同步脚本输出一致」→「递增版本后，必须在 `CHANGELOG.md` 新增对应条目；模板仓存在 `CHANGELOG-PLAIN.md` 时三件套同批更新（`VERSION` / `CHANGELOG.md` / `CHANGELOG-PLAIN.md` 顶部版本一致），并保持同步脚本输出一致」。

边界：不新增 check-template 断言（检测侧 v1.75.5 已闭环且三犯均被拦截）；不新增发版固定步骤（第 6 条措辞显式化即执行节点前置，与归档索引固定步 v1.79.1「改措辞不叠门禁」同风格）；不触派生侧 §7.1（已有条件措辞）。

## 3. 版本影响

提案落盘 none；实施 **patch**（治理说明补强，不改默认行为、无断言 / 同步结构 / 下游必做流程变化——CONTRIBUTING §4 兼容性默认规则）。

## 4. 影响面

- 触达文件：`MAINTAINERS.md`（v1.70.0 起不下行、模板仓专用）、`CONTRIBUTING.md`（同步清单内，随下次派生同步下行——措辞变化对派生侧为纯说明增强，无新行为要求）。
- 不改：check-template 断言、发版流程步骤数、CI、`template-sync.json`（无新增文件）。

## 5. 验证方式

- 全量自检（MAINTAINERS / CONTRIBUTING 相关断言不回归）+ md-clean 触达面 + `git diff --check`；PATCH 豁免 L3 e2e。
- 语义验证：下一次发版按 checklist 字面执行即覆盖三件套；「家族零第四犯」为观察口径，不设专门门禁（反过度治理）。
