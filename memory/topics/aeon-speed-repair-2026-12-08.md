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
