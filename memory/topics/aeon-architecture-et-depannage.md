# Aeon — Architecture de marche & feuille de route de panne
> Document de référence (2026-12-08). À lire EN PREMIER avant toute réparation.
> Archive chronologique détaillé : `memory/topics/aeon-speed-repair-2026-12-08.md`.

## 1. Comment ça marche QUAND ÇA MARCHE

```
Telegram (@aeonfunbot, chat 7524372351)
   │
   ├─ texte simple ──► fast-path Hoody (service aeon-fast, long-poll)
   │                    → 1 appel api.freepi.ai → réponse 3-5 s
   ├─ /help /skills /status /ping ──► réponses LOCALES instantanées (zéro LLM, zéro GitHub)
   ├─ /digest /heartbeat /health ──► mappés « run:<skill> » → worker
   └─ « ! … » ──► repository_dispatch → messages.yml job « run »
                  → Claude Code (ccr sidecar) → moteur freepi
                  → ./notify (peut être plusieurs) → réponse 1-5 min
Autonomie : crontab Hoody toutes les 30 min → dispatch cron-tick → scheduler GitHub
            → digest 14:00 UTC, heartbeat 08:00 UTC, sans intervention.
```

**Moteur actif** : `api.freepi.ai/v1`, modèle `default`, auth = JWT session free-pi
(secret repo `HMS_API_KEY`, Hoody `HMS_API_KEY`). Valide jusqu'au **2027-03-07**.
**Assurance dormante** : relay `100milionseek` (clé `hms-…` stockée UNIQUEMENT sur son dashboard).

**Garde-fous en place** (testés) : `MSG_MAX_TURNS=20`, `MSG_TIMEOUT=900`, job timeout 75 min,
prompt budgété + multi-notify, fallback no-tools **étiqueté**, 3 tentatives relay,
`POLLINATIONS_FALLBACK` hors-ligne par défaut (vie privée), actions GitHub `selected`
(github-owned + locales seulement), PAT à scopes étroits.

## 2. Historique des pannes — symptôme → cause racine → remède

| # | Symptôme vu | Cause RACINE (prouvée, pas devinée) | Remède appliqué |
|---|---|---|---|
| 1 | Runs absents malgré dispatch 204 | GitHub avait VERROUILLÉ Actions (anti-abuse, 288 ticks/jour) | ticks → 48/jour ; réactivation manuelle dans l'UI (l'API ne peut pas) |
| 2 | « ⚠️ Run échoué (timeout…) » | budget harness 1500 s < durée réelle sur relay lent | `MSG_TIMEOUT` 900, timeout job 75 min |
| 3 | Réponses en 25-46 min | relay 27-60 s/appel × 30-60 tours SANS plafond + contexte fixe 3-4 tours + 0 cache | plafond de tours, prompt budgété, contexte conditionnel, puis moteur freepi (~4 s/appel) |
| 4 | Échec muet au plafond | `error_max_turns` faisait mourir le run sans réponse | fallback no-tools + livraison Telegram (garantie : il y a TOUJOURS une réponse) |
| 5 | « Unknown command: /skills » + boucle | aucune commande locale n'existait ; menu Telegram vide | `handle_local()` (/help /skills /status /ping) + `setMyCommands` |
| 6 | Réponse « partielle » présentée comme sérieuse | le fallback était une session NEUVE sans fichiers | étiquette ⚠️ obligatoire + multi-notify (première réponse après ~6 outils) |
| 7 | Token full-scope dans le chat | vieille habitude, scopes max (delete_repo, admin:org) | rotation, PAT étroit, procédure : secret via terminal/fichier 600, jamais le chat |
| 8 | /skills sous-comptait les skills | regex mono-ligne uniquement | `parse_skills()` pur (mono-ligne + bloc), 14 tests verts |
| 9 | Fuite vie privée potentielle | fallback anonyme envoyait le texte à un tiers | désactivé par défaut, opt-in `POLLINATIONS_FALLBACK=1` |
| 10 | Risque d'effacement par mise à jour amont | mes correctifs vivent dans messages.yml (fichier upstream) | `scripts/operator-fixes-check.sh` (garde rouge/vert, via API Contents) |

## 3. Playbook — la prochaine panne, par symptôme

