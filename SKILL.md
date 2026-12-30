---
name: grok_x_search
description: 通过本地 Grok Build CLI（1.x 独立版）内置的只读 x_search 工具搜索 X（原 Twitter）公开帖子、评论、引用与实时舆情。Search public X (Twitter) posts, reactions, replies, and quotes via standalone 1.x Grok Build CLI's read-only x_search tool.
---

# X 实时搜索技能（基于 Grok Build CLI）

## 适用场景与边界

- **使用本技能**：当用户想了解 **X（原 Twitter）平台上的实时讨论、公开帖子、用户反响、引用转发或一手动态** 时触发（例如：某产品发布后的评价、自己推文的评论与引用、某热点事件在 X 上的风向、追踪指定账号近期发言）。
- **不要使用本技能**：
  - 检索普通网页、官方文档或新闻站点：优先使用 Agent 自带的网页搜索工具。
  - 检索 Instagram / Facebook / Threads：优先使用 Muse 自带的社交搜索工具。
  - 执行任何写操作（发帖、回复、点赞、转推、关注、私信）：**绝对禁止**，本技能严格只读。

## 环境前提与关键事实

- **禁止使用 Grok Build 2.x（unified 合并版）—— 2.x 不支持本技能的 X 搜索。**
  - 2.x unified 渠道（如 2.0.1 预览版、2.0.5 正式版，以及近期 Cursor CLI 拉取的合并版本）已与 Cursor 平台合并：登录改走 `cursor.com`，不会继承 1.x 的 `grok.com` 会话，且工具归属 `cursor` 命名空间。
  - 实测结论（2026-12-01）：同一账号登录 2.0.5 后调用 XSearch 会报错 `"X search is not available for this account."`；原因是 1.x 的 `x_search` 走 Grok 账号自身权益，而 2.x 合并版在 Cursor 侧判定权益导致缺失。
  - **务必停留在 1.x 独立版 CLI**（`1.0.97` 实测正常），不要在自动更新时迁移至 unified 渠道。
- **CLI 路径**：Grok Build CLI 默认安装于 `~/.grok/bin/grok`。通过 Shell 调用前务必先补齐 PATH：
  ```bash
  export PATH="$HOME/.grok/bin:$PATH"
  ```
- **缺失时安装**：如果本机尚未安装 `grok`，使用 x.ai 官方安装脚本安装；执行前先检查脚本内容，确认其仅向用户主目录写入文件。
- **每次搜索前先做轻量自检**：
  - 可直接运行本仓库自带的自检脚本 `bash scripts/check-grok-x.sh`（英文输出可加 `--lang en`，不消耗订阅额度，自动核查 CLI 是否安装、是否为 1.x 独立版、以及登录态）。
  - 或手动运行 `grok --version` 与 `grok models`：
    - 已登录：输出包含 `You are logged in with grok.com` 及可用模型列表。
    - 未登录 / 会话过期：输出 `You are not authenticated`，此时直接搜索会报错 `Not signed in`。

## 首次登录流程

- 仅在**用户在场且准备就绪**时，在后台启动设备码登录（设备码有时效，不要提前空跑）：
  ```bash
  export PATH="$HOME/.grok/bin:$PATH"
  grok login --device-code
  ```
- 将命令输出的 **验证链接（URL）** 和 **一次性设备码（Code）** 发给用户，由用户在自己的浏览器/设备上用自己的 X 账号完成授权。
- **安全红线**：
  - 绝不向用户索要、接收或代为输入 X 账号密码、两步验证码或恢复码。
  - 绝不读取、打印、上传或泄露 `~/.grok/auth.json` 的任何内容。
- 等待登录进程明确返回成功后，再用 `grok models` 复核一次，确认已登录再执行搜索。

## 会话过期后的恢复

- Grok Build 登录态不是永久有效的，会话周期性过期属于正常现象，不要误判成环境损坏。
- 每次搜索前用 `grok models` 检查状态：若显示 `You are not authenticated`（或搜索报 `Not signed in`），即按上述同样的 `grok login --device-code` 流程让用户重新扫码/打开链接授权，完成后用 `grok models` 复核再重试搜索。

## 账号 `x_search` 可用性探针（服务端灰度排查）

部分账号即使正确安装了 1.x CLI 并登录成功，托管工具 `x_search` 也可能未向模型开放（已知服务端按账号/套餐维度的灰度限制）：

- 实测记录：SuperGrok、X Premium 及合并订阅账号均有受影响案例（CLI 1.0.70–1.0.106），而同一版本在已放行的 X Premium 账号（默认模型 `grok-4.7`）上正常工作；免费档账号（无 SuperGrok / X Premium，CLI 1.0.112）也出现过 `NO_X_SEARCH_TOOL`，免费档大概率不含托管 `x_search`。
- **排查前先跑一次最小探针**（也可直接执行 `bash scripts/check-grok-x.sh --probe`）：
  ```bash
  export PATH="$HOME/.grok/bin:$PATH"
  grok --no-subagents --max-turns 3 --reasoning-effort low -p "Use your built-in x_search tool to find 1 recent public post on X about xAI. Read-only only, no write actions. If you do not have a built-in X search tool available, reply with exactly: NO_X_SEARCH_TOOL"
  ```
- **遇到 `NO_X_SEARCH_TOOL` 立刻停止**：不要反复换提示词重试，也不要折腾本地配置文件。
- **已验证无效的死胡同（切勿浪费时间尝试）**：
  - `search_tool` / `use_tool` 仅作用于本地 MCP 工具（`server__tool` 格式），无法触达服务端托管的 `x_search`。
  - 会话元数据里显示 `x_keyword_search` / `x_semantic_search` 已启用，不代表模型可以调用它们。
  - 传入 `--tools x_search` 或修改配置/环境变量，目前均无法强制出现托管工具。
