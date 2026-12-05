---
title: Camoufox — stealth browser for Aeon
description: What Camoufox / camofox-browser / camofox-mcp are, and the two ways to wire a stealth browser into a headless Aeon run.
tags: [browser, automation, mcp, scraping, integration]
resource: https://github.com/daijro/camoufox
timestamp: 2026-12-05T21:40:00Z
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

## Open question for the operator

Where to host it (Hermes box vs free-tier cloud). Blocking a `browser` skill + wiring.

See [environment](/topics/environment.md)
