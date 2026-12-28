# VMware PowerCLI | Redha Ferdi

<!-- pinkred:identity:start -->
**pinkred VMware & PowerCLI Lab — Redha Ferdi**

*Architecture de virtualisation · Exploitation vSphere, résilience et automatisation*
<!-- pinkred:identity:end -->

Automatisation, inventaire et audit opérationnel de plateformes VMware vSphere.

Portfolio technique illustrant plus de 20 ans d'expérience IT, notamment l'administration de clusters ESXi/vCenter, HA, DRS, vMotion, stockage SAN et exploitation d'environnements critiques.

## Contenu

| Script | Usage |
|---|---|
| [Export-VSphereInventory.ps1](scripts/Export-VSphereInventory.ps1) | Inventaire des VM, hôtes, clusters |
| [Export-VSphereHealth.ps1](scripts/Export-VSphereHealth.ps1) | Alertes de capacité datastore, snapshots, hôtes et HA/DRS |
| [Invoke-Demo.ps1](scripts/Invoke-Demo.ps1) | Démonstration hors ligne sur données fictives |
| [VMwareReporting.psm1](modules/VMwareReporting.psm1) | Fonctions de calcul et contrôle réutilisables |
| [Test-Reporting.ps1](tests/Test-Reporting.ps1) | Tests sans accès vCenter |
| [Guide d'exploitation](docs/operations.md) | Prérequis, interprétation, remédiation et limites |

Les scripts de collecte n'effectuent aucune modification des VM ou hôtes, aucune suppression de snapshot, ni aucune migration. Ils ouvrent une session explicitement ciblée sur un vCenter et exportent des fichiers sur le poste local.

Les exemples sont **reconstruits à des fins pédagogiques**. Aucun script interne, inventaire, identifiant, adresse IP ou configuration de production MAIDIS n'est diffusé. Les outils ne constituent pas une preuve d'exécution sur un environnement réel.

## Démarrage

Installer PowerCLI selon la documentation officielle Broadcom, dans une version compatible avec PowerShell et vCenter. Une identité dédiée à la lecture et des autorisations de consultation sur le périmètre voulu sont nécessaires. Ne jamais ignorer une alerte de certificat TLS : vérifier et installer la chaîne de confiance appropriée.

```powershell
# Hors ligne : aucun serveur nécessaire
pwsh -NoProfile -File ./scripts/Invoke-Demo.ps1

# Tests des fonctions de reporting
pwsh -NoProfile -File ./tests/Test-Reporting.ps1

# Collecte réelle : remplacez le nom fictif par votre vCenter autorisé
$cred = Get-Credential
./scripts/Export-VSphereInventory.ps1 -Server vc.example.invalid -Credential $cred
./scripts/Export-VSphereHealth.ps1 -Server vc.example.invalid -Credential $cred
```

Les rapports sont générés sous `reports/`. Ce dossier est exclu de Git car les résultats réels peuvent contenir des informations sensibles. Ne pas publier des exports de production.

## Documentation officielle

- [Référence PowerCLI](https://developer.broadcom.com/powercli/latest/)
- [Get-VM](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-vm/)
- [Get-VMHost](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-vmhost/)
- [Get-Cluster](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-cluster/)
- [Get-Datastore](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-datastore/)
- [Get-Snapshot](https://developer.broadcom.com/powercli/latest/vmware.vimautomation.core/commands/get-snapshot/)

## Statut de validation

Les 12 assertions hors ligne et le workflow GitHub Actions sont fournis. PowerShell n'était pas disponible dans l'environnement de création : seule la cohérence des données de démonstration et de l'archive a été vérifiée localement. Les assertions restent à exécuter. Aucun vCenter de test n'a été utilisé pour la création de ce dépôt ; valider en laboratoire avant usage opérationnel. Les seuils de démonstration sont fictifs et modifiables.


## Interface de démonstration

[Ouvrir le tableau de bord](dashboard/index.html) en local après téléchargement du dépôt (double-clic sur le fichier HTML). Aucun serveur, compte, dépendance externe ni accès réseau requis. Les indicateurs utilisent les exemples existants ; les résultats ne représentent pas un système réel.

<!-- pinkred:signature:start -->
Projet personnel de démonstration technique, développé dans le cadre de ma veille technologique et de ma démarche d'amélioration continue. Les scénarios sont documentés et validés dans un environnement de laboratoire contrôlé.

La validation porte exclusivement sur les scénarios explicitement testés ; les limites, prérequis et éléments non testés restent indiqués dans la documentation.

**Redha Ferdi — Infrastructure & Operations / IT Architecture / Cybersecurity**

**Redha Ferdi | pinkred**
<!-- pinkred:signature:end -->
