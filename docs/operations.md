# Guide d'exploitation

## Inventaire & capacité

1. Créer un compte de consultation autorisé par le propriétaire du SI.
2. Relire le périmètre visé et vérifier TLS, droits et compatibilité.
3. Exécuter l'inventaire, puis la collecte de santé.
4. Vérifier la présence de tous les CSV et du résumé JSON (un échec intermédiaire peut laisser des fichiers incomplets).
5. Comparer les résultats à l'inventaire attendu et à l'historique de supervision.

| Contrôle | Interprétation | Action proposée |
|---|---|---|
| Datastore | Espace libre ≤ 20 % : warning, ≤ 10 % : critical (seuils d'exemple) | Suivre la croissance, snapshots, thin provisioning et exigences du stockage |
| Snapshot | Âge ≥ 3 jours : revue | Identifier le propriétaire et l'usage, vérifier backups et planifier si nécessaire une consolidation approuvée |
| N+1 | Utilisation instantanée comparée à la capacité après perte du plus gros hôte | Valider charge de pointe, réservations, affinités, admission control et capacité de reprise |
| HA / DRS | État remonté, à comparer à la politique | Déterminer si la désactivation est prévue, puis corriger via processus de changement |
| Hôte | Non connecté ou non démarré : revue | Différencier maintenance planifiée et incident |

Les snapshots ne sont pas des sauvegardes. Une métrique de taille absente peut signifier un manque de droits ou d'informations : ne pas assimiler à zéro octet. La réservation N+1 présentée est une estimation conservatrice à l'instant de collecte (CPU et RAM, potentiellement deux hôtes de référence différents), pas un test de panne ni un calcul officiel HA. Elle ne modélise pas les contraintes de stockage, réseau, affinités, réservations ou domaines de panne. Pour les clusters étendus, effectuer une analyse dédiée.

## Avant toute action corrective

- Vérifier le contexte, l'impact, les sauvegardes et les procédures du constructeur.
- Soumettre le changement à validation, communiquer les fenêtres, les critères go/no-go, le retour arrière.
- Mesurer la disponibilité réelle après intervention et documenter les preuves.
- Ne pas désactiver la HA, modifier le DRS, supprimer les snapshots ni lancer un vMotion sur la seule base de ce rapport.

## Données

Conserver les exports dans un espace contrôlé. Les noms d'actifs et informations d'architecture peuvent être confidentiels. Les scripts ne collectent ni mots de passe ni adresses IP invitées. Les champs texte CSV ayant un préfixe de formule courant sont neutralisés, mais traiter tout export comme une source externe avant ouverture dans un tableur.
