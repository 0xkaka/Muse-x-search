# Muse-x-search (Grok Build X Search Skill — Bilingual CN/EN)

> **[简体中文](README.md)** | **English**

A lightweight, read-only bilingual skill (CN/EN) that adds **real-time X (formerly Twitter) public post search** to **Muse** and any `SKILL.md`-compatible AI Agent (Claude Code, Antigravity, Codex, OpenClaw, etc.), featuring strict anti-hallucination guardrails, standalone 1.x version protection, and a built-in zero-quota diagnostic script.

Out of the box, Muse's social search covers Instagram, Facebook, and Threads — but not X. This skill invokes xAI's **Grok Build CLI (standalone 1.x)** locally and uses its built-in hosted `x_search` tool to retrieve real X posts, replies, and quotes — **without buying a separate X API contract**.

---

## Highlights

- **Real reactions from X**: Pulls trending public posts, quotes, and replies with timestamps, `@handle`, concise summaries, and direct `https://x.com/...` URLs.
- **Strictly read-only by design**: Prompt templates explicitly forbid every write action (posting, replying, liking, reposting, following, or DMing).
- **No separate X API plan required**: Runs within your existing Grok Build subscription allowance (SuperGrok / X Premium family plans, or a pay-as-you-go `XAI_API_KEY`).
- **Works across AI Agents**: Includes both `skill.yaml` (for one-click Muse installation) and a standard `SKILL.md` with YAML frontmatter for Claude Code, Antigravity, Codex, OpenClaw, and other agents.
- **Built-in diagnostic helper**: Run [`scripts/check-grok-x.sh`](scripts/check-grok-x.sh) (`--lang en`) to verify CLI installation, detect incompatible 2.x unified builds, check authentication state (zero quota), and optionally run a `--probe` check for account-side `x_search` availability.

---

## Requirements

