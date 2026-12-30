# 番外实测：在 Muse VM 中测试 SearXNG / RustXNG 的对比记录

> **简体中文** | **[English](findings.en.md)**

- **测试日期**：2026-11-01
- **测试环境**：Muse VM（Linux x86_64，约 8GB 内存）
- **测试目的**：评估自建元搜索引擎能否增强 Muse 的常规检索能力，以及能否作为 X（Twitter）搜索的替代方案。

---

## 核心结论

1. 对于本地生活类常规搜索（例如周末线下活动信息），**Muse 自带的默认搜索最为实用**。
2. **Python 版 SearXNG** 可以在 VM 内顺利跑起来，挑选特定引擎（例如单开 `google cse`）时，结果质量接近默认搜索。
3. **RustXNG** 在配置 `[outgoing] verify = false`（关闭证书校验）后同样可在 VM 内运行（`v0.26.0` 实测通过），但默认引擎组合大量超时，投入实用仍需逐一筛选引擎。
4. **最关键的结论：无论是 SearXNG 还是 RustXNG，均不存在可用的 X（Twitter）搜索引擎。** 想调研 X 上的实时舆情与一手反响，依然需要通过 Grok 的 `x_search`。

---

## RustXNG 实测

> **附注（2026-11-23）**：RustXNG 开源仓库曾因平台政策原因暂时下线，以下数据完整保留首次实测时的记录。

### 优点（实测）
- 单文件二进制分发，部署极快、瞬时启动，常驻内存仅约 **14MB**（标称 13MiB）。
- 移植了大量 SearXNG 引擎定义，并面向 AI Agent 增加了返回条数限制、域名过滤、正文批量抓取等参数。

### 证书校验与代理坑点
- Muse VM 的出站流量经过环境代理，涉及自定义 CA 证书校验。
- RustXNG 底层采用 `reqwest + rustls`，默认只信任内置根证书，无法直接追加系统自定义 CA，因此默认 `verify = true` 会导致所有引擎报证书错误。
- 将 SearXNG 兼容项 `outgoing.verify` 设为 `false` 后，在 `v0.26.0` 上实测可以正常返回结果（本地活动搜索 12 条耗时约 3 秒，常驻内存约 23MB）。
- 但默认配置下从数据中心出口 IP 请求时大量引擎无响应（曾出现 44 个引擎超时），需要手动筛选引擎与超时参数（实测 `duckduckgo` 和 `bing` 可用）。
- 关闭校验仅属于临时权宜之计；若要正式信任自定义 CA，需要修改源码 `src/network.rs` 的客户端构建逻辑加载根证书。

---

## Python 版 SearXNG（官方源码部署）实测

- 可完整安装依赖并在 VM 内正常运行，常驻内存约 **70–100MB**。
- **避坑提醒**：PyPI 上的 `searxng` 包只是 MCP 包装器而非服务本体，服务端本体需从官方仓库拉取安装。
- 各搜索引擎的可用性极度依赖出口 IP 质量（以下为数据中心 IP 实测）：

| 引擎 | 本地生活搜索表现 | 备注 |
| :--- | :--- | :--- |
| `google cse` | 极佳（0.4 秒 / 20 条，官网与本地博客靠前） | 多引擎并发时偶发超时 |
| `bing` | 差（本地语种查询返回英德无关结果） | 受出口 IP 地域判定影响明显 |
| `duckduckgo` / `brave` | 差（超时后被自动熔断禁用） | 疑似触发反爬虫风控 |
| `google` | 差（直接 `access denied`） | 机房 IP 拦截 |
| `yandex` / `startpage` | 一般（英文查询可用） | 非英文本地查询偏弱 |
| `wikipedia` | 良好（返回 infobox 摘要） | 适合百科词条查询 |

默认 `general` 组合因上述风控与地域错配几乎不可直接投入使用，必须手工精选引擎。

---

## 全量扫描：是否存在 X / Twitter 引擎

- 对 RustXNG 的 `settings.toml`（285 个引擎定义）以及 Python 版 SearXNG 的 `searx/engines/` 与 `settings.yml` 按关键词 `twitter` / `nitter` / `x.com` 做全量扫描：**无任何可用引擎**。
- `social media` 分类下仅包含 Mastodon、Lemmy、PeerTube 等平台，不含 X。
- Python 版 `settings.yml` 中提到 `twitter` 的唯一位置，只是主机名重写插件里“将 `twitter.com` 链接改写为 Nitter 实例”的注释示例。
- 旧版 `searx` 曾有 Twitter 引擎，但现行 SearXNG 已移除（原因见 [合规调研文档](terms-research.md)）。

---

## 最终工具分工建议

| 需求类型 | 推荐方案 |
| :--- | :--- |
| 常规网页检索、本地信息查询 | Muse / Agent 自带网页搜索 |
| **X（Twitter）舆情、评论、引用与一手动态** | **本仓库技能（Grok Build CLI 的 `x_search`）** |
| 大批量固定格式查询或定向引擎轮询 | 再考虑自建精简版 SearXNG |
