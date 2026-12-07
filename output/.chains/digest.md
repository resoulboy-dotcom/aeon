ℹ️ Digest - 07/12/2026

*Digest - 07/12/2026*

_TL;DR: Les clés de signature des releases HashiCorp volées via GitHub, Google double le tarif de l'API Gemini, et le bitcoin rebondit à 47,8 k$._

1. *HashiCorp : les clés de signature des releases volées via GitHub*
   Deux comptes bots compromis le 5 décembre ont poussé dans 12 dépôts des workflows exfiltrant les secrets CI/CD. Touchés : Vault, Packer, Terraform, les providers AWS/Google/Azure et le portail dev - dont un token Vercel permettant de modifier les liens de téléchargement. Aucun code malveillant sur une branche par défaut, mais les clés de signature de production sont parties.   Why it matters: une signature valide ne prouve plus l'origine d'un binaire HashiCorp - gèle les upgrades, garde tes lock files.
   https://www.bleepingcomputer.com/news/security/hashicorp-github-breach-exposes-keys-used-to-publish-software/

2. *Google double le tarif API de Gemini 4 Carbon et Argon*
   Fin des remises de lancement de 50 % : entrée de 2 à 4 $ et sortie de 10 à 20 $ par million de tokens. Gemini 3.8 Flash suit le 1er janvier 2027 ; les requêtes Argon basculent vers Carbon le 15 décembre.
   Why it matters: tout agent routé vers Gemini Coding voit sa facture ×2 d'ici le 1er janvier.
   https://www.theregister.com/ai-and-ml/2026/12/07/google-doubles-api-prices-for-gemini-coding-models/5315004

3. *Exchange Server : zéro-day CVE-2026-145693 exploité, aucun patch*
   Un e-mail piégé exécute du JavaScript arbitraire dans Outlook Web Access. Exchange SE est concerné, 2016/2019 aussi mais plus supportés. Microsoft ne livre qu'une mitigation d'urgence (EEMS automatique ou EOMT manuel).
   Why it matters: elle casse l'impression de calendrier OWA et ne protège pas les sessions IE.
   https://www.bleepingcomputer.com/news/security/microsoft-warns-of-exchange-server-zero-day-exploited-in-attacks/

4. *Copilot Fusion passe 1er du Coding Agent Index à un tiers du coût*
   L'orchestration multi-modèles de GitHub choisit workflow, modèle et effort à chaque tour. Index Artificial Analysis v2.1 : 60 points à 4,13 $ par tâche, contre 58 points et 12,61 $ pour Claude Code avec Opus 5.5.
   Why it matters: le coût par tâche devient un critère de benchmark standard.
   https://blog.github.com/ai-and-ml/copilot-fusion-1-among-coding-agents-at-one-third-the-cost/

5. *Neuf poids lourds financent des signatures post-quantiques pour Bitcoin*
   BlackRock, Fidelity, Coinbase, Strategy, ARK, Anchorage, Block, Blockstream et Galaxy financeront et testeront les upgrades ; neuf développeurs livrent des drafts fin janvier.
   Why it matters: le risque quantique passe de la rumeur à un chantier financé avec échéance.
   https://www.theblock.co/news/ecosystems/2026-12-07-bitcoin-security-consortium-blackrock-coinbase-strategy-post-quantum-signatures-451113

*Also:* ICE accepte l'USDC en collatéral des futures crypto dès le 21 décembre · TeamViewer : chaîne RCE CVSS 10.0 · Ethereum Foundation classe BN254 non sûr, retraits demandés sur Tornado Cash.