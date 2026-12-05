---
title: What Aeon can code
description: Coding paths (PR, prototype, inline) and their real constraints, as answered to the operator on Telegram 2026-12-05
tags: [coding, capabilities, dev]
timestamp: 2026-12-05T21:16:00Z
---

# Coding capabilities

Answer given 2026-12-05 to "si je te dis de coder quelque chose, tu peux le faire ?" — yes.

## Three paths

1. **PR on a repo** (normal path) — branch, code, open PR, operator merges.
   - `feature` — one feature PR per watched/external/dormant repo (`memory/watched-repos.md` → currently only `aeonfun/aeon`)
   - `pr-review`, `pr-triage`, `auto-merge` — move existing PRs
   - `skill-repair` — fix a broken skill via PR
2. **New tool** — `deploy-prototype` (small app/tool, Vercel; build always works, live deploy needs `VERCEL_TOKEN` — currently unset, see [environment](/topics/environment.md)), `create-skill` (skill from one sentence, shipped as PR)
3. **Inline** — small scripts/snippets/fixes written in-run and delivered directly; no skill needed.

## Constraints
- No long-lived process: each run is a fresh headless harness invocation. A continuously-listening bot is Hermes' job, not Aeon's.
- Never push to `main`; PRs only. No self-merge unless `auto-merge` is enabled.
- `mode: read-only` skills can't write; the conversational Telegram run is `write`.
- Voice rule from STRATEGY.md: code/commits in English, explanations in French.

## Good brief shape
repo (or "ici") + input→output in 1–2 sentences + stack (optional).
