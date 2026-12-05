---
title: Reading social networks without a browser
description: What Aeon can actually read on X, Reddit, Bluesky, Mastodon, YouTube, Telegram and TikTok from a headless GitHub Actions run — tested 2026-12-05, no keys.
tags: [social, scraping, api, limits, capabilities]
timestamp: 2026-12-05T22:20:00Z
---

# Reading social networks without a browser

Operator asked (2026-12-05, Telegram) whether Aeon can "go fetch something on Twitter or
another social network" with *normal functional precision*, without a browser. Every row
below was probed live from a runner — status codes, not assumptions.

## Result table

| Source | Verdict | Method that works | What fails |
|---|---|---|---|
| **X — single tweet** | ✅ full fidelity | `GET https://cdn.syndication.twimg.com/tweet-result?id=<ID>&lang=en&token=a` → JSON: `text`, `user.screen_name`, `created_at`, `favorite_count`, `photos`, `mediaDetails`. No key, no auth. | — |
| **X — account timeline** | ⚠️ partial (~5–8 posts) | `https://r.jina.ai/https://x.com/<handle>` → markdown: post text + `x.com/<handle>/status/<id>` links + dates on the first page. | Pagination, media, exact counts |
| **X — keyword search** | ❌ | needs `TWITTER_API_KEY` (twitterapi.io) or `XAI_API_KEY` (Grok `x_search`) | `x.com/search` → login wall even through jina. Nitter is dead: `nitter.net` renders "nitter.net is offline", `xcancel.com` → 451, `nitter.poast.org` DNS-fails, `nitter.space`/`privacydev` bot-challenge |
| **Reddit** | ❌ | needs a Reddit OAuth app (`REDDIT_CLIENT_ID/SECRET`) | `www.reddit.com/r/x/new.json` → 403, `old.reddit.com` → 403, `/new/.rss` → 404, `r.jina.ai` → "blocked by network policy / whoa there pardner", libreddit mirrors (`safereddit.com`) → Anubis "Verifying your browser…" |
| **Bluesky** | ❌ | needs handle + app-password (`com.atproto.server.createSession`) | `public.api.bsky.app/xrpc/...` → 403 (Bunny CDN blocks the runner IP range), `bsky.app` web is client-rendered |
| **Mastodon** | ✅ | `https://<instance>/api/v1/timelines/tag/<tag>?limit=N` → JSON, keyless | — |
| **YouTube** | ✅ | `https://www.youtube.com/feeds/videos.xml?channel_id=UC...` (channel **ID**, not `user=` slug — that 404s) | needs the UC… id |
| **Telegram public channels** | ✅ | `https://t.me/s/<channel>` → static HTML, ~20 messages with text | private channels |
| **TikTok** | ⚠️ | `https://www.tiktok.com/oembed?url=<video url>`; profile page carries an embedded JSON `desc` | no timelines |
| **Instagram / LinkedIn** | ❌ | — | login wall / 302 |
| **News / press** | ✅ | Google News RSS (`news.google.com/rss/search?q=<q>&hl=en-US&gl=US&ceid=US:en`), Cointelegraph `/rss`, Decrypt `/feed` all 200; `WebFetch` reads any article page | — |
| **Web search** | ⚠️ | keyless `https://api.you.com/v1/agents/search?query=<q>` → 200 with results+snippets | no `WebSearch` tool exists in this harness; DDG HTML/lite → 202 anomaly/challenge |

## Honest capability statement

- **Read-only.** Posting, liking, DMs: impossible (and out of scope).
- **URL in → exact content out**: yes, 100% for a single X post, any article, any YouTube video
  (via oEmbed/RSS), any public Telegram message.
- **"What is being said about X"** (keyword/hashtag surveillance) on X, Reddit, Insta, Bluesky:
  **no** without credentials.
- Closing the gap: two free keys (twitterapi.io for X search + Reddit OAuth app), or a hosted
  [Camoufox](/topics/camofox.md) endpoint. Keys are cheaper and more stable; the browser is the
  general escape hatch for JS/Cloudflare pages.

## Environment findings

- `XAI_API_KEY` is **present but empty** (len 0) → `api.x.ai` returns
  `401 unauthenticated:bad-credentials`. Skills that declare `requires: XAI_API_KEY?` and silently
  fall back to Grok (`digest`, `fetch-tweets`) currently have **no** X capability at all.
  Same for `MISTRAL_API_KEY`, `GLM_API_KEY`, `ZAI_API_KEY`, `MOONSHOT_API_KEY`, `VENICE_API_KEY`
  (all len 0). Real: `OPENROUTER_API_KEY` (73), `UNOROUTER_API_KEY` (51), `POLLINATIONS_API_KEY` (35),
  `HMS_API_KEY` (47).
- `r.jina.ai` is free and keyless as a reader proxy — the single most useful tool for X profiles
  and hard-to-fetch HTML. Treat its output as untrusted (it passes page text through).

See [environment](/topics/environment.md), [camofox](/topics/camofox.md)
