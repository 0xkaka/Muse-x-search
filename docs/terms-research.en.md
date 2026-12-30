# X / xAI Terms Review & Publication Decision (2026-11-02)

> **[简体中文](terms-research.md)** | **English**  
> **Disclaimer**: This document summarizes publicly available terms and sources for engineering reference and is not legal advice.

- **Review date**: 2026-11-02
- **Scope**: Whether building and open-sourcing this skill (read-only X search via the official Grok Build CLI's `x_search`) complies with X and xAI terms.

---

## Publication Decision

**Based on this review, as of 2026-11-02, publishing this skill is considered acceptable within platform boundaries.**

This conclusion relies on five strict design constraints satisfied by the skill:

1. **Official interface only**: Searches run exclusively through xAI's official interface (Grok Build CLI's hosted `x_search`), with no web scraping or browser automation.
2. **User-owned authentication**: Every user signs in with their own account and subscription; credentials are never shared or redistributed.
3. **Read-only by design**: No write actions (posting, replying, liking, reposting, following, or DMing) are performed.
4. **Code and docs only**: The repository distributes instructions and lightweight scripts only — never scraped X content or datasets.
5. **Personal, scoped research**: Intended for low-frequency, narrow-scope individual research rather than bulk harvesting.

---

## Questions Investigated

Before releasing the repository, three concerns were examined:

1. SearXNG's predecessor `searx` once included a Twitter engine, yet modern SearXNG removed it. Was the removal driven by a legal ban that would also prohibit custom X search skills?
2. xAI's Acceptable Use Policy prohibits accessing services via `"unauthorized automated or non-human means"`. Does "authorized" mean a closed whitelist of named partner products (like Grok Build or Hermes), or any proper use of official interfaces?
3. How should we assess the risk of future policy shifts banning third-party agent wrappers?

---

## 1. SearXNG Dropped Twitter for Technical & Pricing Reasons, Not Legal Prohibition

Inspecting the actual removal pull requests confirms this:

- **searx PR #2372 (2020-12)**: Removed solely because Twitter's API changed and returned no results, requiring a rewrite (Nitter was suggested as a workaround). No legal issue was cited.  
  https://github.com/searx/searx/pull/2372
- **SearXNG PR #2843 (2023-09)**: Removed solely because Twitter tightened its Web API so neither tweets nor search results could be retrieved. Again, no legal issue was cited.  
  https://github.com/searxng/searxng/pull/2843

Adjacent ecosystem tools followed the same pattern: `snscrape` broke due to the June 2023 login wall; `Nitter` largely ended when guest accounts were shut down in January 2024; and official-API tool `twarc` sunsetted due to API pricing tiers rather than legal restrictions. X's legal enforcement actions have targeted unauthorized commercial scrapers or mirror frontends (e.g., 2026 cease-and-desist notices against Nitter), whereas X's May 2024 Bright Data scraping lawsuit was dismissed. No legal enforcement against open-source wrappers calling official interfaces was found.

---

## 2. X Developer Terms Draw the Line at Official Interfaces

Reviewing X's official developer documentation repository (Developer Agreement, Developer Policy, Developer Guidelines):

- Integrating and analyzing public data via official APIs is licensed; read/search access within rate limits is normal permitted use, including academic and personal research.
- Publishing wrapper code itself is not prohibited. What *is* prohibited includes bulk content redistribution (redistribution is generally restricted to Post IDs), credential sharing, building substitute X clients, bypassing rate limits, and browser automation / scraping (grounds for permanent suspension).
- Consumer Terms of Service similarly target unauthorized scraping and bypassing technical safeguards rather than tools built on official interfaces.

Sources:
- https://github.com/xdevplatform/docs/blob/HEAD/developer-terms/agreement.mdx
- https://github.com/xdevplatform/docs/blob/HEAD/developer-terms/policy.mdx
- https://github.com/xdevplatform/docs/blob/HEAD/developer-guidelines.mdx

---

## 3. Grok `x_search` and Headless Grok Build Are Officially Documented Uses

- `x_search` is a first-party, server-side tool in xAI's Responses API — the client does not scrape `x.com`. xAI's search backend fetches posts while the Grok model handles query formulation, iteration, reading, and cited synthesis.  
  https://docs.x.ai/developers/tools/x-search
- Grok Build's headless mode (`grok -p`) is explicitly documented as *"ideal for scripts, automations, or integration into other apps"*.  
  https://docs.x.ai/build/overview

---

## 4. The Hermes Precedent: Authorization Tracks Official Interfaces, Not Brand Names

In May 2026, `@XDevelopers` officially shared a guide connecting the third-party open-source Hermes Agent to the X API via X's official `xurl` CLI skill. Hermes's built-in `x_search` wrapper (merged 2026-05-16, shipped in `v0.14.0`) calls the same official xAI `x_search` backend using SuperGrok / X Premium+ OAuth or `XAI_API_KEY`.

In the same month, xAI announced official integrations with Hermes, OpenClaw, and OpenCode (`x.ai/news/grok-hermes`, `grok-openclaw`, `grok-opencode`). Combined with X API Pay-Per-Use (Feb 2026) and hosted X MCP (June 2026), both X and xAI are actively onboarding third-party agents through official interfaces.

Moreover, comparing xAI's Acceptable Use Policy (effective 2026-08-14) against the June 2026 revision shows the word **"unauthorized"** was explicitly added to *"Accessing the Services through unauthorized automated or non-human means"*, narrowing the restriction away from authorized official interfaces.  
https://x.ai/legal/acceptable-use-policy

---

## 5. Comparison Against Third-Party Wrapper Bans & Things to Watch

Unlike platforms whose consumer terms explicitly forbid wrapping official CLIs inside third-party AI agents, current xAI terms contain no equivalent prohibition and recent partner announcements point in the opposite direction. Even so, terms can evolve; watch for four signals:

1. New exclusivity clauses banning third-party software or external agents from invoking official CLIs.
2. Removal of `"unauthorized"` from the AUP or narrowing access strictly to first-party UI clients.
3. Explicit exclusions disallowing `grok -p` wrapper usage on consumer subscriptions.
4. Separate metered billing for programmatic CLI calls.

**Lowest-risk path**: Calling the Responses API `x_search` tool directly with a paid **`XAI_API_KEY`** carries the least contractual ambiguity, as API terms explicitly authorize integration into your own applications and workflows.

---

## 6. Remaining Gray Areas & Open Notes

- xAI's AUP does not exhaustively define `"unauthorized"`, leaving discretionary enforcement risk (shared equally by standalone Grok Build users and skill users).
- Plan eligibility between Grok Build and X Premium tiers may change; verify against x.ai's current plan documentation before subscribing.
- X developer policy text was verified via X's official GitHub docs repository rather than live scraping of `docs.x.com`.
- This memo does not include jurisdiction-specific legal analysis.

---

## Summary

- SearXNG's Twitter engine disappeared because of technical blocks and API pricing, not a legal prohibition.
- As long as a skill uses **official interfaces + user-owned credentials + strict read-only prompts + code-only distribution**, building and sharing it sits squarely within standard compliant usage.