- **警惕幻觉命令陷阱**：如果在提示词里硬逼模型使用 `x_search`，没有该工具的模型可能会编造一条名为 `x_search` 的 Shell 命令并弹出权限审批请求。这并非工具被拦截，而是模型幻觉——**绝对不要批准执行**。
- **如实汇报并切换兜底**：明确告知用户当前账号/套餐未获服务端放行（可在仓库 [Issues](https://github.com/0xkaka/Muse-x-search/issues) 记录 CLI 版本、模型与订阅类型），并改走下文兜底方案，绝不捏造帖子。

## 执行只读搜索

- 针对用户的单个明确问题，使用如下无头模式执行一次收敛搜索（实测单次约 26 秒）：
  ```bash
  export PATH="$HOME/.grok/bin:$PATH"
  grok --no-subagents --max-turns 6 --reasoning-effort low -p "<prompt>"
  ```
- 构造 `<prompt>` 时必须同时满足以下 6 条要素：
  1. **限定工具**：明确要求使用内置 X 搜索（`x_search`）；若用户只要 X 讨论，明确要求跳过普通网页搜索。
  2. **限定范围**：写清核心主题、产品名、账号（`@handle`）或话题标签（`#hashtag`），用户关心时效时必须给出明确日期区间（如 `2026-12-20 至 2026-12-31`）。
  3. **严格只读禁写**：白纸黑字禁止一切写操作（禁止发帖、回复、点赞、转推、引用转发、关注、私信），声明本次任务严格只读。
  4. **限定输出结构**：要求返回有上限的代表性帖子（例如 5–12 条），每条必须包含：发布时间、作者 `@handle`、简短摘要，以及原始 `https://x.com/...` 链接。
  5. **禁止编造**：明确要求“找不到就直接回答未找到，严禁虚构帖子、账号、互动数据或链接”。
  6. **输出语言**：要求使用用户当前的交流语言（中文用户默认用简体中文总结，保留原帖关键术语与直链）。

### 中文搜索 Prompt 推荐模板

```text
请仅使用你内置的 X 搜索工具（x_search）检索 X（Twitter）上的公开帖子，不要执行普通网页搜索。
本次任务严格只读，严禁任何写操作（禁止发帖、回复、点赞、转推、关注或私信）。
如果你当前没有可用的内置 X 搜索工具，请直接只回复 NO_X_SEARCH_TOOL，不要编造命令或结果。

检索主题：<关键词 / 产品名 / @账号 / #标签>
时间范围：<YYYY-MM-DD 至 YYYY-MM-DD>

请整理最具代表性的 8–10 条公开帖子（含高互动原帖、引用与关键回复），按时间倒序或影响力排序，每条包含：
- 发布日期与时间
- 作者账号（@handle）
- 一两句简体中文要点摘要（注明互动量仅作检索当时参考）
- 原始帖子链接（https://x.com/...）

如果检索不到相关公开帖子，请如实回复“未找到相关公开帖子”，严禁臆造任何内容。最后用简体中文给出 3 条以内的核心舆情结论。
```

### English Read-Only Prompt Template（英文检索推荐模板）

```text
Use ONLY your built-in X search tool (x_search) to search public posts on X (Twitter). Skip general web search.
This task is strictly read-only. Do NOT perform any write actions (no posting, replying, liking, reposting, following, or DMing).
If you do not have a built-in X search tool available, reply with exactly: NO_X_SEARCH_TOOL (do not invent shell commands or posts).

Topic: <keywords / product / @handle / #hashtag>
Date range: <YYYY-MM-DD to YYYY-MM-DD>

Return 8-10 representative public posts (including notable original posts, quotes, and replies). For each post include:
- Date and time
- Author handle (@handle)
- 1-2 sentence summary in English (note counts are as of retrieval)
- Direct post URL (https://x.com/...)

If no matching public posts are found, honestly answer "not found" instead of inventing posts. End with up to 3 concise takeaway bullets.
```

- **结果留档**：若检索报告有复盘价值（如版本发布舆情、竞品监控），将完整结果保存至当前工作区的 Markdown 文件中，方便用户查阅与追溯。

## 协作与成本控制

- **合并操作**：可将版本检查、登录状态检查合并在一次 Shell 调用中完成，减少用户重复点审批的打扰。
- **珍惜额度**：搜索会消耗用户的 Grok 订阅额度，应保持**低频、窄范围、低推理强度（`--reasoning-effort low`）**，避免宽泛高频轮询。
- **默认模型优先**：除非用户主动指定模型，否则保持默认模型（更便宜的快速模型在 `x_search` 效果上未经充分验证）。
- **引用规范**：将搜到的帖子明确标注为第三方观点并归属到对应 `@handle`，只摘录简短片段并附原帖链接；重要决策前务必提醒用户点开原链核实。
- **网络环境**：如用户处于代理/VPN 环境，沿用当前终端既有代理配置即可，不要私自关闭或篡改用户系统网络设置。

## 兜底方案

- 当 Grok Build CLI 会话过期且用户暂不便扫码续期，或账号侧未开放托管 `x_search` 时，可优先切换到用户本机已配置好的其他 `x_search` 通道（例如已绑定 xAI 凭据的 Hermes Agent）。
- 也可作为备选告知用户：使用按量付费的 **`XAI_API_KEY`** 直连 xAI Responses API 的官方 `x_search` 工具（在启用前先向用户确认费用预期，并在本地实测验证通过后再作为正式依赖）。
