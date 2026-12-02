# GitHub Issue #624: TEMPLATE-UPGRADE：版本收口锚点速查清单模板化——消除每批收口的重复定位成本

> Source URL: https://github.com/emily8421/ai-project-template/issues/624
> State: CLOSED
> Labels: proposal, from:LUMEN_demo_T2.1
> Closed: 2026-12-02（吸收范围：v1.84.0 PR #633 (squash a9d4e99)；详见 issue 关闭评论）
> Author: emily8421
> Created: 2026-12-01T14:13:49Z
> Updated: 2026-12-01T14:13:49Z
> Mirrored at: 2026-12-02T04:58:11Z
> Mirror status: raw remote issue copy for local triage; GitHub issue remains source of comments and closure state.

## Raw Issue Body

# TEMPLATE-UPGRADE：版本收口锚点速查清单模板化——消除每批收口的重复定位成本

> 来源：LUMEN_demo_T2.1（emily8421/LUMEN-DEMO）派生项目回流
> 状态：**用户已拍板回流**（2026-12-01 token 消耗分析驱动，分析见派生 `docs/research/2026-12-01-token-consumption-analysis.md`）
> 证据强度：单派生 10+ 批实战迭代沉淀（2026-12-01 成文当日即完成一次完整收口对照），成本驱动 = 每批收口重复 grep 前例定位各件行格式与锚点（跨批重复 token 成本，token-hotspot 阶段 U 模式③同源）

## 1. 动机（去项目化）

派生项目维护态高频批次（每日 1-3 批）的**版本收口环节**存在结构性重复成本：每批收口要更新 6-8 类文件（版本文件 / CHANGELOG（可能成对）/ 演进链 / 验收记录 / 任务卡 / 入口刷新核对……），每类文件的**插入锚点与行格式**靠当次会话 grep 上一批前例定位——跨批重复消耗上下文；格式漂移（锚点插错位、漏更新成对文件）曾连发多批才被发现。

单点速查卡（一行一件：锚点位置 + 格式样例 + 已知坑）可机械消除该定位成本；且清单本身是**收口完整性核对器**（曾检出连续三批漏更新多端壳版本字段）。

## 2. 拟改（new 建议）

模板新增 `template-docs/templates/release-closing-checklist.template.md`（骨架 + 填写说明），结构：

1. **必做件表**（每批收口逐件核对，一行一件）：件名 / 定位锚点（文件 + 插入位置描述）/ 格式样例（摘自真实收口件）/ 已知坑列。通用基线建议含：版本文件、CHANGELOG 顶部条目（有 PLAIN 成对时必同步、CI 只校验主文件的坑注记）、演进链 / 进度链追加（含「单行巨段链禁公共前缀拼接」坑）、验收记录小节顺延、任务卡回填。
2. **按需件表**（触发才做）：契约三件套同步 / schema 变更 / 需求层变更 / file-size 类棘轮基线登记 / 入口刷新核对（README / 阶段指针 / 手册元信息）/ 评估落盘 / UI 惯例基线对照 / 手册章节。
3. **版本判定速查**（MINOR / PATCH / MAJOR 一行判据 + 聚合批次不逐 commit bump）。
4. **维护约定**：新前例与表冲突时以最新已合并批实际收口件回填本表（格式漂移自愈机制）。

配套指针钩子：`implementation-lifecycle-rules.md §7.1`（Sprint 完成包回写职责表）尾注一行指向该清单（作为逐件速查入口，不复制内容，避免双权威源）。

> 派生实例参考：该清单在派生项目以项目实例存在（含 Tauri 壳版本三件套等形态特有件），回流版做**去形态化**——多端壳版本同步作为「按需件」示例行保留（桌面壳派生常见坑），不绑定具体框架。

## 3. 影响面与版本判断

- **影响文件**：新增 `template-docs/templates/release-closing-checklist.template.md` + `implementation-lifecycle-rules.md §7.1` 一行指针。不涉脚本 / CI。
- **行为变化**：无强制——清单是速查卡不是规则权威（各件权威仍在既有 rules / doc-standards）；派生项目按需启用。
- **版本判断建议**：MINOR（新增模板文件 + 一处指针）。
- **验证方式**：人工——用清单跑一轮真实收口逐件核对；自检不引入断言（与 rd-data-chain §4「避免过度治理」同口径）。
- **风险与兜底**：清单与规则漂移风险由 §4 维护约定（以最新实批回填）自愈。

## 4. 与既有规则的关系（去重）

- **`implementation-lifecycle-rules §7.1` 回写职责表**：管「哪些职责必须履行」（权威源）；本清单管「逐件在哪个文件哪个位置怎么落笔 + 已知坑」（执行速查）——层级不同、互补不重复，§7.1 指针单向指向清单。
- **`global-rules §8.1` 双维度标签 / 阶段退出判据**：管「做到什么程度算数」；本清单管「写在哪、什么格式」——对象不同。
- **派生 token-hotspot 机制**（§4.1）：本提案的动机证据来源之一，非重复——hotspot 记录成本，清单消除成本。
