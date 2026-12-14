# Storage — Liza Benhammouche

**INF1085 · 300151835**

## Migration initiale de scsi0

Le 8 décembre 2026, sur `server198`, j’ai déplacé le disque virtuel `scsi0` de 40 Gio de **201 (Liza-VM)** via **Hardware → Disk Action → Move Storage**. La tâche **VM 201 - Move disk** affiche **OK**.

| Vérification dans Hardware | Volume |
| --- | --- |
| Disque actif avant | `local-lvm:vm-201-disk-0` |
| Disque actif après | `nvme-storage:vm-201-disk-0` |
| Copie source conservée comme `Unused Disk 0` | `local-lvm:vm-201-disk-0` |

La VM est restée démarrée pendant la migration. Le [tableau du cours](../../3.VMs/.scripts/Check.md) confirme le **VMID 201**.
<img width="1431" height="598" alt="Disques de la VM 201 après la migration vers nvme-storage" src="https://github.com/user-attachments/assets/462d1aba-1057-4697-96aa-54f6b18333b5" />

## Procédure en ligne de commande

Dans les commandes ci-dessous, utiliser `201` comme VMID.

1. Sur l’hôte Proxmox attribué, confirmer le VMID, le disque à déplacer et l’espace libre sur `nvme-storage`.

```bash
qm list
qm config 201
pvesm status
```

2. La commande suivante documente la migration déjà effectuée. Si `scsi0` pointe déjà vers `nvme-storage`, passer directement aux vérifications de l’étape 3.

```bash
qm move_disk 201 scsi0 nvme-storage
```

3. Contrôler les volumes associés à la VM et son état.

```bash
qm config 201
pvesm list nvme-storage --vmid 201
pvesm list local-lvm --vmid 201
qm status 201
```

Les captures de Proxmox et d’Ubuntu ci-dessous documentent les volumes et le démarrage. Les commandes ci-dessus permettent de reproduire la vérification sur l’hôte.

## Questions de réflexion

1. **HDD, SSD SATA et SSD NVMe** — Le HDD utilise des plateaux mécaniques. Le SSD SATA utilise de la mémoire flash reliée en SATA. Le SSD NVMe utilise de la mémoire flash reliée en PCIe et offre généralement un débit supérieur et une latence plus faible.
2. **Partition** — Elle divise un disque en zones utilisables séparément.
3. **Système de fichiers** — Il organise les fichiers et les répertoires et gère leur stockage.
4. **PV, VG, LV** — Un PV est un volume physique. Un VG regroupe un ou plusieurs PV. Un LV est un volume logique créé à partir de l’espace d’un VG.
5. **LVM-Thin** — Il alloue les blocs à mesure que les VM écrivent des données et permet de créer des instantanés. Il faut surveiller l’espace du pool.
6. **Stockages Proxmox** — `pvesm status`.
7. **Intérêt du NVMe** — Sa faible latence et son débit accélèrent les lectures et écritures des VM, en particulier quand plusieurs VM sollicitent le stockage.

