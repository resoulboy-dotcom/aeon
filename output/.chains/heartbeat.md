⚠️ Heartbeat - scheduler muet, heartbeat 4 h en retard

🟡 Scheduler muet 5 h aujourd'hui - 07:05 → 12:05 UTC, aucun run (ni cron natif ni pinger externe).

Conséquence mesurée : le créneau 08:00 de heartbeat n'a pas été dispatché en live. Le tick de 12:05 l'a rattrapé via la fenêtre 23 h, donc ce heartbeat a démarré à 12:06 UTC - environ 4 h de retard. Aucun skill perdu.

C'est une récurrence du trou d'hier (18 h 30), pas un incident nouveau : hier les ticks étaient repartis toutes les 5 min, la cadence mesurée aujourd'hui est d'un tick toutes les 5 h. Les deux chemins (cron GitHub et pinger) ont échoué sur la même fenêtre, alors qu'hier le pinger tenait seul.

État des skills à 12:07 UTC : digest ✅ (dernier succès 2026-12-07 19:08, 75 %), heartbeat ✅ (dernier succès 2026-12-07 20:10, 86 %), 0 échec consécutif, aucun run bloqué. Les 2 issues ouvertes (#1 digest qualité, #2 heartbeat timeout du 07/12) n'ont pas bougé.