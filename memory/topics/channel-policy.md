---
title: Channel publishing policy
description: What may be published on the operator's channel — only work that was actually built and executed, never announcements of unimplemented things
tags: [policy, publishing, telegram, digest, ads]
timestamp: 2026-12-07T23:40:00Z
---

# Channel publishing policy

Operator instruction, 2026-12-07 (Telegram, verbatim intent):

> « On ne va pas garder les annonces qu'on n'a pas mis en place. Tout ce qu'on va mettre sur
> ce canal, c'est ce qu'on a mis en place et exécuté pour que cela puisse être fait. »

## The rule

**Nothing goes on the channel unless it was actually set up and executed.** Concretely:

1. **No announcement of an unimplemented capability.** If a skill is not configured (missing
   `requires:` secrets), not enabled in `aeon.yml`, or cannot run end-to-end, it must not be
   described on the channel as something that exists.
2. **No unverified third-party claim.** A news item may only be published if the URL resolves
   and a primary source confirms the specifics (model names, CVE ids, numbers). If verification
   fails, the item is dropped — not softened, not "reported as unconfirmed".
3. **Evidence over promises.** The channel is a log of what was built and run, not a roadmap.
4. **Ads / announcements follow the same bar.** No campaign, creative or announcement for a
   product that has not been implemented. `schedule-ads` stays disabled and unconfigured
   (no `config.yaml`, no `ADMANAGE_API_KEY`) — so zero ad announcements can go out today.

## Enforcement (added same day)

The rule was recorded but not enforced. On 2026-12-07 it was wired into the three places
that actually gate output:

| Where | What changed |
|-------|--------------|
| `CLAUDE.md` → Notifications → **Publishing gate** | Global bar every run reads: a line must be (a) executed, (b) verified against a 200 primary source, or (c) an observed run fact — else it doesn't go out. Bans unbuilt-capability announcements, roadmap/proposals in scheduled posts, and ads for unshipped products. |
| `STRATEGY.md` → Hard constraints | Added the one-line rule so it is a hard constraint, not just a memory note. |
| `skills/digest/SKILL.md` Phase 4 | Verification checklist item: every specific traces to the cited article with `http=200`; nothing advertises our own skills. `DIGEST_NOTHING_VERIFIED` = send nothing. |
| `skills/heartbeat/SKILL.md` → Output | Ambient notifications carry **observed facts only** — no recommendation/roadmap section. |

`AGENTS.md` is regenerated from `CLAUDE.md` + `STRATEGY.md` (`node scripts/gen-agents-md.js`),
and CI (`ci-agents-md`) fails any drift — so non-Claude harnesses inherit the same gate.

## Enforcement, second pass: mechanical (2026-12-07 23:40 UTC)

The prose gate did not hold. The 20:01 UTC `heartbeat` — the **same run** that added the
rule — still shipped a `**Décision qui t'appartient** : ajouter un second provider`
paragraph, and the 19:08 `digest` shipped a link (`theblock.co`) that answers **403** to
an anonymous probe. A rule a model can read is a rule a model can still violate, so the
check is now code:

| Piece | What it does |
|---|---|
| `scripts/publish-gate.mjs` | Two deterministic checks. **(1)** pitch/roadmap patterns (FR + EN): `décision qui t'appartient`, `prochaine étape`, `si tu dis oui`, `next step is`, `we could build`, `coming soon`, `bientôt disponible`… **(2)** every http(s) link must answer 2xx. `github.com` / `api.github.com` are skipped (auth-walled: a private run URL 404s anonymously). Exit 0 pass / 1 violations / 2 usage. |
| `scripts/publish-gate.sh` | Thin wrapper so skills call one stable path. |
| `scripts/notify-deliver.sh` | **The hard lock.** The gate runs inside the post-run delivery step, which the skill does not own: a failing payload is **dropped, never sent**, and an audit line `publish_gate_dropped` is written. `PUBLISH_GATE=0` is the operator escape hatch and logs its use. |
| `skills/digest` Phase 5, `skills/heartbeat` Output | Gate-before-send step with the fix instructions (drop the item, never soften). |
| `CLAUDE.md` → Publishing gate | One code block so every skill sees the command. |
| `scripts/tests/test_publish_gate.sh` | 12 offline cases, in CI lane 4. |

Verified against the two real payloads that shipped: the heartbeat body fails on
`Décision qui t'appartient`, the digest body fails on `http 403 theblock.co`. Both would
now be caught before send and blocked at delivery.

**Deliberate limit:** the pattern list is narrow. It blocks *our own* pitch phrasing, not
third-party news that mentions a roadmap ("la société a détaillé sa roadmap produit"
passes — tested). Widening it would start censoring legitimate news.

## Current state of "ads" (verified 2026-12-07)

- `schedule-ads` → `enabled: false` in `aeon.yml`.
- `skills/schedule-ads/config.yaml` does **not** exist (only the `.example.yaml` templates).
- `ADMANAGE_API_KEY` → `UNSET` in the run env.
- No `.admanage-state/`, no `.pending-admanage/`.

Four independent locks ⇒ **no ad can be created, launched or announced from this instance.**
Turning it on would require deliberately enabling the skill, adding a real config, and
setting the key — at which point there must be an actually shipped product to advertise.

## The one class that is *not* barred

A reply to a **direct operator question** may discuss options, trade-offs and plans. The
rule governs what we *publish unprompted* on the channel (digests, alerts, scheduled posts),
not what we answer when asked. Explain freely in a reply; keep the channel's scheduled
output to executed + verified facts.

## Why this exists

- The 2026-12-07 digest (19:08 UTC) published three items the health loop judged invented:
  implausible model names ("Gemini 4 Carbon/Argon", "Gemini 3.8 Flash"), malformed URLs
  (`blog.github.com/...`, `theblock.co/news/ecosystems/...`) and a CVE id that does not resolve.
  Second consecutive 2/5 `unverifiable_claim` score → issue #1.
- The operator's rule closes exactly that hole: publish only what is verified *and executed*.

## How to apply

- Before notify: ask of each line "did we set this up and run it, or did we read it and verify it?"
  If neither → cut it.
- Digest items: require `http=200` on the cited URL plus a primary source for every specific.
- Never list a capability as available when its key is unset. Say "not configured".

See [Environment](/memory/topics/environment.md) for which keys are actually wired.
