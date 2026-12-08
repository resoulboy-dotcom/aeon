# Réparation vitesse & fiabilité d'Aeon — 2026-12-08 (feuille de route suivie)

## Problème d'origine
Chaque message « ! » (chemin lourd GitHub) mettait **25 à 46 minutes**, parfois échouait
(timeout 1500 s). Cause mesurée, pas supposée : le worker Claude Code sur le relay gratuit
100milionseek faisait **30 à 60 appels LLM** (27–60 s chacun, 502/503 en pointe), sans
plafond de tours, sans cache (5,4 M tokens/run), avec un overhead fixe de 3–4 tours
(lecture obligatoire de MEMORY.md + parcours des 94 skills à chaque message).

## Ce qui a été fait (dans l'ordre)
1. **S1 — Token GitHub** : ancien `ghp_…` full-scope révoqué ; nouveau token à scopes
   étroits installé sur Hoody (`/etc/aeon-fast.env`, 600) → dispatchs `http=204`, runs revivants.
2. **R1 — Plafond de tours** : variable de repo `MSG_MAX_TURNS` (défaut 5) +
   `--max-turns` passé à run-harness dans `messages.yml`.
3. **R1+ — Prompt budgété** : instructions « relay lent, budget strict, réponds AVANT ton
   dernier tour, ne cherche pas un chemin inexistant, ne charge pas MEMORY.md/skills si
   inutile ».
4. **Garantie dure** : sur `error_max_turns`, le workflow relance **une fois en `--no-tools`**
   (réponse directe unique, ne peut pas échouer sur les tours) et livre le texte sur Telegram
   → plus jamais de « ⚠️ Run échoué » silencieux ; message d'échec distinct si le secours échoue aussi.
5. **H1 — Sécurité Actions** : `allowed_actions: selected` (GitHub-owned + créateurs vérifiés
   + actions locales ; toute action tierce non vérifiée refusée).
6. **F1 — Filet fast-path** : `aeon-fast.py` fait 2 tentatives relay puis **Pollinations
   anonyme** en dernier recours pour les simples chats (journalisé `fallback_pollinations`).
7. **F2 — Verdict Pollinations** : testé, ÉCARTÉ comme moteur du worker (413 payload > ~50 Ko,
   503 en rafale) ; conservé comme filet de chat uniquement.

## Résultats mesurés (même demande « liste tes skills », avant → après)
- Durée : **46 min → 4 min 35 s** (run `48063408408` success ; fallback no-tools livré).
- Échoués silencieux : **impossible désormais** (deux étages de secours).
- Tokens/run : 5,4 M → ~270 K (5 tours × ~30 K contexte).
- Ticks : 288/j → 48/j (la veille) ; dispatch 100 % (529/529).

## Réglages disponibles sans toucher au code
- Variable `MSG_MAX_TURNS` : 5 = cible 2–4 min ; monter à 8–10 pour des tâches lourdes.
- Variable `MSG_TIMEOUT` : 900 s actuellement (garde-flop mur).
- `GATEWAY_ORDER` (llm-gateway.sh) : l'ordre des providers si d'autres clés sont ajoutées.

## Ce qui reste ouvert
- **Clé free-pi** promise par l'opérateur (moteur potentiellement 10× plus rapide) — à brancher
  dans `llm-gateway.sh` provider `hms` ou en variable `LLM_MODEL`/`HMS_MODEL`.
- Rotation du token GitHub après chaque exposition dans un chat (procédure S1 : 2 min).

