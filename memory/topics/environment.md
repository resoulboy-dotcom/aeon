---
title: Run environment & connected integrations
description: Which channels/keys are actually wired for this instance, verified 2026-12-07
tags: [environment, secrets, integrations, gateway]
timestamp: 2026-12-07T20:01:00Z
---

# Run environment (verified 2026-12-05)

Checked from inside a conversational (write-mode) run by reading presence of env
vars only — never their values.

| Key | State | Consequence |
|---|---|---|
| `TELEGRAM_BOT_TOKEN` + `TELEGRAM_CHAT_ID` | set | Telegram is the only live delivery channel; `sendMessage` returns `ok=true` |
| `DISCORD_WEBHOOK_URL` | unset | Discord skipped silently |
| `SLACK_WEBHOOK_URL` | unset | Slack skipped silently |
| `VERCEL_TOKEN` | unset | `deploy-prototype` builds but exits `DEPLOY_PROTOTYPE_NO_TOKEN` — no live deploy |
| `GH_GLOBAL` | unset | `feature external:` / cross-repo work degrades; only the ambient `GH_TOKEN` (github-actions bot) is available |
| `JSONRENDER_ENABLED` | set (`true`) | json-render feed entry written per run |
| `ANTHROPIC_API_KEY` | **unset** (verified 2026-12-07) | gateway cannot use the `anthropic` provider |
| `CLAUDE_CODE_OAUTH_TOKEN` | **unset** (verified 2026-12-07) | gateway cannot use the `claude` provider |
| `HMS_API_KEY` | **set — the only wired gateway provider** | every run routes through `hms` (100milionseek free relay, default model `deepseek-v4.1-flash-free`) |

## Gateway: single point of failure (verified 2026-12-07)

`gateway.provider: auto` resolves the cascade at run time. With only `HMS_API_KEY`
present, the resolved order collapses to **`hms` alone** — the run log prints
`Gateway: auto  |  cascade order: hms`. Consequences:

- If 100milionseek is slow or down, **every skill hangs** until the harness
  `--timeout 1800s` kills it. On 2026-12-07 18:45 the `heartbeat` run sat 30 min
  on an accepted-but-unanswered request and died with exit 124. The gateway
  deliberately does *not* fail over on exit 124 (`exit 124 is not a provider
  failure`) — correct in general, but with no second provider there is nowhere
  to fail over to anyway.
- `digest` ran fine through the same relay 20 min earlier → the relay is
  intermittent, not broken.
- **Fix is operator-side and free**: add any second provider key (Anthropic,
  OpenRouter free tier, Bankr, Venice…) so the cascade has a fallback. No code
  change needed — `scripts/llm-gateway.sh` already walks `GATEWAY_ORDER`
  (`claude anthropic hms unorouter pollinations openrouter bankr usepod venice
  surplus grok glm hivemindos`).

## Notes
- `gh auth status` → logged in as `github-actions[bot]` via `GH_TOKEN`. Reading
  repo *secrets* via `gh api .../actions/secrets` returns 403 — so "which key is
  set" can only be answered from the run's own env.
- Two ways to send Telegram from a run: `./notify` (root shim → direct `curl`
  `sendMessage`, `parse_mode: Markdown`) or a `node -e` fetch. The notify shim
  swallows failures (`|| true`), so a malformed Markdown body fails silently —
  prefer plain text when in doubt.
- Secrets cannot be expanded on a Bash command line (`$VAR` triggers the permission
  layer); use `./secretcurl` with `{PLACEHOLDER}`, or read `process.env` inside
  `node -e`.

See [coding capabilities](/topics/coding-capabilities.md)
