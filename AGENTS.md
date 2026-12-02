# AGENTS.md

## 家族设计（必读入口）

- 设计/UI 任务先加载 `tlai-product`，必读 `references/policy.md` 与 `references/design-standard.md`（理念、决策规则、UI 验收）。技能缺失时读取 ZCode 真源：macOS/Linux `~/Sync/ZCode/skills/tlai-product/`；Windows `D:/ZCode/skills/tlai-product/`。无法读取须报告规范未核验，不凭记忆跳过。
- 家族规范管共性；本仓现有设计、行为与 token 真源管具体值和产品差异。例外记回原契约，不复制家族规则或新增数值表；已有界面按下一次相关切片渐进对齐。
- 改界面先改原型、落账后实现；按家族 UI 清单与本仓当前技术线的既有门禁验收，原型对照和真实交互证据都要保留；对外宣传使用验收后的实物截图。

## 实现路由（agent 按任务读真源）

- 实现界面以 `design/prototype/` 为准：对照 HTML/CSS/JS 与实物截图验收，不依赖散文复述。
- Token/几何值真源 = `design/prototype/shared.css`（亮暗成对；无 shared.css 的仓 = design/prototype/ 各页样式）；`design/DESIGN.md` 只记语义名、用途与决策。
- 行为边界与跨平台一致性以 `design/DESIGN.md` 的不变式与平台差异节为准。
- 改界面先改原型再改实现（tlai-product）；动共享层（design/、shared/）先 issue 声明，同 commit 落契约。

## Commercial authorization decision

Decision `2026-12-paid-journal-1` (supersedes `2026-10-auth-1`; owner confirmed 2026-12-01 and authorized this reversal 2026-12-02): PITBOARD is the paid automotive weekly journal, rebuilt from the free daily digest. Commercial rails are authorized and implemented in-repo (`pay.rkt` / `subs.rkt` / `mail.rkt`): Commerce's Alipay Vibe Pay web collection (RSA2 page-pay, notification verification, signed trade query), subscription storage with double opt-in and magic links, and the editorial console. The offer is ¥199/year, single SKU, one-time payment with manual renewal — no auto-debit and no recurring-charge agreement. Preserve source attribution, existing licenses and reader recovery/correction/unsubscribe paths; payment stays fail-closed (an unverifiable callback grants nothing). Read the [portfolio authorization map](https://github.com/turlamai/turlamai.github.io/blob/master/PORTFOLIO.md#authorization-integration-map) at each new slice and record the source/policy SHAs actually read; an updated file is not an acknowledgement by an already running agent.

## Required policy discovery at each slice

Before starting the next bounded slice, refresh remote state safely and re-read
this root AGENTS file, the repository's canonical implementation handoff, and
the current [family delivery standard](https://github.com/turlamai/turlamai.github.io/blob/master/docs/PRODUCT-STANDARD.md),
[documentation language policy](https://github.com/turlamai/turlamai.github.io/blob/master/docs/DOCUMENTATION-LANGUAGES.md)
and [portfolio decisions](https://github.com/turlamai/turlamai.github.io/blob/master/PORTFOLIO.md).
Follow the corresponding Chinese links when preferred; both public user paths
must express the same promises. Product-specific plans and technical protocol
owners remain in their owning repositories.

Record the repository starting SHA and the central-policy commit/revision
actually read in the PR or handoff. A link's presence is not an acknowledgement
that an agent has read it. Existing conversations and stale checkouts do not
receive policy updates automatically: refresh these inputs at slice boundaries.
Preserve other agents' dirty worktrees; use an isolated checkout when needed,
without stashing, resetting or overwriting their work. Missing/offline policy
inputs must be reported as unverified, not silently claimed current.


pitboard——汽车行业每日热点日报站（Racket 全栈 web-server，单进程自托管、零数据库），热度引擎 = CJK 二元语法 + Jaccard 聚簇 + 独立来源数×时间衰减。

## 结构

- `pitboard/` — 单 Racket 包全部模块：`app.rkt`（servlet）/ `cli.rkt` / `fetch` 管线（`sources.rkt` 信源、`score.rkt` 热度、`store.rkt` 存储）/ `render.rkt` + `export.rkt`（静态站写出）/ `llm.rkt`（可选 LLM）/ `mcp.rkt`；`tests/` 在包内
- `config/` — `sources.json` 信源配置（每源配额/分级/正则都在这里）
- `site/` — 导出的静态站产物；`data/` — 每日数据（不手改）；`skill/pitboard/` — agent SKILL.md 镜像（权威在 pitboard-skill 仓库，CI 防漂移）；`assets/`、`docs/`

## 常用命令

```bash
# CI 同款
raco pkg install --auto --no-docs http-easy server-sent-events feed
raco pkg install --auto --no-docs --link "$(pwd)"
raco test -p pitboard
raco make pitboard/app.rkt

# 本地出刊（digest.yml 同款）
raco pitboard fetch --data data --config config/sources.json
raco pitboard export --data data --out site --domain pitboard.jrtx.site
```

## 验证与发版

- CI（`ci.yml`）：装依赖 + `raco test -p pitboard` + `raco make`。
- `digest.yml`（定时）：fetch → export → 部署，线上 pitboard.jrtx.site。
- `pages.yml`：模板、assets、data 或生成站点变化时，从已提交刊物重建后部署；不重新抓取、不改动刊物。workflow 模式下 CNAME 必须显式 PUT，部署失败先查这条。
- 发版 = GitHub tag（MIT，0.1.0 已发）；站点数据问题以 `data/` 与 workflow 日志为准。

## 仓库特定规矩

- 泄漏/序列化类防线 = 输出侧扫描（对 `site/` 产物正则扫描），不是只测源码；新增出口（模板/sitemap/feed）必须进产物门禁。
- 配置正则一律 `pregexp`（Racket 9.3 `#rx` 方言无 `\w`/`{n}`，踩过雷）。
- `skill/pitboard/` 是镜像勿直改，权威在 turinglambdaai/pitboard-skill，CI 守卫一致性。
- jsexpr 不收 symbol、`xexpr` 数字 0 非法等 Racket 序列化坑已踩过一轮，改 render/export 前先看 tests。

## Portfolio placement

PITBOARD is a hosted paid journal in the Publishing group, with an active commercialization workstream (see `2026-12-paid-journal-1` above). Prioritize source attribution, reproducible publishing, corrections and recovery alongside the paid-subscription loop. Do not inherit desktop installer or mobile-host queues. Current family policy owns investment classification.

## 产品交付与下一步（2026-10-23）

- 家族[交付标准](https://github.com/turlamai/turlamai.github.io/blob/master/docs/PRODUCT-STANDARD.md)与[组合策略](https://github.com/turlamai/turlamai.github.io/blob/master/PORTFOLIO.md)是共用政策；本仓具体行为以 `docs/ROADMAP.md` 为准，不复制五库依赖图。
- 当前执行入口：[产品审查 issue](https://github.com/turlamai/pitboard/issues/1)。保活优先：先明确出刊时间/源失败/更正反馈和失败发布恢复。读者 BYOK、移动端和实体扩张暂不进入执行队列。
- 开工先检查干净工作树与远端，以 fast-forward-only 更新并记录 SHA；共享文件一次一个写入者，保留其他 checkout 的未提交工作。
- 每次只完成一个可验收切片，记录 owned files、依赖 pin、命令/平台/产物证据和回滚。已实现、已发布、实机验收分别陈述；不修改 requirements 或复用旧证据来制造通过。
