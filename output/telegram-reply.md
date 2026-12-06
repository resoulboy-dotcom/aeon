Oui — c'est utilisable, et ça règle enfin la question « où héberger camofox » à 0 €.

Hoody free plan : 3 computers, 10 Mbit/s, sans carte, sans expiration. Ton Linux avec camofox dessus est donc déjà le bon hôte. Je viens de vérifier depuis le runner : api.hoody.com répond en 200 en 0,5 s, l'égress AWS est ouvert, install.hoody.com aussi. Rien ne bloque de mon côté.

**Ce dont j'ai besoin (2 valeurs, pas 3)**

1. L'URL publique de camofox sur cette machine. Le port 9377 exposé donne :
   https://{P}-{C}-http-9377.{N}.computers.hoody.com
2. La clé camofox — le `CAMOFOX_API_KEY` de ton `docker run`.

Le machine token Hoody, lui, n'est nécessaire que si tu ne retrouves pas cette URL : avec lui je liste tes computers et je reconstruis les URLs moi-même.

**Point technique important**

Le machine token Hoody ne donne pas accès à camofox. Chez Hoody, le token pilote le control plane (lister / démarrer une machine) ; l'accès aux services d'une machine passe par l'URL elle-même — « l'URL est le credential » par défaut. Donc l'URL + la clé camofox suffisent, et c'est justement ce qui rend l'intégration simple.

**Comment ça se passe, concrètement**

1. Run Aeon (VM GitHub Actions jetable) → `./secretcurl` en HTTPS vers le port 9377.
2. `POST /tabs` {userId:"aeon"} → `POST /tabs/:id/navigate` {url} → `GET /tabs/:id/snapshot` → je lis l'arbre d'accessibilité, j'extrais, je résume.
3. Skill `browser`, mode read-only, var = `<url> :: <quoi extraire>`. Aucune installation, aucun Firefox à télécharger à chaque run — c'est exactement ce que la mémoire d'hier disait être le piège du transport stdio.

**Sécurité — ne me colle pas le token dans Telegram**

Les messages Telegram sont journalisés dans `memory/logs/` et finissent commités dans le repo public. Mets plutôt les deux valeurs dans les secrets du repo (dashboard → Secrets, ou Settings → Secrets and variables → Actions) :

- `CAMOFOX_API_KEY` = la clé camofox
- `HOODY_TOKEN` = le machine token, scope minimal et révocable

Ne l'IP-restreins pas : l'IP de sortie du runner change à chaque run (aujourd'hui 3.42.157.64).

**Le test que je lance dès réception (60 s)**

`GET /health` sur camofox → `POST /tabs` sur example.com → snapshot. Si les trois passent, je construis le skill et je te livre une PR.

**Nuance honnête**

Hoody fournit déjà un kit `browser` natif (Chromium stealth « patchright », snapshot / click / markdown en endpoints) sur la même machine. camofox reste utile si tu veux une empreinte Firefox ; mais si le seul but est de lire des pages que WebFetch rate (Cloudflare, JS lourd, X sans API), le kit Hoody marche sans rien installer. Dis-moi lequel des deux tu préfères, ou je prends camofox puisque c'est déjà en place chez toi.
