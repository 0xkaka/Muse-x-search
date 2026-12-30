# X / xAI 条款合规调研与公开判断（2026-11-02）

> **简体中文** | **[English](terms-research.en.md)**  
> **免责声明**：本文仅基于公开条款文本与公开资料整理，供技术合规评估参考，不构成正式法律意见。

- **调研日期**：2026-11-02
- **调研对象**：自制并开源本技能（通过 Grok Build CLI 调用只读 `x_search` 检索 X 公开内容）是否触犯 X / xAI 使用条款。

---

## 核心公开判断

**基于本次调研，截至 2026 年 11 月 2 日，认定公开本技能在合规边界内可行。**

该判断依赖以下 5 项设计前提（本技能严格满足）：

1. **仅走官方接口**：检索完全通过 xAI 官方接口（Grok Build CLI 的 `x_search`）进行，不做网页爬虫或浏览器自动化。
2. **凭据归用户所有**：由使用者各自用自己的账号与订阅登录，绝不共享、分发或代理他人凭据。
3. **严格只读**：只做公开信息查询，不执行发帖、回复、点赞、转发、关注等任何写入操作。
4. **仅公开代码与文档**：仓库仅分发技能说明与轻量脚本，绝不打包或再分发 X 帖子数据集。
5. **个人低频调研**：定位于个人范围收敛、低频次的信息研究，而非大规模商业采集。

---

## 调研缘起

开源之前重点核查了 3 个担忧：

1. SearXNG 的前身 `searx` 曾内置 Twitter 搜索引擎，但现行版本已彻底移除——如果移除原因是“法律封禁”，那自制 X 搜索技能是否也会踩红线？
2. xAI 使用政策（Acceptable Use Policy）中写有“禁止通过未经授权的自动化或非人类手段访问服务（`unauthorized automated or non-human means`）”。所谓“授权”是只认 Grok Build、Hermes 这类大厂点名合作的产品，还是认官方接口？
3. 如何评估未来出现类似“禁止经由第三方 AI Agent 套壳调用”条款的风险？

---

## 1. SearXNG 移除 Twitter 引擎并非出于法律强制

核查了两个关键 PR 的原文记录：

- **searx PR #2372（2020-12）**：删除理由仅为“Twitter API 变更导致无法返回结果，需要重写”，无任何法律表述，当时给出的替代方案是转走 Nitter。  
  https://github.com/searx/searx/pull/2372
- **SearXNG PR #2843（2023-09）**：删除理由仅为“Twitter 大幅收紧 Web API，既拉不到推文也搜不到结果”，同样无任何法律表述。  
  https://github.com/searxng/searxng/pull/2843

同期生态工具的退场也遵循同一逻辑：`snscrape` 死于 2023-06 的强制登录墙；`Nitter` 实质终结于 2024-01 取消游客账号；调用官方 API 的 `twarc` 则因 API 收费墙导致维护成本过高而停止支持。换言之，旧工具消失的主因是**技术封锁与商业收费**，而非法律禁止。

此外，X 实际发起法律行动（起诉或律师函）的对象主要集中在未经授权的商业爬虫或第三方镜像前端（如 2026 年针对 Nitter 的停止侵权通告），未见针对“通过官方接口调用的开源工具”采取法律行动的案例；2024-05 的 Bright Data 诉讼中 X 的主张也已被驳回。

---

## 2. X 开发者条款的真正红线：是否经由官方接口

核查 X 官方开发者文档仓库（Developer Agreement / Developer Policy / Developer Guidelines）可见：

- 经由官方 API 进行集成与分析属于授权行为，在速率限制内做常规搜索与读取是被允许的，学术研究亦属于正当用途。
- 条款本身**并不禁止公开封装代码**；真正禁止的是：大规模再分发帖子内容（通常仅允许分享 Post ID）、共享或借用他人凭据、构建替代性 X 客户端/服务、绕过限流，以及浏览器自动化或网页抓取（触发永久封号）。
- 面向普通消费者的服务条款同样针对“未经同意的抓取”和“绕过技术限制”，而非禁止用户编写调用官方接口的工具。

