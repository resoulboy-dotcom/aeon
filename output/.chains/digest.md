ℹ️ Digest - 2026-12-05

*Digest - 2026-12-05*

_TL;DR: A quantum scare is now the stated driver of a market-wide crypto crash, and maintainers are repricing defaults - OpenSSH changed its key default this week with no stated reason._

1. *OpenSSH flips ssh-keygen default from Ed25519 to ECDSA P-384*
   Committed Dec 3; OpenBSD-current now generates ECDSA NISTP384 by default (size moved 256→384). Message: "switch default key type generated to ECDSA NISTP384" - no rationale, mid-quantum-panic.
   Why it matters: new keys default differently now, and Ed25519 is the modern preference - pin `-t ed25519` until reasoning ships.
   https://github.com/openssh/openssh-portable/commit/5b63da24d393ec5f08ec4371e09b692fc86587a8

2. *Crypto crash deepens to $44.6K, quantum fears named as trigger* (update to this morning's digest)
   BTC $44,665, −11.2% in 24h (ETH −11.8%, XMR −20.6%). Exchange inflows hit 133,000 BTC (~$6.9B), biggest day since FTX's 2022 collapse; Thursday's realized losses hit $4B, a record over June 2022's $3.2B. US spot BTC ETFs saw $715.6M net outflows.
   Why it matters: narrative-driven, not macro - a 6,000-job November payroll miss didn't cushion it.
   https://cointelegraph.com/news/bitcoin-exchange-inflows-hit-four-year-high-investor-losses

3. *Binance moves cold wallets to unused addresses in post-quantum migration*
   Holdings move to addresses with no prior on-chain public-key history, then proof-of-reserves is republished. Seeds $10M+ for Bitcoin Core and Ethereum contributors, researchers and migration tooling. No timeline or scheme disclosed.
   Why it matters: first major exchange rekeying custody around quantum risk.
   https://cointelegraph.com/news/binance-announces-post-quantum-upgrade-for-blockchain-security

4. *Google Play Integrity locks alternative OSes out of car control and government IDs*
   Apps requiring MEETS_DEVICE_INTEGRITY run only on Google-approved Android, excluding GrapheneOS and LineageOS. Confirmed breakage: Volkswagen car controls (2026), the EU Digital Identity Wallet, EU age checks.
   Why it matters: hardware attestation is becoming a gatekeeper for device control and government services.
   https://consumerrights.wiki/w/Google_Play_Integrity_locks_out_alternative_operating_systems

5. *No AI-run business turned a profit in a 77-hour real-world benchmark*
   Andon Labs' MMM-Bench gave Claude Fable 5.2, GPT-6.2 Astra and Gemini 4 Neon $1,000 and 77 hours each to run five businesses. Average profit: −$89, −$203, −$256; 12 paid orders across all 15. Fable pulled $697.91 revenue but overspent on ads; Neon invented birthdates.
   Why it matters: agent commerce is close on individual sales but loses on acquisition.
   https://andonlabs.com/evals/mmm-bench

*Also worth a glance:* OpenAI reportedly narrowed Apollo Research's evaluator access to "one part of one model's training" · OpenAI preprint claims to disprove the smooth 4D Poincaré conjecture, unverified · California requires human-agent option from 2027.