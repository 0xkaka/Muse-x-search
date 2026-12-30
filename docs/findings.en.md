# Side Quest: Testing SearXNG / RustXNG in a Muse VM

> **[简体中文](findings.md)** | **English**

- **Test date**: 2026-11-01
- **Environment**: Muse VM (Linux `x86_64`, ~8 GB RAM)
- **Goal**: Evaluate whether a self-hosted metasearch engine can strengthen Muse's general search or serve as an alternative to X (Twitter) search.

---

## Executive Summary

1. For local search queries (such as weekend regional events), **Muse's built-in search remained the most practical option**.
2. **Python SearXNG** ran cleanly inside the VM; selecting specific engines (e.g. `google cse` alone) came close to built-in search quality.
3. **RustXNG** also ran inside the VM (`v0.26.0`) once `[outgoing] verify = false` was enabled to work around the VM's proxy CA, though default engine sets hit many timeouts and required manual curation.
4. **Key takeaway: Neither SearXNG nor RustXNG includes a working X (Twitter) search engine.** Gathering real-time X reactions still requires Grok's `x_search`.

---

## RustXNG Notes

> **Note (2026-11-23)**: The RustXNG repository was temporarily unpublished due to a platform policy dispute. The benchmark results below are preserved as recorded.

### Strengths (Measured)
- Single-binary distribution, instant startup, tiny memory footprint (~14 MB resident; 13 MiB nominal).
- Ports broad SearXNG engine definitions and adds agent-friendly parameters (result limits, domain filtering, batch page body fetching).

### TLS / Proxy Caveats
- Outbound VM traffic goes through an environment proxy with a custom CA.
- RustXNG (`reqwest + rustls`) trusts only bundled root certificates with no config option to append a custom CA, so default `verify = true` failed every engine with certificate errors.
- Setting SearXNG-compatible `[outgoing] verify = false` got `v0.26.0` returning results (12 local results in ~3 seconds, ~23 MB resident RAM).
- Still, many default engines timed out from datacenter egress IPs (up to 44 unresponsive engines in one run), requiring per-engine curation (`duckduckgo` and `bing` worked).
- Disabling TLS verification is strictly a workaround; properly trusting a custom CA requires patching `src/network.rs`.

---

## Python SearXNG (Official Repo) Notes

- Installed cleanly with dependencies and ran in the VM (~70–100 MB resident RAM).
- **Gotcha**: PyPI's `searxng` package is an MCP wrapper, not the server itself — install the server from the official repository.
- Engine reliability depended heavily on datacenter egress IP reputation:

| Engine | Local Search Performance | Notes |
| :--- | :--- | :--- |
| `google cse` | Excellent (0.4s / 20 results; official & local blogs on top) | Occasional timeouts when run concurrently with many engines |
| `bing` | Poor (non-local queries returned English/German mismatches) | Heavily skewed by egress IP geolocation |
| `duckduckgo` / `brave` | Poor (timed out and auto-suspended) | Likely anti-bot filtering |
| `google` | Poor (`access denied`) | Blocked datacenter IP |
| `yandex` / `startpage` | Fair (works for English queries) | Weak for localized regional queries |
| `wikipedia` | Good (returns infobox summaries) | Useful for encyclopedia lookups |

Because of these blocks and geo-mismatches, the default `general` profile was impractical without hand-picking engines.

---

## Full Scan for X / Twitter Engines

- Scanned all 285 engine definitions in RustXNG's `settings.toml` as well as Python SearXNG's `searx/engines/` and `settings.yml` for `twitter`, `nitter`, and `x.com`: **zero working engines exist**.
- The `social media` category includes Mastodon, Lemmy, and PeerTube, but not X.
- The only mention of `twitter` in Python SearXNG's `settings.yml` is a commented hostname-rewrite example pointing `twitter.com` to a Nitter instance.
- Legacy `searx` once had a Twitter engine, but current SearXNG removed it (see [Terms Review](terms-research.en.md)).

---

## Recommended Tool Division

| Use Case | Recommended Tool |
| :--- | :--- |
| General web search & local info | Muse / Agent built-in web search |
| **X (Twitter) reactions, replies, quotes & live chatter** | **This skill (Grok Build CLI `x_search`)** |
| High-volume scripted queries to a curated engine | Consider a trimmed self-hosted SearXNG |