参考来源：
- https://github.com/xdevplatform/docs/blob/HEAD/developer-terms/agreement.mdx
- https://github.com/xdevplatform/docs/blob/HEAD/developer-terms/policy.mdx
- https://github.com/xdevplatform/docs/blob/HEAD/developer-guidelines.mdx

---

## 3. Grok `x_search` 与 Grok Build 无头模式均属官方预期用法

- `x_search` 是 xAI 官方 Responses API 提供的**服务端托管工具**，并非由用户本机直接抓取 `x.com`。检索后端负责拉取帖子，查询构造、迭代筛选、阅读理解及带引用摘要由 Grok 模型完成。  
  https://docs.x.ai/developers/tools/x-search
- Grok Build 官方文档明确写道，无头模式（`grok -p`）**“非常适合脚本、自动化以及集成到其他应用中（ideal for scripts, automations, or integration into other apps）”**。  
  https://docs.x.ai/build/overview

---

## 4. Hermes 案例：所谓“授权”看接口而非产品白名单

2026 年 5 月，X 官方开发者账号（`@XDevelopers`）主动发布了用第三方开源 Agent 框架 Hermes Agent 搭配 X 官方 CLI `xurl` 接入 X API 的教程。Hermes 内置的 `x_search` 本质上与本技能相同——同样封装调用 xAI 官方 `x_search`（2026-05-16 合并，随 `v0.14.0` 发布，认证支持 SuperGrok / X Premium+ OAuth 或 `XAI_API_KEY`）。

同月 xAI 接连官宣与 Hermes、OpenClaw、OpenCode 的集成合作（`x.ai/news/grok-hermes`、`grok-openclaw`、`grok-opencode`），再结合 2026-02 上线的 X API 按量计费与 2026-06 推出的托管 X MCP，整体政策方向明显是将第三方 AI Agent 纳入官方接口生态。

同时对比 xAI 的 Acceptable Use Policy（2026-08-14 生效版）与 2026-06 旧版可以发现，核心条文从笼统限制自动化改写为仅限制 `unauthorized automated or non-human means`（增加了 **unauthorized** 限定），说明合规边界实际上是朝更清晰的“官方正规接口 vs 未授权爬虫”方向演进的。  
https://x.ai/legal/acceptable-use-policy

---

## 5. 与其他平台“禁第三方套壳”条款的对比及后续观察点

相比某些在消费者条款中明文禁止“通过第三方软件/其他 AI Agent 包装调用”的平台，目前 xAI 现行公开条款中并未见到同类排他限制，反而有多项官方合作背书。但政策可能随时间变化，建议长期关注以下 4 个信号：

1. 条款中是否新增禁止“第三方软件/外部 Agent 接入”的排他条文；
2. AUP 是否删除 `unauthorized` 限定词或改为仅限第一方官方客户端；
3. 官方是否明确禁止消费者订阅档将 `grok -p` 封装进其他 Agent；
4. 程序化调用是否被划入单独计费档位。

**最低风险路线**：如果追求条款解释空间最小、最稳妥的长期方案，建议直接使用 **`XAI_API_KEY`** 调用 xAI Responses API 的官方 `x_search`（API 条款明确允许开发者集成到自有应用与工作流中）。

---

## 6. 仍存的灰色地带与未核实项

- xAI AUP 并未对 `unauthorized` 给出穷举定义，平台保留单方面封禁裁量权——但无论直接用 Grok Build 还是经技能调用，均承担同等的平台裁量风险。
- Grok Build 与 X Premium 各档套餐的对应关系可能随官方产品调整而变动，使用前建议以 x.ai 最新套餐页为准。
- 调研时因环境限制，X 开发者条款内容通过官方 GitHub 文档源码核对而非直接抓取 `docs.x.com`。
- 本调研未涵盖特定司法辖区的专门法律审查。

---

## 总结

- SearXNG 下线 Twitter 引擎源于技术封锁与 API 收费，而非法律禁令。
- 只要满足 **走官方接口 + 用户自备凭据 + 严格只读 + 仅公开代码不分发数据** 四项原则，自制并开源 X 搜索技能处于正常合规路径内。