| Requirement | Details |
| :--- | :--- |
| **AI Agent environment** | Muse (with shell access), or any AI Agent supporting `SKILL.md` + shell execution |
| **Grok Build CLI** | **Standalone 1.x CLI required** (e.g. `1.0.97`), installed to `~/.grok/bin/grok` via x.ai's official installer |
| **Account / Credentials** | An account eligible for Grok Build (SuperGrok / X Premium family plan — check x.ai's latest plan terms), or an `XAI_API_KEY` |

> **⚠️ Critical version warning: Do NOT upgrade to Grok Build 2.x ("unified" builds)**  
> Grok Build 2.x unified builds (`2.0.1`, `2.0.5`, and Cursor-merged channels) authenticate through `cursor.com`, do not carry over 1.x `grok.com` sessions, and fail XSearch with `"X search is not available for this account."`. Stay on **standalone 1.x CLI**.

---

## Installation

### Option 1: One-click install in Muse (Recommended)

Send this repository URL directly to Muse:

```text
Please install this custom skill: https://github.com/0xkaka/Muse-x-search
```

### Option 2: Manual install in Muse

Clone the repository into Muse's custom skills directory:

```bash
mkdir -p ~/workspace/custom-skills/grok_x_search
git clone --depth 1 https://github.com/0xkaka/Muse-x-search.git ~/workspace/custom-skills/grok_x_search
```

### Option 3: Other `SKILL.md`-compatible AI Agents (Claude Code / Antigravity / Codex / OpenClaw)

Clone this repository into your agent's skills directory (for example, `~/.agents/skills/grok-x-search` or your workspace skills folder). The agent will pick up `SKILL.md` automatically.

### First-time sign-in

On first use, authorize Grok Build once via device code:
1. When you are ready, your agent starts `grok login --device-code`.
2. Open the printed URL on your own device, enter the device code, and approve with your own X account.
3. Credentials stay strictly on your local machine (`~/.grok/auth.json`). The skill and diagnostic script never read, print, or transmit `auth.json`.

---

## Diagnostic Helper Script

Before searching, run the built-in read-only checker:

```bash
# 1. Free health check (0 quota): checks CLI install, 1.x vs 2.x version, and login state
bash scripts/check-grok-x.sh --lang en

# 2. Full probe (uses 1 low-effort query): verifies whether hosted x_search is exposed to your account
bash scripts/check-grok-x.sh --lang en --probe
```

Exit codes are machine-readable for both humans and agents:
- `0`: Ready (with `--probe`, confirmed hosted `x_search` returned a real `x.com` URL)
- `1`: `grok` CLI not found
- `2`: Unsupported Grok Build `2.x` / unified build detected
- `3`: Not signed in or session expired (run `grok login --device-code`)
- `4`: Hosted `x_search` not exposed to this account (`NO_X_SEARCH_TOOL`) or probe failed

---

## Usage Examples

Once installed, ask your agent in plain English (or Chinese):

- "Check reactions on X to `<product>` over the last 3 days. X search only, read-only."
- "Collect notable quotes and replies to the post I published last week on X."
- "How was the `<announcement>` received on X? Give me key takeaways and direct post URLs."
- "Summarize what `@handle` posted on X this week."

### Sample Output

**Prompt**: *"Check X reactions and engagement for `@0xjackkk`'s guide on turning a shared proxy into a clean static residential IP (`homeport`) published on 2026-11-17. X search only, read-only."*

**Excerpt** (single scoped run took ~26 seconds; counts reflect time of retrieval):

> **2026-11-17 17:09 (UTC+8) · @0xjackkk (贝吉塔Again™)**  
> Published an X Article detailing how to chain a low-cost shared proxy with a clean $0.7/mo static residential IP to prevent Claude bans and KYC prompts, alongside the open-source multi-platform rule repo `0xkaka/homeport` (Mac / Android / iOS). **1,834 likes, 177 reposts, 120 replies, 3,516 bookmarks, ~250k views**.  
> https://x.com/0xjackkk/status/2122618130027684101

The same run also summarizes notable replies and quote posts in the same timestamp / `@handle` / summary / URL format — including user test screenshots, IP-purity checker & regional node Q&As, and follow-up quotes.

---

## Troubleshooting

| Symptom / Error | Cause | Fix |
| :--- | :--- | :--- |
| `You are not authenticated` or `Not signed in` | Grok Build session expired (normal periodic expiry) | Run `grok login --device-code` while present, approve on your device, and retry |
| `X search is not available for this account.` | Upgraded to **Grok Build 2.x (unified)** | Switch back to **standalone 1.x CLI** (e.g. `1.0.97`) and do not migrate to the unified channel |
| Agent says it has no X search tool, or `'x_search' is not a valid MCP tool name` | Account/plan-level server-side gating (free tier likely excluded; some paid accounts also affected) | Run `bash scripts/check-grok-x.sh --lang en --probe`. If it reports `NO_X_SEARCH_TOOL`, stop debugging local config and never approve a hallucinated `x_search` shell command. Log your CLI version/model/plan in [Issues](https://github.com/0xkaka/Muse-x-search/issues) or use an `XAI_API_KEY` fallback |
| `grok: command not found` | CLI not installed, or `~/.grok/bin` not on `PATH` | Install via x.ai's official installer and prefix commands with `export PATH="$HOME/.grok/bin:$PATH"` |
| Search returns nothing | Grok refuses to fabricate posts when nothing matches | Broaden keywords, widen the date range, or check handle/hashtag spelling |
| Search feels slow | Broad topics trigger multiple search rounds (~26s for scoped queries) | Narrow the topic and include an explicit date range |

---

## Rules of Use

1. **Respect quota**: Searches draw from your Grok Build subscription pool; prefer scoped, low-frequency queries with `--reasoning-effort low`.
2. **Keep credentials private**: Use your own account and subscription; never share credentials or expose `~/.grok/auth.json`.
3. **Read-only only**: Never use this skill for automated posting, replying, liking, reposting, or following.
4. **Verify original posts**: Outputs are AI-generated summaries; always open the original `x.com` URL before making important decisions and credit the author when quoting.

---

## Further Reading

- [X / xAI Terms Review & Publication Decision (2026-11-02)](docs/terms-research.en.md) ([中文版](docs/terms-research.md)) — Why SearXNG dropped its Twitter engine, X Developer Policy boundaries, official `x_search` / Hermes precedents, and compliance guardrails.
- [Side Quest: Testing SearXNG / RustXNG in a Muse VM](docs/findings.en.md) ([中文版](docs/findings.md)) — Why self-hosted metasearch cannot replace X search and how to divide search tasks.

---

## License

- Maintainer: [@0xjackkk](https://x.com/0xjackkk) / [0xkaka](https://github.com/0xkaka)
- Licensed under the **MIT License** ([LICENSE](LICENSE)).