1. **Plus AUCUNE réponse** → Hoody : `systemctl is-active aeon-fast` ; `tail /var/log/aeon-fast.log`
   (poll_error = normal, s'auto-récupère ; `boot` récent = restart). Si inactif : `journalctl -u aeon-fast -n 30`.
2. **Placeholder « ⏳ » sans suite** → runs GitHub publics :
   `curl https://api.github.com/repos/resoulboy-dotcom/aeon/actions/runs?per_page=5`.
   - `in_progress` > 15 min → timeout en cours, attends l'étiquette secours.
   - `failure` → lire `run/11_Run.txt`, chercher `##[error]` (les 3 causes : timeout, max_turns, gateway 4xx/5xx).
   - AUCUN run créé alors que dispatch=204 → **Actions re-verrouillé** → UI → Settings → Actions → Enable.
3. **Tout est devenu lent** → mesurer le moteur depuis Hoody (curl chronométré sur `LLM_BASE_URL`).
   Si freepi > 20 s/appel : basculer au relay dormant (§ Procédure retour relay ci-dessous).
4. **« Unknown command » sur un /slash** → la commande n'est pas dans `handle_local()` de
   `/usr/local/bin/aeon-fast.py` : l'y ajouter (fonction pure, testable) OU c'est voulu (dispatch worker).
5. **Réponse étiquetée « secours »** → budget épuisé : `MSG_MAX_TURNS` 20→30, ou demande à découper.
6. **401 sur le moteur** → JWT freepi révoqué/expiré → l'utilisateur relance `free-pi` (login GitHub) →
   copier `~/.free-pi/agent/credentials.json:token` dans le secret repo `HMS_API_KEY` + Hoody `HMS_API_KEY`.
7. **Garde rouge** (`bash scripts/operator-fixes-check.sh`) → une update a écrasé messages.yml →
   ré-appliquer les commits « OP-FIX » (visibles dans `git log --oneline -- .github/workflows/messages.yml`).
8. **Digest/heartbeat absent** → crontab Hoody (`crontab -l`, doit être `*/30`), log `aeon-cron-tick.log`
   (http=204 = OK ; 401 = token Hoody mort → §7 rotation).

### Procédure retour au relay dormant (assurance, ~5 min)
1. Repo : secret `HMS_API_KEY` = clé `hms-…` (dashboard 100milionseek) ; vars : `HMS_BASE_URL` VIDER,
   `HMS_MODEL=deepseek-v4.1-flash-free`, `HMS_MAX_TOKENS=65536`.
2. Hoody `/etc/aeon-fast.env` : `HMS_API_KEY=hms-…`, `LLM_BASE_URL=https://100milionseek.top/v1`,
   `LLM_MODEL=deepseek-v4.1-flash-free`, `LLM_MAX_TOKENS=700` ; `systemctl restart aeon-fast`.
3. Test : 1 curl chronométré + 1 dispatch « ! ping ».

## 4. Inventaire des lieux (où est quoi)
- **Hoody** : `/usr/local/bin/aeon-fast.py` (fast-path + commandes locales + parse_skills),
  `/etc/aeon-fast.env` (600), `/etc/aeon-github-token` (600), `aeon-cron-tick.sh`,
  logs `/var/log/aeon-fast.log` + `aeon-cron-tick.log`, tests `/tmp/test2.py` (14 checks).
- **GitHub repo** `resoulboy-dotcom/aeon` : workflows `messages.yml` (run/route/poll) + `aeon.yml` (skills),
  secrets : `HMS_API_KEY`(JWT), `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID` ;
  variables : `MSG_TIMEOUT=900`, `MSG_MAX_TURNS=20`, `HMS_BASE_URL`, `HMS_MODEL`, `HMS_MAX_TOKENS` ;
  garde : `scripts/operator-fixes-check.sh`.
- **Libre-pi local** (machine de l'opérateur) : `~/.free-pi/agent/credentials.json` = source du JWT.
- **Dashboard 100milionseek** : seule copie de la clé `hms-…` de secours.

## 5. Ce qui reste OUVERT
- Point #3 des doutes : quota crédits freepi/jour non mesuré en usage lourd ; `inference.freepi.ai`
  (clé `ak_` valide) en hang le 2026-12-08 — retester ; si vivant, remplacer le JWT par la clé ak_.
- Rotation du PAT GitHub dès que possible (déjà exposé dans un chat une fois).
