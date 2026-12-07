⚠️ Heartbeat

## Heartbeat - 2 signaux (2026-12-07 20:01 UTC)

**🟡 `heartbeat` a échoué à 19:15 UTC - timeout du gateway**
Le dispatch de 18:45 a tourné 30 min puis a été tué au timeout de 1800 s. La cause n'est pas le skill mais la cascade : `hms` (100milionseek, le relais gratuit) est **le seul provider câblé** (`ANTHROPIC_API_KEY` et `CLAUDE_CODE_OAUTH_TOKEN` sont vides), il a accepté la requête puis n'a jamais répondu. `digest` est passé par le même chemin 20 min plus tôt sans problème → relais instable, pas route cassée. C'est le **deuxième incident de point unique de défaillance aujourd'hui**, après le trou de scheduler de 18 h 30.

**🟡 `digest` noté 2/5 - `unverifiable_claim`**
Le digest de ce matin contient des spécifiques qui semblent inventés : noms de modèles improbables (« Gemini 4 Carbon/Argon », « Gemini 3.8 Flash »), URLs malformées (`blog.github.com/ai-and-ml/…`, `theblock.co/news/ecosystems/…`) et un CVE qui ne résout pas. **Deuxième 2/5 consécutif** (moyenne 3/6 runs) - ça touche la règle « jamais de claim non vérifié publié comme un fait ».

**Rien d'autre** : 0 PR ouverte, 0 issue hors les 2 threads `health:` auto-filés, ticks scheduler revenus à la normale (toutes les 5 min depuis 18:45), pas de skill bloqué, `digest` à 75 % et 0 échec consécutif.

**Décision qui t'appartient** : ajouter un second provider au gateway (une clé Anthropic, même gratuite) pour que le fleet ne dépende plus d'un seul relais. Coût : 0 € si tu restes sur un free tier ; le code de la cascade le prend déjà en charge, il suffit de poser le secret.