# Migration d'une VM vers le stockage NVMe

**Étudiant :** Ahmed-Islam Belkacemi  
**Numéro étudiant :** 300147065  
**Cours :** INF1085 - Linux  
**Serveur Proxmox :** server197  
**VM :** 102 - Ahmed-Linux  

## Objectif

L'objectif de ce laboratoire est de déplacer le disque de ma machine virtuelle Ubuntu du stockage `local-lvm` vers le stockage NVMe `nvme-storage` afin d'utiliser le stockage NVMe disponible sur le serveur Proxmox.

## 1. Vérification du stockage NVMe

La commande suivante permet de vérifier les stockages configurés dans Proxmox :

```bash
pvesm status
```

Le stockage `nvme-storage` est présent et actif sur `server197`.

![Stockage NVMe actif](images/01-stockage-nvme-actif.png)

## 2. Vérification du disque avant la migration

La configuration de la VM 102 a été vérifiée avec :

```bash
qm config 102
```

Avant la migration, le disque `scsi0` de la VM était situé sur :

```text
local-lvm
```

La VM utilisée est `Ahmed-Linux` et son disque possède une capacité de 32 Go.

![Disque avant migration](images/02-disque-avant-migration.png)

## 3. Migration du disque

La VM a été arrêtée avant la migration.

Le disque `scsi0` a ensuite été déplacé vers le stockage NVMe avec :

```bash
qm move_disk 102 scsi0 nvme-storage
```

La copie du disque de 32 Go s'est terminée avec succès à 100 %.

![Migration du disque](images/03-migration-100-pourcent.png)

## 4. Vérification après migration

Après la migration, la configuration indique que `scsi0` utilise maintenant :

```text
nvme-storage:vm-102-disk-0
```

L'ancien volume `local-lvm` apparaît comme `unused0`.

La VM a ensuite été redémarrée :

```bash
qm start 102
qm status 102
```

Le résultat confirme :

```text
status: running
```

![VM après migration](images/04-disque-apres-migration-vm-running.png)

## 5. Vérification du stockage NVMe

La présence du disque de la VM dans le stockage NVMe a été vérifiée avec :

```bash
pvesm list nvme-storage | grep 102
```

Le volume suivant apparaît correctement :

```text
nvme-storage:vm-102-disk-0
```

![Vérification NVMe](images/05-verification-nvme-storage.png)

## Résultat final

| Élément | Résultat |
|---|---|
| Serveur | server197 |
| VM | 102 - Ahmed-Linux |
| Disque | scsi0 |
| Taille | 32 Go |
| Stockage avant | local-lvm |
| Stockage après | nvme-storage |
| Migration | Réussie |
| VM après migration | Running |
| Disque présent sur NVMe | Oui |

## Conclusion

Le disque `scsi0` de la VM 102 `Ahmed-Linux` a été déplacé avec succès de `local-lvm` vers `nvme-storage`.

La configuration a été vérifiée après la migration et la machine virtuelle a redémarré correctement. Le disque apparaît maintenant dans le stockage NVMe de Proxmox.
## Vérification complémentaire

La commande `qm list` confirme que la VM 102 Ahmed-Linux est en cours d'exécution (running), avec 4000 Mo de RAM et un disque de 32 Go.

## Questions de réflexion

### 1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?
Le HDD utilise des disques mécaniques. Le SSD SATA utilise de la mémoire flash. Un SSD NVMe utilise généralement le bus PCIe, offrant des performances supérieures.

### 2. Quel est le rôle d'une partition ?
Elle permet de diviser un disque en plusieurs espaces logiques indépendants.

### 3. À quoi sert un système de fichiers ?
Il permet d'organiser, de stocker et de retrouver les fichiers sur un support.

### 4. Que signifient PV, VG et LV ?
- PV : Physical Volume (volume physique).
- VG : Volume Group (groupe de volumes).
- LV : Logical Volume (volume logique).

### 5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?
Pour allouer dynamiquement l'espace de stockage et faciliter les snapshots.

### 6. Quelle commande affiche les stockages configurés dans Proxmox ?
`pvesm status`

### 7. Quel est l'avantage du NVMe pour les machines virtuelles ?
Il offre des débits élevés et une faible latence, améliorant les performances des machines virtuelles.
