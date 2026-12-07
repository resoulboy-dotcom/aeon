---
title: Channel publishing policy
description: What may be published on the operator's channel — only work that was actually built and executed, never announcements of unimplemented things
tags: [policy, publishing, telegram, digest, ads]
timestamp: 2026-12-07T22:40:00Z
---

# Channel publishing policy

Operator instruction, 2026-12-07 (Telegram, verbatim intent, re-sent 3× — 19:50, 20:25, then
confirmed again after the first reply shipped):

> « Ok, désactive-moi ces annonces-là. On ne va pas garder les annonces qu'on n'a pas mis en
> place. Tout ce qu'on va mettre sur ce canal, c'est ce qu'on a mis en place et exécuté pour
> que cela puisse être fait. »

## The rule

**Nothing goes on the channel unless it was actually set up and executed.** Concretely:

1. **No announcement of an unimplemented capability.** If a skill is not configured (missing
   `requires:` secrets), not enabled in `aeon.yml`, or cannot run end-to-end, it must not be
   described on the channel as something that exists.
2. **No roadmap / plan / "je vais faire" post.** A "here's the plan if you say yes", a "next
   step is a PR for X", a proposed architecture — none of that belongs on the channel until
   the thing exists and has run. When a plan is proposed, it stays in the reply to the
   question that asked for it, phrased as an offer, not as a channel update.
3. **No unverified third-party claim.** A news item may only be published if the URL resolves
   (`http=200`, checked this run) and a primary source confirms the specifics (model names,
   CVE ids, numbers) **verbatim in the fetched body**. If verification fails, the item is
   dropped — not softened, not "reported as unconfirmed".
4. **Evidence over promises.** The channel is a log of what was built and run, not a roadmap.
5. **Ads / announcements follow the same bar.** No campaign, creative or announcement for a
   product that has not been implemented. `schedule-ads` stays disabled and unconfigured
   (no `config.yaml`, no `ADMANAGE_API_KEY`) — so zero ad announcements can go out today.

## What IS allowed

- Results of a run that happened: verified digest items, a PR that exists (number + URL),
  a memory/topic file written, a skill that ran with its real numbers.
- Explicit statements of what is *not* configured (e.g. "VERCEL_TOKEN absent → pas de déploiement"),
  because that is a fact about the system, not an announcement.

## Why this exists

- The 2026-12-07 digest (19:08 UTC) published three items the health loop judged invented:
  implausible model names ("Gemini 4 Carbon/Argon", "Gemini 3.8 Flash"), malformed URLs
  (`blog.github.com/...`, `theblock.co/news/ecosystems/...`) and a CVE id that does not resolve.
  Second consecutive 2/5 `unverifiable_claim` score → issue #1.
- The 2026-12-06 camofox reply announced a 3-step plan (smoke test → `browser` skill PR →
  `post-prep` + "Publier" button) for something not yet built. That is the "annonce" class the
  operator is now closing.
- The operator's rule closes exactly that hole: publish only what is verified *and executed*.

## Enforcement (added 2026-12-07)

- `skills/digest/SKILL.md` Phase 2 now carries a **hard verification gate**: every specific must
  appear verbatim in the fetched source body and every cited URL must return `http=200` this run;
  otherwise the item is cut. Phase 4 checklist repeats it.
- Live config audit at the time of this policy: **only `digest` (14:00) and `heartbeat` (08:00)
  are `enabled: true`** out of 95 entries. Every other skill — including every one that posts
  outward (`write-tweet`, `reply-maker`, `shiplog`, `skill-article`, `pack-submit`,
  `distribute-tokens`, `changelog`, `schedule-ads`) — is `enabled: false`. So there is no
  announcement pipeline running; the only outward content is the digest.

## How to apply

- Before notify: ask of each line "did we set this up and run it, or did we read it and verify it?"
  If neither → cut it. A plan is neither.
- Digest items: require `http=200` on the cited URL plus a primary source for every specific.
- Never list a capability as available when its key is unset. Say "not configured".

See [Environment](/memory/topics/environment.md) for which keys are actually wired.
