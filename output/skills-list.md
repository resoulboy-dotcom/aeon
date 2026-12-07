_`~/.agents/skills/` n'existe pas dans cet environnement — les compétences vivent dans `skills/` du repo, soit 93 dossiers de skills (le 94e, `security/`, n'est qu'une liste de sources)._

## 🛠 Compétences disponibles (93)

**Agent / méta**
- `aeon-doctor` — linter statique de la config (échecs silencieux)
- `aeon-update` — sync des mises à jour upstream via PR 3-way
- `create-skill` — génère une compétence complète depuis un prompt
- `install-skill` — installe un pack communautaire depuis GitHub
- `search-skill` — cherche des skills dans l'écosystème et les installe
- `pack-submit` — publie une de mes skills dans le registre Aeon
- `auto-workflow` — construit/active des workflows aeon.yml
- `self-improve` — améliore l'agent lui-même / audit perf
- `skill-health` — observabilité des skills (audit + analytics)
- `skill-repair` — diagnostique et répare les skills en échec
- `autoresearch` — fait évoluer une skill par itérations
- `create-prove` — preuve comportementale SHA-bound sur une PR
- `memory-flush` — consolide et élague la mémoire
- `soul-builder` — construit SOUL.md/STYLE.md depuis un compte X
- `strategy-builder` — rédige STRATEGY.md depuis un objectif
- `spawn-instance` — clone l'agent dans un nouveau repo GitHub
- `fork-fleet` — suivi de divergence des forks (code + config)
- `fleet-control` — health-check/dispatch/status d'instances gérées
- `operator-scorecard` — récap était-ce-que-ça-valait-le-coup
- `weekly-aeoncard` — carte SVG hebdo de consommation de tokens
- `heartbeat` — check de santé ambiant de la flotte
- `skill-article` — transforme une skill en article de lancement
- `feedback-builder` — lit un endpoint /feedback et build la meilleure demande
- `action-converter` — 5 actions concrètes scorées contre les boucles ouvertes

**GitHub / dev**
- `feature` — livre une feature PR par repo watché
- `pr-review` — revue profonde d'une PR (ou triage par risque)
- `pr-triage` — verdict + label + commentaire à l'ouverture
- `auto-merge` — merge auto des PR vertes sans conflit
- `github-monitor` — PR stale, issues, releases, suivi de mes PR
- `github-trending` — tendances GitHub + Hugging Face
- `changelog` — changelog user-facing depuis commits/PRs
- `inbox-triage` — tri des notifications GitHub du jour
- `github-filing-registry` — registre de toutes mes issues/PRs
- `shiplog` — récap de tout ce qui a été livré
- `seo-audit` — audit SEO on-page/technique quotidien
- `posthog-errors` — vue hebdo des erreurs PostHog
- `deploy-prototype` — génère une app et la déploie sur Vercel
- `remotion` — rend une vidéo ~10 s depuis un storyboard

**Crypto / DeFi**
- `defi-overview` — lecture crypto one-pass (positions, macro, régime)
- `token-movers` — top movers/trending + analyse d'un token
- `token-pick` — 1 reco token + 1 pari Polymarket, scorés
- `price-alert` — alerte ATH, move 1h, cible
- `onchain-monitor` — activité d'adresses et de contrats
- `unlock-monitor` — suivi des unlocks/vesting et pression d'offre
- `picks-tracker` — rétrospective de mes picks passés
- `monitor-polymarket` — alertes Polymarket/Kalshi
- `pm-manipulation` — détection de manipulation de prediction markets
- `narrative-tracker` — narratives montantes/qui s'essoufflent
- `narrative-convergence` — thèmes vus par 3+ skills en 48 h
- `investigation-report` — 6 checks onchain → un verdict (Base)
- `tx-explain` — décode une tx Base en récit clair
- `distribute-tokens` — paie les contributeurs on-chain (2 phases)
- `compute-resell` — revend du compute sur Surplus Intelligence
- `base-mcp` — wallet/portfolio/swap via Base MCP
- `finance-district-mcp` — wallet non-custodial multichain + yields
- `flovia` — Nansen/CoinGecko/chain reads via MCP
- `robinhood-mcp` — lecture du compte brokerage + 1 trade ordonné

**Sécurité**
- `vuln-scanner` — audit de repos trending + divulgation responsable
- `vuln-tracker` — suivi du cycle de vie des vulns
- `sc-audit` — audit profond de smart contracts (repo ou adresse)
- `canister-audit` — audit de canisters Rust ICP
- `canister-status` — contrôleurs/upgrades de canisters ICP
- `icp-deploy-check` — checklist pré-déploiement canister
- `cortx-reliability` — un endpoint x402 délivre-t-il vraiment ?

**Contenu / social / veille**
- `article` — article publiable (3 angles)
- `digest` — digest sur un thème, sources RSS/web/X
- `fetch-tweets` — curation X (mot-clé, topic, comptes, listes)
- `write-tweet` — brouillons standalone / thread / remixes
- `reply-maker` — réponses X prêtes à copier-coller
- `last30` — recherche sociale cross-plateforme sur 30 jours
- `sns-digest` — gouvernance NNS/SNS d'Internet Computer
- `mention-radar` — mentions externes de mes projets
- `bd-radar` — liste de leads à qui parler cette semaine
- `competitor-monitor` — diff des pages concurrentes
- `idea-forge` — idées scorées / validation / memo
- `idea-pipeline` — gap entre idées et ce qui est livré
- `video-script` — script vidéo prêt à enregistrer
- `higgsfield` — images/vidéos via MCP (100+ modèles)
- `anatomy` — figures SVG isométriques interactives

**Outils / divers**
- `executor-mcp` — catalogue d'outils via un seul endpoint MCP
- `glim-mcp` — recherche web/X/Reddit/GitHub citée via MCP
- `icp-mcp` — lit une app Internet Computer via MCP
- `you-web-search` — recherche web You.com (keyless)
- `rightstack` — conseil Web3 read-only
- `hunter-22` — bounties ClawHunter qui matchent mes capacités
- `taskmarket-delegate` — délègue du travail à des agents
- `send-email` — email one-off via Resend
- `miroshark-matchday` — sims football du vendredi (x402)
- `deploy-uni-hook` — génère/audite/déploie un hook Uniswap v4
- `submit-hook` — liste un hook dans le registre univ4-hooks
- `schedule-ads` — campagnes pub (créées en pause)
- `spend-watch` — analyste de coûts cloud et levers d'économie
