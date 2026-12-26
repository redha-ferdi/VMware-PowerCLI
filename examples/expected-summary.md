# Résultat attendu de la démonstration (calcul de référence)

Les chiffres ci-dessous sont calculés indépendamment à partir de demo.json, et non issus d'une exécution PowerShell.

| Datastore | Libre | État attendu |
|---|---:|---|
| demo-ds-01 | 37,50 % | OK |
| demo-ds-02 | 15,00 % | WARNING |
| demo-ds-03 | 8,00 % | CRITICAL |

| Snapshot | Âge | État attendu |
|---|---:|---|
| before-patch | 1 jour | OK |
| old-test | 6 jours | REVIEW |

Cluster de trois hôtes : capacité CPU restante après retrait du plus gros hôte 128 000 MHz, demande instantanée 71 000 MHz (55,47 %). Capacité RAM restante 512 Go, demande 360 Go (70,31 %). Statut attendu : OK avec seuil de 80 %. Ces données sont fictives et ne constituent pas une mesure de production.
