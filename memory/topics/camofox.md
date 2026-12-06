---
title: Camoufox — stealth browser for Aeon
description: What Camoufox / camofox-browser / camofox-mcp are, and the two ways to wire a stealth browser into a headless Aeon run.
tags: [browser, automation, mcp, scraping, integration]
resource: https://github.com/daijro/camoufox
timestamp: 2026-12-06T12:05:00Z
---

# Camoufox — stealth browser for Aeon

Operator asked (2026-12-05, Telegram) whether "camofox" could be integrated into the stack.

## What it actually is

The project is **Camoufox** (daijro/camoufox) — a patched Firefox with fingerprint
spoofing done at the C++ engine layer rather than via JS injection, so values look
native. It returns a standard Playwright `Browser`, so any Playwright call works.

Two community bricks sit on top of it:

| Brick | Form | Notes |
|---|---|---|
| [`camofox-browser`](https://github.com/redf0x1/camofox-browser) | TypeScript/Express REST server, port **9377** | ~42 endpoints: `POST /tabs`, `/tabs/:id/navigate`, `/snapshot`, `/click`, `/type`, `/extract-structured`, `/cookies`, `/screenshot`. Docker image `ghcr.io/redf0x1/camofox-browser`. Persistent profiles (`~/.camofox`), per-session proxies, geo presets. Auth: `CAMOFOX_API_KEY` + `Authorization: Bearer`, mandatory once bound beyond loopback (`CAMOFOX_AUTH_MODE=auto`). |
| [`camofox-mcp`](https://github.com/redf0x1/camofox-mcp) | MCP server, 53 tools | Needs a running `camofox-browser` (`CAMOFOX_URL`). Transports: `stdio` (local, but a *client-side* launcher — it is not the browser) or `http` (`CAMOFOX_TRANSPORT=http`, clients hit `http://host:3000/mcp` with a bearer). Requires camofox-browser ≥ 2.4.7. |

## The architectural constraint

An Aeon run is an **ephemeral GitHub Actions VM**: nothing survives except the repo and
`memory/`. A browser therefore cannot be "given" to Aeon — it must live **elsewhere** and
be reachable over HTTPS. That is the whole answer to the operator's question.

Consequence: the MCP `stdio` transport is legal on a runner (Node is there) but re-installs
the Firefox engine (~500 MB) every run → slow and flaky. Prefer a **remote HTTP** endpoint.

## Integration path 1 — REST call from a skill (recommended)

Aeon skills already do authenticated HTTP via `./secretcurl`, so no MCP plumbing is needed:

```bash
./secretcurl -s -H "Authorization: Bearer {CAMOFOX_API_KEY}" \
  -X POST https://host:9377/tabs -d '{"userId":"aeon"}' -H 'Content-Type: application/json'
./secretcurl -s -H "Authorization: Bearer {CAMOFOX_API_KEY}" \
  -X POST https://host:9377/tabs/<id>/snapshot
```

A `browser` skill would take `${var}` = `<url> :: <what to extract>` and return text.
Secret name `CAMOFOX_API_KEY`; declare it in the skill's `requires:` frontmatter so the
workflow injects it.

## Integration path 2 — MCP server

`.mcp.json` at repo root (Aeon auto-allows every server's tools, resolves `${VAR}` from
repo secrets, skips the server with a warning if the secret is missing):

```json
{
  "mcpServers": {
    "camofox": {
      "type": "http",
      "url": "https://host/mcp",
      "headers": { "Authorization": "Bearer ${CAMOFOX_API_KEY}" }
    }
  }
}
```

Tools then surface as `mcp__camofox__*` in every skill that declares `mcp: [camofox]`.
Cost: one more server to keep alive; benefit: 53 tools without hand-writing curls.
See [MCP servers in skill runs](docs/CONFIGURATION.md) and [MCP OAuth](docs/mcp-oauth.md).

## Honest caveats

- **Cost** — €0 only if hosted alongside an existing box (Hermes host, Oracle free ARM, home
  server). Free tiers that idle-sleep break scheduled runs; a cold start defeats the point.
- **Security** — the container stores session cookies; treat the endpoint as sensitive.
  Bearer token required, TLS terminated in front, never a public bind with auth disabled.
  Non-loopback binds already block navigation to private/loopback/metadata hosts.
- **Scope** — legitimate for public-page reads that WebFetch/curl cannot handle: Cloudflare,
  heavy JS, X without API, dynamic price/catalog pages. Not for ban evasion or ToS circumvention.
- **Detection** — the project says it can still be detected; Firefox identities only.

## Hosting: resolved — Hoody (2026-12-06)

The operator installed the browser on a **Hoody** Linux computer (https://hoody.com/) and
offered its machine token. Answer given: usable, and it is the host that was missing.

**Hoody facts (verified 2026-12-06 from the runner):**

| Item | Value |
|---|---|
| Free plan | 3 computers, 2c/3GB/20GB, **10 Mbit/s**, no card, no expiry |
| Plus / Pro | $10/mo (12 computers, 50 Mbit/s) · $25/mo (30 computers, 200 Mbit/s) |
| Control plane | `https://api.hoody.com/api/v1` — `GET /meta/subserver-plans` → **200 in 0.5 s** unauth |
| Auth | `Authorization: Bearer hdy_…`; machine tokens via `POST /auth/tokens` (scopable, revocable) |
| Exposed port | `https://{P}-{C}-http-<port>.{N}.computers.hoody.com` for anything bound `0.0.0.0:<port>` |
| Kit URLs | `https://{P}-{C}-{kit}-{n}.{N}.computers.hoody.com`; **the URL is the credential** under default allow |
| Native `browser` kit | Chromium (stealth = `patchright`) or Firefox; `/start`, `/browse`, `/snapshot`, `/action`, `/markdown`, `/screenshot`; 1 h idle reaping, no profile reuse |

Runner egress is open (`install.hoody.com` → 200; egress IP `3.42.157.64`, changes per run).

**Key correction to the earlier plan:** a Hoody **machine token is not the key to camofox**.
It only drives the control plane (list/start computers, rebuild URLs). camofox access is
`CAMOFOX_API_KEY` against the exposed port — two separate credentials.

**Wiring (pending operator input):**
- `HOODY_TOKEN` — optional, only to discover `{P}-{C}-{N}` and rebuild the port URL.
- `CAMOFOX_URL` — `https://{P}-{C}-http-9377.{N}.computers.hoody.com`
- `CAMOFOX_API_KEY` — camofox's own bearer.

Both go in repo **secrets**, never in Telegram (chat is logged to `memory/logs/` and committed).
Do **not** IP-restrict: the runner IP changes every run.

**Test to run on receipt:** `GET /health` → `POST /tabs {userId:"aeon"}` → `POST /tabs/:id/navigate` → `GET /tabs/:id/snapshot`. All three green ⇒ build the `browser` skill (read-only, var = `<url> :: <what to extract>`).

**Open choice for the operator:** camofox (Firefox identity, already installed) vs Hoody's native
`browser` kit (nothing to install, Chromium stealth). Either way no Firefox build on the runner.

## Publishing via browser (operator question, 2026-12-06 ~12:00 UTC)

Operator plan: use the browser for **analysis** first, build the system, then **publish occasionally**
— "c'est pour cela que j'ai intégré le navigateur là-bas".

Verified from the `camofox-browser` README:

- **Persistent profiles by `userId`** — `launchPersistentContext(userDataDir)`, data under
  `~/.camofox/profiles/` (relocatable via `CAMOFOX_PROFILES_DIR`). Cookies/localStorage/IndexedDB
  survive across runs; contexts are LRU-evicted but the profile stays on disk. ⇒ a logged-in X
  session survives between GitHub Actions runs; no re-login per run.
- Interaction routes: `POST /tabs/:id/click|type|press|scroll|scroll-element`, plus the aggregate
  `POST /act` (click/type/press/scroll/scrollIntoView/hover/wait/extractStructured). *No `fill`
  route* — multi-field = several `type` calls.
- `GET /tabs/:id/screenshot`, downloads API (`/tabs/:id/downloads`, `/downloads/:id/content`).
- **VNC** for CAPTCHA/2FA: `POST /sessions/:userId/toggle-display {"headless":"virtual"}` →
  returns a `vncUrl` (noVNC, base port 6080, auto-stop 2 min). Linux only — Windows is headless-only.
  Useful escape hatch if a login hits a captcha; not needed for normal runs.

**Agreed design (sent to operator):** 3 phases — read (browser as fetch), learn (memory/topics +
skills), publish (gated). Publishing = read-only `post-prep` skill drafts into `output/`, Telegram
notification carries `Publier`, and the tap relaunches the browser to post. Callback scheme
`run:<skill>:<arg>` verified in `scripts/telegram-route.sh:route_callback` → `dispatch_skill "$skill" "$arg1"`
(var = `arg1` only). No autonomous posting.

**Constraints stated honestly:** Hoody idle-reaps (~1 h) ⇒ publication must be on-demand, never a
fixed cron. No X API keys in this env (`TWITTER_API_KEY`, `XAI_API_KEY` unset) ⇒ the browser session
is the only X path; more fragile than an API, to be reported plainly if it breaks. Hoody machine
token is control-plane only — camofox needs `CAMOFOX_URL` + `CAMOFOX_API_KEY`.

See [environment](/topics/environment.md)
