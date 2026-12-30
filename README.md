# Muse-x-search（Grok X 实时搜索中英双语技能包）

> **简体中文** | **[English](README.en.md)**

> 给 **Muse** 及支持 `SKILL.md` 的 AI Agent 接入 **X（原 Twitter）公开帖子实时搜索能力** 的中英双语技能包，内置提示词防幻觉护栏、1.x 版本防误升校验与零额度一键自检脚本。

Muse 默认的社交搜索只覆盖 Instagram、Facebook 和 Threads，并不支持 X。本技能通过本地调用 xAI 编程助手 **Grok Build CLI（1.x 独立版）** 内置的只读工具 `x_search`，让你的 AI Agent 直接检索 X 上的真实讨论、引用和评论，**无需单独购买昂贵的 X 官方 API 套餐**。

---

## 核心特性

- **直取 X 一手真实反响**：自动拉取公开热帖、引用与回复，附带发布时间、作者 `@handle`、中文摘要与原帖直链。
- **严格只读护栏**：所有搜索模板强制禁止发帖、回复、点赞、转推、关注等任何写操作，专用于舆情调研与信息检索。
- **免额外 X API 合约**：直接复用现有的 Grok Build 订阅额度（SuperGrok / X Premium 系列套餐，或按量付费的 `XAI_API_KEY`）。
- **多 Agent 通用**：根目录同时保留 `skill.yaml` 与标准 `SKILL.md`，**Muse 可一键导入**，Claude Code、Antigravity、Codex、OpenClaw 等支持 `SKILL.md` 的 Agent 也能直接使用。
- **内置一键环境自检脚本**：自带 [`scripts/check-grok-x.sh`](scripts/check-grok-x.sh)，一行命令即可排查是否误装 2.x 合并版、登录态是否有效，以及（可选 `--probe`）验证当前账号是否获服务端放行 `x_search`。

---

## 前置要求

| 项目 | 说明 |
| :--- | :--- |
| **AI Agent 环境** | Muse（带 Shell 执行权限的 VM/本机），或其他支持 `SKILL.md` + Shell 的 AI Agent |
| **Grok Build CLI** | **必须为 1.x 独立版**（如 `1.0.97`），通过 x.ai 官方安装脚本安装到 `~/.grok/bin/grok` |
| **可用账号 / 凭据** | 支持 Grok Build 的订阅账号（SuperGrok / X Premium 系列，具体以官方最新权益为准），或 `XAI_API_KEY` |

> **⚠️ 重要版本提醒：千万不要升级到 Grok Build 2.x（unified 合并版）**  
> 2.x unified 版本（如 `2.0.1`、`2.0.5` 及部分 Cursor CLI 合并渠道）改走了 `cursor.com` 鉴权体系，不会继承 1.x 的 `grok.com` 登录态，且调用 XSearch 会直接报错 `"X search is not available for this account."`。请务必停留在 **1.x 独立版 CLI**。

---

## 安装方法

### 方式一：Muse 一键安装（推荐）

直接把本仓库地址发给 Muse，让它安装即可：

```text
请帮我安装这个自定义技能：https://github.com/0xkaka/Muse-x-search
```

### 方式二：Muse 手动安装

将本仓库中的 `SKILL.md`、`skill.yaml`（以及可选的 `scripts/`）放到 Muse 的自定义技能目录：

```bash
mkdir -p ~/workspace/custom-skills/grok_x_search
git clone --depth 1 https://github.com/0xkaka/Muse-x-search.git ~/workspace/custom-skills/grok_x_search
```

### 方式三：其他支持 `SKILL.md` 的 AI Agent（Claude Code / Antigravity / Codex 等）

将本仓库克隆到对应工具的技能目录（例如 `~/.agents/skills/grok-x-search` 或你的工作区技能目录），Agent 会自动识别根目录的 `SKILL.md`（含 YAML frontmatter）。

### 首次登录授权

首次使用需要完成一次 Grok Build 设备码登录：
1. Agent 会在你在场时启动 `grok login --device-code`。
2. 你在自己的浏览器打开输出链接并输入设备码，用自己的 X 账号确认授权。
3. 凭据仅保存在你自己的本机环境（`~/.grok/auth.json`），技能严禁读取、打印或外传凭据。

---

## 一键自检工具（新增增强）

使用前建议先跑一次内置自检脚本：

```bash
# 1. 免费体检（0 额度消耗）：检查 CLI 安装、是否误装 2.x、以及当前登录态（加 --lang en 可切英文输出）
bash scripts/check-grok-x.sh

# 2. 完整探针（消耗 1 次低强度查询）：额外实测当前账号是否已开放托管 x_search 工具
bash scripts/check-grok-x.sh --probe
```

脚本退出码语义清晰，Agent 和人工排错都能直接判断：
- `0`：环境与登录态正常（加上 `--probe` 时表示 `x_search` 探针已确认可用）
- `1`：未检测到 `grok` CLI
- `2`：检测到不兼容的 Grok Build `2.x` 合并版
- `3`：未登录或会话已过期（需重新 `grok login --device-code`）
- `4`：账号侧未暴露托管 `x_search`（返回 `NO_X_SEARCH_TOOL`）或探针失败

