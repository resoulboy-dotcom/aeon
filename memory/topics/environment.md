---
title: Run environment & connected integrations
description: Which channels/keys are actually wired for this instance, verified 2026-12-05
tags: [environment, secrets, integrations]
timestamp: 2026-12-05T21:15:00Z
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
| `JSONRENDER_ENABLED` | unset | no json-render feed entry |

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