## Addendum 2026-12-08 (après-midi) — moteur free-pi branché, objectif 2-4 min dépassé
- **Nouveau moteur** : `api.freepi.ai/v1` (modèle `default` = deepseek-v4-flash-0731), auth = **session JWT free-pi** (valide jusqu'au 2027-03-07). Mesuré depuis le VPS : 3-4 s/appel, tool-calling OK, contexte 60k OK, max_tokens 32k OK.
- **Le switch est 100 % config, zéro code** : secret repo `HMS_API_KEY` = JWT ; variables repo `HMS_BASE_URL`, `HMS_MODEL=default`, `HMS_MAX_TOKENS=32000` (passées au gateway par commit workflow) ; sur Hoody `LLM_BASE_URL/LLM_MODEL/LLM_MAX_TOKENS=2000` (modèle à reasoning : budget 700 → réponses vides).
- **Résultat E2E mesuré** : même demande « liste tes skills » → **1 min 19 s success** (5 tours + fallback no-tools livré en secondes). Avant : 46 min.
- **Clé ak_** : valide sur `inference.freepi.ai/v1/models`, mais l'endpoint de ce service répond pas (hang) — à retester plus tard ; si revive, remplacer le JWT par la clé ak_ (propre et durable).
- **Assurance dormante — décision opérateur : GARDER le relay 100milionseek** (zéro appel tant qu'inactif). Attention : la clé relay `hms-PeBw…` ne vit PLUS dans le système (remplacée par le JWT freepi partout) — sa seule copie est sur le dashboard 100milionseek.top.

  **Procédure de retour au relay (si freepi meurt / JWT expiré, ~5 min)** :
  1. Repo : secret `HMS_API_KEY` = la clé `hms-…` du dashboard 100milionseek ; variables `HMS_BASE_URL` = VIDER (le défaut du gateway est déjà l'endpoint 100milionseek), `HMS_MODEL=deepseek-v4.1-flash-free`, `HMS_MAX_TOKENS=65536`.
  2. Hoody (`/etc/aeon-fast.env`) : `HMS_API_KEY=hms-…`, `LLM_BASE_URL=https://100milionseek.top/v1`, `LLM_MODEL=deepseek-v4.1-flash-free`, `LLM_MAX_TOKENS=700` (le relay n'est pas un modèle reasoning) ; `systemctl restart aeon-fast`.
  3. Vérifier : `curl` 1 appel court depuis le VPS + un dispatch « ! » test.
  Doctrine une-clé respectée : un seul moteur ACTIF à la fois, l'autre dort sur son dashboard.
- **À retester à l'occasion** : `inference.freepi.ai` (clé ak_ valide, service en hang ce jour-là). S'il revient, remplacer le JWT par la clé ak_ (plus propre, pas de date d'expiration de session).

## Addendum 2026-12-08 (soir) — fin de la boucle « Unknown command / réponse partielle »
Symptôme opérateur : `/skills` → « Unknown command » (route job) ; `! skills` → réponse partielle
sans lecture de fichiers (fallback sans outils, session fraîche sans contexte) ; texte simple →
renvoi vers `!` → **boucle fermée sans résultat**.

Causes confirmées par boucle de test (RED→GREEN, `/tmp/test_loop.py` sur Hoody) :
1. aucune commande slash locale n'existait côté bot ;
2. plafond de tours (5) trop bas pour un vrai travail → fallback qui répond SANS avoir rien lu ;
3. le menu Telegram ne listait rien → l'opérateur devinait les commandes.

Corrections (toutes vérifiées) :
- **Commandes locales instantanées** dans `aeon-fast.py` (`handle_local`) : `/help` (mode d'emploi),
  `/skills` (lit aeon.yml en direct via raw.githubusercontent — zéro GitHub Actions, zéro LLM),
  `/status` (5 derniers runs via API publique), `/ping`. `/digest` `/heartbeat` `/health` → mappés
  sur `run:<skill>` dispatchés au worker (plus jamais « Unknown command »).
- **Menu Telegram enregistré** (`setMyCommands`, ok:true) : help/skills/status/ping/digest/heartbeat visibles au « / ».
- **MSG_MAX_TURNS=20** + consigne **multi-notify** dans le prompt : première réponse exploitable après
  ~6 appels d'outils max, version complétée ensuite. Vérifié : run lourd complet **4 min 51 s success
  sans toucher le plafond ni le fallback**.
- Placeholder mis à jour : « réponse ~1-3 min. Raccourcis : /help /skills /status. »
- SYSTEM prompt du fast-path interdit désormais d'envoyer l'utilisateur dans une consigne circulaire.

Le fallback sans outils reste le dernier filet (réponse honnête « partielle »), mais n'est plus
jamais le chemin normal d'une demande de liste.

## Addendum 2026-12-08 (nuit) — durcissement des 5 doutes (points 1,2,4,5,6)
1. **#1 Anti-ré-écrasement** : `scripts/operator-fixes-check.sh` (via API Contents, anti-cache, `GH_TOKEN` optionnel) ROUGIT si le cap de tours, le multi-notify, le fallback étiqueté ou les variables HMS_* disparaissent de messages.yml. À lancer après toute mise à jour amont (`bash scripts/operator-fixes-check.sh; echo $?`).
2. **#2 Fallback honnête** : la réponse de secours sans outils est désormais PRÉFIXÉE « ⚠️ Réponse de secours générée SANS relecture des fichiers » — plus jamais d'hallucination présentée comme une lecture.
3. **#4 Parseur /skills** : `parse_skills()` pur (mono-ligne + BLOC), testable hors réseau. Il trouve 3 actifs (digest, heartbeat, **jsonrender** — que l'ancien regex manquait) sur 94. Boucle de test : `/tmp/test2.py` sur Hoody, 14/14 PASS.
4. **#5 Vie privée** : le filet Pollinations anonyme est **DÉSACTIVÉ par défaut** (aucun texte d'utilisateur ne part chez un tiers anonyme) ; 3 tentatives relay à la place. Réactivation : `POLLINATIONS_FALLBACK=1` dans /etc/aeon-fast.env.
5. **#6 Actions** : `verified_allowed:false` — ne restent autorisées que les actions GitHub-officielles + locales (foundry-rs n'est utilisé qu par des skills désactivés ; s'il faut un jour sc-audit, ajouter le motif dans l'UI Actions).
Point #3 (JWT freepi / quota crédits / clé ak_ sur inference) : reste ouvert, dépend du service.
