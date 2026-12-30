# VMware PowerCLI | Redha Ferdi

**pinkred VMware & PowerCLI Lab — Redha Ferdi**

*Architecture de virtualisation · Exploitation vSphere, résilience et automatisation*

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

Les exemples reposent sur des données fictives. Les scripts sont destinés à la collecte et au reporting ; leur qualification sur une plateforme vSphere autorisée est requise avant usage opérationnel.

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

La cohérence des données de démonstration a été vérifiée. Le dépôt fournit 12 assertions hors ligne et un workflow GitHub Actions ; leur exécution PowerShell reste à confirmer. Les collecteurs n'ont pas fait l'objet d'une recette sur vCenter. Les seuils de démonstration sont fictifs et modifiables.

## Interface de démonstration

[Ouvrir le tableau de bord](dashboard/index.html) en local après téléchargement du dépôt (double-clic sur le fichier HTML). Aucun serveur, compte, dépendance externe ni accès réseau requis. Les indicateurs utilisent les exemples existants ; les résultats ne représentent pas un système réel.

Projet personnel de démonstration technique, développé dans le cadre de ma veille technologique et de ma démarche d'amélioration continue.

**Redha Ferdi — Infrastructure & Operations / IT Architecture / Cybersecurity**

**Redha Ferdi | pinkred**
