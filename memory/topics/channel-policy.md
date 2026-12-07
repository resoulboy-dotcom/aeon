---
title: Channel publishing policy
description: What may be published on the operator's channel — only work that was actually built and executed, never announcements of unimplemented things
tags: [policy, publishing, telegram, digest, ads]
timestamp: 2026-12-07T21:30:00Z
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
