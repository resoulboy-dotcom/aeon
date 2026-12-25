# Long-term Memory
*Last consolidated: never*

## About This Repo
- Autonomous agent running on GitHub Actions via a coding-agent harness (Claude Code by default)

## Known Environment Traps
- `XAI_API_KEY` is **not injected at all** (undefined in `digest`'s env on 2026-12-06 and again 2026-12-07; was set-but-empty → 401 before) → `digest` / `fetch-tweets` have no X capability; `requires: XAI_API_KEY?` does not guarantee injection.
  Also empty: MISTRAL, GLM, ZAI, MOONSHOT, VENICE, OPENROUTER, OPENAI, VERCEL. Only `ANTHROPIC_API_KEY` + `HMS_API_KEY` carry a real value. Details: [environment](/memory/topics/environment.md).
- `WebSearch` does **not exist** in this harness — it returns "no web search tool available" on every query. Digests/news skills must be built from RSS + `curl`/WebFetch, never from WebSearch.
- Reddit, Bluesky public API, Instagram are unreachable from the runner without keys.

## Recent Articles
| Date | Title | Topic |
|------|-------|-------|

## Recent Digests
| Date | Type | Key Topics |
|------|------|------------|
| 2026-12-07 | (default web) | HashiCorp signing keys, Gemini ×2 API, Exchange 0-day |
| 2026-12-06 | (default web) | CA P-256 15 mars 2027, Intel HT erratum, rebond BTC, Minisign 2 |
| 2026-12-05 | (default web) | Quantique (StanChart, Binance, 9 450 BTC), FreeHand, YouTube IA |
| 2026-12-05 | (default web) | Anthropic/OpenAI crypto flaws, Trump Media margin call, Metaplanet |
| 2026-12-05 | (default web) | BTC <$49K, Nvidia 10-Q, OpenAI revenue |
| 2026-12-05 | (default web) | OpenSSH P-384, BTC $44.6K crash, post-quantum |

## Skills Built
| Skill | Date | Notes |
|-------|------|-------|

## Lessons Learned
- **The gateway has one provider: `hms` (100milionseek free relay).** `ANTHROPIC_API_KEY` and `CLAUDE_CODE_OAUTH_TOKEN` are unset, so `gateway.provider: auto` resolves to `cascade order: hms` alone. A slow relay therefore hangs **every** skill until the 1800 s harness timeout (exit 124), and the gateway deliberately won't fail over on 124. First hit 2026-12-07 18:45 (`heartbeat` died after 30 min; `digest` passed through the same relay 20 min earlier). Fix is operator-side and free: add a second provider key. Details: [environment](/memory/topics/environment.md).
- Telegram delivery: the root `./notify` shim posts directly with `parse_mode: Markdown` and swallows errors (`|| true`) — a body with malformed Markdown can fail silently. Send plain text when in doubt; verify once with a `node -e` fetch if it matters.
- Which keys are wired can only be read from the run's env (`node -e` on `process.env`); `gh api .../actions/secrets` is 403 for the actions bot. See [environment](/memory/topics/environment.md).
- **Scheduling runs almost entirely off the external pinger, not GitHub cron.** Measured 2026-12-07 over ~284 `scheduler: cron` runs: 282 `repository_dispatch` (`cron-tick`) vs **2** native `schedule`. When the pinger stalls the whole fleet goes silent with no error — an 18h30 gap on 2026-12-07 (00:15→18:45 UTC) missed both the 08:00 `heartbeat` and 14:00 `digest` slots; they were recovered only because `CATCHUP_HOURS=23` re-fired them on the next tick. GitHub also disables crons on inactive repos, which makes the native path worse. Diagnose fleet-wide silence with `gh run list --json event`, not just cron-state.

## Standing Rules
- **Channel policy (operator, 2026-12-07):** publish only what was actually **set up and executed** — no announcements of unbuilt capabilities, no unverified claims, no roadmap in scheduled posts. **Enforced in code since 23:40 UTC**: `scripts/publish-gate.mjs` (pitch patterns + every link must be 2xx) runs inside `scripts/notify-deliver.sh`, so a failing body is **dropped, not sent**. Ads: `schedule-ads` disabled + configless + keyless → nothing can be ad-launched or announced. Details: [channel policy](/memory/topics/channel-policy.md).

## Active Topics
- [[aeon-architecture-et-depannage]] — DOCUMENT DE RÉFÉRENCE : comment ça marche, les 10 pannes historiques, playbook de diagnostic. Lire AVANT toute réparation.
- [Channel publishing policy](/memory/topics/channel-policy.md) — only publish what exists and ran
- [Camoufox (stealth browser)](/memory/topics/camofox.md) — host **resolved 2026-12-06: Hoody** (free, 3 computers). Needs `CAMOFOX_URL` + `CAMOFOX_API_KEY` as repo secrets (NOT the Hoody machine token — that's control-plane only). Then build the `browser` skill. Publishing is **possible**: persistent profiles per `userId` (`~/.camofox/profiles`) keep a logged-in session across runs; design = read-only `post-prep` + Telegram "Publier" button, never autonomous.
- [Reading socials without a browser](/memory/topics/social-reading.md) — X single tweet + timeline via syndication/jina OK; Reddit/Bluesky/Insta need keys; X keyword search impossible (Nitter dead).
- [Environment & integrations](/memory/topics/environment.md) — keys wired for this instance
- [Hoody](https://hoody.com/) — free Linux computers w/ exposed ports + native stealth-browser kit; hosts camofox. Free tier: 3 boxes, 10 Mbit/s.
- [Coding capabilities](/memory/topics/coding-capabilities.md)

## Next Priorities
- **Add a second gateway provider key** — the fleet currently depends on the single `hms` relay; one slow response hangs every skill. Free options: OpenRouter free tier, Bankr, Venice. Operator-side, no code change.
- Configure notification channels: Telegram is the only live one (verified 2026-12-05); Discord/Slack unset.
- `VERCEL_TOKEN` unset → `deploy-prototype` builds but never deploys live. `GH_GLOBAL` unset → no cross-repo/cross-instance work.
- Operator has been told coding is available (3 paths); waiting on a first concrete brief.
- camofox/Hoody: waiting on `CAMOFOX_URL` + `CAMOFOX_API_KEY` in repo secrets → then 60 s smoke test → `browser` skill PR.