## Vérifier le stockage du groupe 2

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
pvs
vgs
lvs -o lv_name,vg_name,lv_attr,data_percent,metadata_percent
pvesm status
```

Le stockage attendu est `nvme-storage` de type `lvmthin`. S’il manque, identifier le disque réservé au laboratoire et confirmer qu’il est libre avant d’appliquer la [procédure du cours](../README.md). Après la migration, comparer `qm config 201` avant et après, puis démarrer la VM et vérifier SSH. Si le disque source apparaît encore sous `unusedN`, confirmer le fonctionnement du nouveau disque et la disponibilité d’une sauvegarde avant de demander la suppression de la copie source pour libérer `local-lvm`.

## Configuration avant la copie du disque détaché

La [configuration matérielle de la VM 201](../../3.VMs/300151835/README.md) permet de distinguer les trois entrées.

| Entrée | Interprétation |
|---|---|
| `scsi0` | Disque de 40 Gio déplacé vers `nvme-storage`. |
| `scsi1` | Second disque de 32 Gio sur `local-lvm`, prévu pour Ubuntu. |
| `unused0` | Ancienne copie du disque de 40 Gio conservée sur `local-lvm`. |

Après le démarrage, `lsblk` et `df` permettent de repérer la partition de démarrage et le volume monté sur `/`.


## Contrôle des volumes dans Proxmox le 13 décembre 2026

Dans **VM Disks**, le stockage `nvme-storage` de type LVM-Thin contient `vm-201-disk-0` au format raw, de 40 Gio. Sur `local-lvm`, deux volumes raw apparaissent pour la VM 201 : `vm-201-disk-0` de 40 Gio et `vm-201-disk-1` de 32 Gio.

Le nom `vm-201-disk-0` existe donc sur les deux stockages. Dans **Hardware**, le préfixe `nvme-storage` identifie le disque actif `scsi0`. La copie de 40 Gio sur `local-lvm` figure sous **Unused Disk 0**. L’installateur Ubuntu propose le disque de 32 Gio `scsi1` pour le partitionnement guidé avec LVM.


## Partitionnement Ubuntu sur le disque de 32 Gio

Le 13 décembre 2026, j’ai validé le plan guidé sur `scsi1`. Le journal de l’installateur identifie la cible comme `disk-sdb` et indique la création des partitions, du groupe de volumes et du volume logique.

| Élément du plan validé | Taille | Fonction |
| --- | ---: | --- |
| Partition 1 | 1 Mio | Amorçage GRUB en mode BIOS |
| Partition 2 | 2 Gio | `/boot` en ext4 |
| Partition 3 | 29,997 Gio | Volume physique du groupe `ubuntu-vg-1` |
| Volume logique `ubuntu-lv` | 14,996 Gio | Racine `/` en ext4 |

Dans `ubuntu-vg-1`, environ 15 Gio restent disponibles pour agrandir un volume ou en créer un autre. Cet espace appartient au groupe LVM dans Ubuntu. Proxmox mesure séparément l’espace utilisé sur le stockage `local-lvm` de l’hôte.


## Vérification LVM dans la VM 201

La commande `pvs` associe `/dev/sdb3` à `ubuntu-vg-1`. La commande `vgs` indique 15 Gio libres dans ce groupe et `lvs` affiche le volume logique `ubuntu-lv` d’environ 15 Gio. La racine apparaît sous `/target` pendant l’installation.

![Relevé des partitions et volumes sur ubuntu-300151835](https://github.com/user-attachments/assets/4543e7a4-c231-47e0-9956-5495093b3905)

## Contrôle après le démarrage d’Ubuntu

Dans la VM 201, `/dev/sdb` (32 Gio, `scsi1`) porte le système. La partition `/dev/sdb2` est montée sur `/boot`. Le volume logique `ubuntu-lv` du groupe `ubuntu-vg-1` est monté sur `/`. Le disque `/dev/sda` (40 Gio, `scsi0`) apparaît sans point de montage.

![Disques et points de montage après le démarrage de la VM 201](https://github.com/user-attachments/assets/d81c6d98-ed97-4efb-8914-89e6f0072bcf)

À cette étape, Proxmox indiquait `local-lvm:vm-201-disk-0` sous **Unused Disk 0**. Le disque système de 32 Gio portait la référence `local-lvm:vm-201-disk-1`.

## Mesures avant le transfert du disque détaché

`qm config 201` indique `boot: order=ide2;scsi1`. Après le lecteur virtuel, le démarrage se fait sur `scsi1`. Les listes de volumes filtrées avec `--vmid 201` confirment les trois références.

| Entrée | Stockage et volume | Capacité |
| --- | --- | ---: |
| `scsi0` | `nvme-storage:vm-201-disk-0` | 40 Gio |
| `scsi1` | `local-lvm:vm-201-disk-1` | 32 Gio |
| `unused0` | `local-lvm:vm-201-disk-0` | 40 Gio |

<img width="461" height="176" alt="Configuration de la VM 201 et volumes des deux stockages" src="https://github.com/user-attachments/assets/353a98b1-dbce-4994-b432-9cb27f197db8" />

Pour les deux volumes nommés `vm-201-disk-0`, `lvs` affiche un taux d’allocation de 100 % dans `nvme-vg` et de 0,73 % dans `pve`. Pour la copie source, cela représente environ 0,29 Gio de blocs alloués sur 40 Gio virtuels. Ces valeurs ne permettent pas de confirmer que les contenus sont identiques. La vue **Backup** de la VM sur `local` était vide lors du contrôle.

<img width="455" height="59" alt="Allocation des deux volumes de 40 Gio dans leurs groupes respectifs" src="https://github.com/user-attachments/assets/f7e353c5-6814-45ae-89da-994d8add1801" />

## Transfert du disque détaché vers le NVMe

Dans **VM 201 → Hardware**, j’ai sélectionné `local-lvm:vm-201-disk-0`, puis **Disk Action → Move Storage**. J’ai choisi `nvme-storage` et laissé **Delete source** décoché pour vérifier la copie avant de libérer le volume d’origine. Le journal confirme le transfert de 40 Gio sur 40 Gio et indique **TASK OK**.

<img width="485" height="106" alt="Fin du transfert à 100 % et conservation de la source sous unused1" src="https://github.com/user-attachments/assets/12d911b1-e7bc-44ab-ade0-509fb64e70ae" />

Proxmox a attribué `unused0` à la copie `nvme-storage:vm-201-disk-1` et `unused1` à la source `local-lvm:vm-201-disk-0`. J’ai vérifié les références complètes pour distinguer ces volumes de `scsi0` et `scsi1`.

<img width="549" height="133" alt="Disques actifs et volumes détachés de la VM 201 après copie" src="https://github.com/user-attachments/assets/9c957ae5-5d1a-4183-a5e9-42cff7dd5779" />
