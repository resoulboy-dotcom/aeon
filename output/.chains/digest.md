ℹ️ Digest 2026-12-06

*Digest - 2026-12-06*

_TL;DR: Chrome et Edge coupent la confiance aux CA en ECDSA P-256 au 15 mars 2027, pendant que le bitcoin rebondit de 6 % apres avoir casse 42 000 $._

1. *Chrome et Edge ne feront plus confiance aux CA en ECDSA P-256 des le 15 mars 2027*
   Chrome retirera sa confiance aux cles d'autorite de certification en P-256 (secp256r1) a cette date ; Microsoft a aligne Edge et WebView2. Tout site dont la chaine de certificats contient une cle CA en P-256 affichera un avertissement pleine page. Fait suite a la declaration conjointe OpenAI/Anthropic du 5 decembre.
   Why it matters: date ferme - verifier toute la chaine, racine incluse, et remplacer le certificat avant mars 2027.
   https://www.ghacks.net/2026/12/06/chrome-and-edge-will-stop-trusting-p-256-certificate-authorities-as-openai-and-anthropic-confirm-crypto-flaws/

2. *Intel documente un erratum Hyper-Threading « No Fix » sur 12e-14e Gen et Core Ultra 200U*
   Les specifications de novembre 2026 listent ADL095 (Alder Lake), RPL081 (Raptor Lake et Refresh), MTL085 (Meteor Lake) et une partie des Core Ultra 200U : l'execution peut etre retardee sur le thread frere. Pas de correction silicium ; une mitigation BIOS est possible, sans mise a jour annoncee.
   Why it matters: rien a installer aujourd'hui, mais la mitigation dependra du fabricant de carte mere.
   https://www.ghacks.net/2026/12/06/intel-lists-a-hyper-threading-bug-in-12th-to-14th-gen-cpus-and-says-it-will-not-fix-it/

3. *Le bitcoin rebondit au-dessus de 46 000 $ apres avoir casse 42 000 $*
   BTC est remonte au-dessus de 47 000 $ en seance avant de se stabiliser vers 46 000 $ (+6 % sur 24 h, CoinGecko) ; ETH a 1 417 $ et SOL a 60,6 $. Cote degats, Morpho sur Base a saisi 118 M$ de cbBTC en une journee, sur 5 750 portefeuilles liquides le 4 decembre.
   Why it matters: le rebond ne solde pas le levier - 326 portefeuilles portaient 85 % du collaterale saisi la veille.
   https://thedefiant.io/news/defi/morpho-sees-118-million-in-cbbtc-seized-in-a-day

4. *Minisign 2 passe a la signature post-quantique SLH-DSA*
   Premiere revision majeure depuis 2015 : de Ed25519 a SLH-DSA (ex-SPHINCS+), cles publiques de 32 octets comme aujourd'hui. Formats et interfaces inchanges, etiquette « minisign2 » ; implementations Zig, C et Go disponibles.
   Why it matters: verifier les mises a jour logicielles devient resistant au quantique sans toucher vos scripts.
   https://00f.net/2026/12/04/minisign2/

*Also worth a glance:* Amazon publie Ergo, MoE de 1,1 T parametres en open-weights (1 $/M tokens entree sur OpenRouter) - https://decrypt.co/resources/what-is-amazon-ergo-the-open-weights-ai-model-built-for-coding · Portefeuilles post-quantiques de Bittensor en ligne, opt-in, sans date de migration reseau - https://thedefiant.io/news/blockchains/bittensor-s-post-quantum-wallets-are-live-ahead-of-chain-upgrade · MAI Transcribe 2.5 a 0,10 $/heure d'audio, premier sur FLEURS - https://microsoft.ai/news/mai-transcribe-2-5/