---

## 日常怎么用

装好后直接用大白话吩咐 Agent 就行：

- “帮我查一下最近 3 天 X 上对 `某某产品` 的真实评价，只要 X 讨论，只读。”
- “收集一下我上周发的那条推文下面有哪些引用转发和高质量评论。”
- “`某某开源项目` 刚发布，看看 X 上开发者都在吐槽什么问题。”
- “追踪一下 `@某个账号` 这周在 X 上重点发了什么内容，给我中文要点和原帖链接。”

### 真实运行示例

**提问**：*“查一下 2026-11-17 以来 X 上关于 `@0xjackkk` 发布的「万人机场爆改静态家宽 IP / homeport」长文的反响与互动数据。只用 X 搜索，严格只读。”*

**输出节选**（单次收敛检索约 26 秒，互动数据为抓取当时实测值）：

> **2026-11-17 17:09 · @0xjackkk（贝吉塔Again™）**  
> 发布 X 长文《别当冤大头！教你把万人机场，爆改成私人独享纯净家宽 IP（月不到 10 块，Claude 防封防 KYC 终极方案）》，分享了「普通机场前置中转 + 0.7U/月 静态住宅 IP 落地」的链式代理方案，并开源了支持 Mac / 安卓 / iPhone 的一键分流规则库 `0xkaka/homeport`。获 **1,834 赞、177 转推、120 回复、3,516 收藏、约 25 万浏览**。  
> https://x.com/0xjackkk/status/2122618130027684101

同一次检索还会按同样结构（时间 + `@handle` + 简短摘要 + 原帖直链）汇总评论区与引用动态，包括读者的实测截图反馈、IP 纯净度检测工具与地区节点问答，以及后续跟进的引用说明。

---

## 常见问题与排错速查

| 现象 / 报错 | 原因 | 解决办法 |
| :--- | :--- | :--- |
| `You are not authenticated` 或搜索报 `Not signed in` | Grok Build 登录态过期（属常态，并非配置损坏） | 让 Agent 重新运行 `grok login --device-code`，你在自己设备上重新授权后重试 |
| `X search is not available for this account.` | 误装或自动更新到了 **Grok Build 2.x（unified）** | 切回独立版 **1.x CLI**（`1.0.97` 实测可用），关闭向 unified 渠道的迁移 |
| Agent 说没有 X 搜索工具，或报 `'x_search' is not a valid MCP tool name` | 服务端按账号/套餐维度灰度限制（免费档大概率不开放，部分订阅账号也可能受影响） | 先跑 `bash scripts/check-grok-x.sh --probe` 确认；若返回 `NO_X_SEARCH_TOOL`，**勿折腾本地配置**，也别放行模型编造的 `x_search` Shell 命令；可改用 `XAI_API_KEY` 方案或在 [Issues](https://github.com/0xkaka/Muse-x-search/issues) 记录你的 CLI 版本/模型/套餐 |
| `grok: command not found` | 尚未安装 CLI，或 `~/.grok/bin` 未加入 `PATH` | 用官方安装脚本安装，并在命令前加 `export PATH="$HOME/.grok/bin:$PATH"` |
| 搜索返回“未找到” | Grok 遵循防幻觉原则不会编造帖子 | 适当放宽关键词、扩大日期区间，或核对产品名/`@handle`/标签拼写 |
| 搜索偏慢 | 范围太宽会导致模型多次翻找（窄范围实测约 26 秒） | 缩小主题关键词并加上明确起止日期 |

---

## 使用规范与注意事项

1. **额度与频率**：搜索消耗你自己的 Grok Build 订阅额度，建议低频、收敛主题并指定日期区间。
2. **凭据隔离**：仅使用自己的账号与订阅，绝不与他人共享凭据或泄露 `~/.grok/auth.json`。
3. **只读合规**：仅用于公开信息调研，严禁用于发帖、回复、点赞、刷量、关注等自动化写操作。
4. **二次核实**：结果由 Grok 检索并总结生成，做重要判断或二次引用前请务必点击原帖链接核对原文，并注明出处与链接。

---

## 延伸阅读（中英双语完整版）

- [X / xAI 条款合规调研与公开判断（2026-11-02）](docs/terms-research.md)（[English](docs/terms-research.en.md)）：完整梳理 SearXNG 为何下线 Twitter 引擎、X 开发者条款边界、xAI 官方 `x_search` / Hermes 案例以及与第三方禁令的对比分析。
- [番外实测：在 Muse VM 中折腾 SearXNG / RustXNG 的对比记录](docs/findings.md)（[English](docs/findings.en.md)）：为什么自建元搜索引擎替代不了 X 搜索，以及日常搜索的工具分工结论。

---

## 开源许可

- 维护者：[@0xjackkk](https://x.com/0xjackkk) / [0xkaka](https://github.com/0xkaka)
- 开源协议：**MIT License**（详见 [LICENSE](LICENSE)）。
