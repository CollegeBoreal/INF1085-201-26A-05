# 💾 5.Storage : déplacer ma VM 106 vers le stockage NVMe

> **VMID utilisé : 106** (`VM-300157416`, `ubuntu@10.7.236.208`), sur le Proxmox du groupe 4 (`10.7.236.200`, `server56`).
> ⚠️ Note pour le professeur : dans `students.ps1`, ma ligne indique encore le VMID `0` et l'IP `10.7.236.192` (voir la note du devoir 3.VMs). La bonne ligne est `"10.7.236.208|ubuntu|106"`.
 
## ⚡ En bref

| | Avant | Après |
|-|-|-|
| Disque système `scsi0` (32 Go) | `local-lvm` (disque `sda`) | **`nvme-storage`** (SSD NVMe `nvme0n1`) |
| Disque cloud-init `ide2` (4 Mo) | `local-lvm` | **`nvme-storage`** |
| Volumes de la VM 106 restants sur `local-lvm` | 2 | **0** ✅ |
| Espace réellement occupé sur le NVMe | 99,79 % du volume, juste après la copie | **11,11 %**, après TRIM |
| VM | en marche | **en marche** (déplacement à chaud) |

## 📑 Table des matières
- [🏗️ Architecture du stockage](#️-architecture-du-stockage)
- [🔍 État initial du stockage](#-état-initial-du-stockage)
- [🚀 Déplacement du disque](#-déplacement-du-disque)
- [🧹 Libération de local-lvm](#-libération-de-local-lvm)
- [✂️ Récupérer l'espace : TRIM](#️-récupérer-lespace--trim)
- [✅ Vérification finale](#-vérification-finale)
- [🧪 Questions de réflexion](#-questions-de-réflexion)
- [🧗 Problèmes rencontrés et solutions](#-problèmes-rencontrés-et-solutions)
- [📚 Ce que j'ai appris](#-ce-que-jai-appris)

## 🏗️ Architecture du stockage

```text
  Disque sda (273 Go)                        SSD NVMe nvme0n1 (954 Go)
          │                                          │
   partition sda3                             partition nvme0n1p1 (GPT)
          │                                          │
   PV /dev/sda3                               PV /dev/nvme0n1p1
          │                                          │
   VG  pve                                    VG  nvme-vg
          │                                          │
   thin pool  pve/data  (167 Go)              thin pool  nvme-vg/data  (954 Go)
          │                                          │
   stockage Proxmox  local-lvm                stockage Proxmox  nvme-storage
          │                                          │
   (avant) vm-106-disk-0  ──── qm disk move ───▶ vm-106-disk-0   (après)
```

## 🔍 État initial du stockage

Le NVMe avait déjà été préparé par le groupe : partition, PV `nvme-vg`, thin pool `data` et stockage `nvme-storage`. **Je ne l'ai pas recréé**, car refaire `fdisk` ou `pvcreate` aurait effacé les VM des autres. J'ai seulement vérifié chaque couche.

### Disques et partitions : `lsblk`

![lsblk](images/01-lsblk.png)

- `sda` (273,4 Go) porte le système Proxmox : `pve-root`, `pve-swap` et le thin pool `pve-data` (`local-lvm`).
- `nvme0n1` (953,9 Go) n'a qu'une partition, `nvme0n1p1`, entièrement occupée par le thin pool `nvme--vg-data`.

### PV et VG : `pvs`, `vgs`

![pvs et vgs](images/02-pvs-vgs.png)

| PV | VG | Taille |
|-|-|-|
| `/dev/sda3` | `pve` | 272,4 Go (16 Go libres) |
| `/dev/nvme0n1p1` | `nvme-vg` | 953,9 Go (entièrement donné au thin pool) |

### LV : `lvs`, avant

![lvs avant](images/03-lvs-avant.png)

Les deux volumes de ma VM, `vm-106-disk-0` (32 Go) et `vm-106-cloudinit` (4 Mo), sont dans `pve/data`, donc sur `local-lvm`.

### Stockages Proxmox : `pvesm status`

![pvesm status](images/04-pvesm-status.png)

```text
lvmthin: nvme-storage
        thinpool data
        vgname nvme-vg
        content rootdir,images
```

`nvme-storage` est un stockage **LVM-Thin** qui peut contenir des disques de VM (`images`) et de conteneurs (`rootdir`).

### Ma VM avant le déplacement

```bash
qm list | grep 106
qm config 106 | grep -E "^(scsi0|ide2)"
pvesm list local-lvm | grep 106
```

![VM 106 avant](images/05-vm106-avant.png)

```text
scsi0: local-lvm:vm-106-disk-0,size=32G
ide2:  local-lvm:vm-106-cloudinit,media=cdrom
```

## 🚀 Déplacement du disque

```bash
qm disk move 106 scsi0 nvme-storage --delete 1
```

> `qm disk move` est le nouveau nom de `qm move_disk`, la commande de l'énoncé. Les deux fonctionnent.

![qm disk move](images/06-move-disk.png)

- La VM est restée **allumée**. Proxmox utilise un **miroir de bloc** (`mirror-scsi0`) : il copie le disque pendant que la VM continue d'écrire, puis bascule sur la copie quand les deux sont identiques.
- 32 Go copiés en **1 min 2 s**, soit environ 530 Mo/s.
- Avec `--delete 1`, Proxmox supprime l'ancien volume une fois la copie réussie : `Logical volume "vm-106-disk-0" successfully removed`.

## 🧹 Libération de local-lvm

Le petit disque **cloud-init** (`ide2`) était lui aussi sur `local-lvm` :

```bash
qm disk move 106 ide2 nvme-storage --delete 1
```

![Déplacement du disque cloud-init](images/07-move-cloudinit.png)

La copie a réussi, mais la suppression a échoué : `Logical volume pve/vm-106-cloudinit in use`. Contrairement à `scsi0`, ce lecteur CD ne peut pas être basculé à chaud, et la VM en marche gardait l'ancien volume ouvert. J'ai redémarré la VM pour qu'elle le relâche, puis je l'ai supprimé :

```bash
qm reboot 106
pvesm free local-lvm:vm-106-cloudinit
pvesm list local-lvm | grep -c 106      # → 0
pvesm list nvme-storage | grep 106
```

![local-lvm libéré](images/08-local-lvm-libere.png)

✅ Plus **aucun** volume de la VM 106 sur `local-lvm`. Les deux sont sur `nvme-storage`.

## ✂️ Récupérer l'espace : TRIM

Après le miroir, `lvs` affichait `vm-106-disk-0 ... Data% 100.00`. La copie avait écrit les 32 Go en entier, alors que la VM n'en utilise qu'environ 2,3 Go. Le volume avait perdu l'avantage du **thin provisioning**.

Solution : autoriser la VM à signaler les blocs libres (**discard / TRIM**), puis lancer `fstrim` dans Ubuntu.

```bash
# Sur le Proxmox
qm set 106 --scsi0 nvme-storage:vm-106-disk-0,discard=on,ssd=1,size=32G
qm reboot 106
```

```bash
# Dans la VM
lsblk -o NAME,SIZE,DISC-GRAN,DISC-MAX,MOUNTPOINTS /dev/sda   # DISC-MAX 1G → discard actif
df -h /
sudo fstrim -av
```

![fstrim dans la VM](images/09-fstrim.png)

![lvs et pvesm après TRIM](images/10-apres-trim.png)

| | Avant TRIM | Après TRIM |
|-|-|-|
| `vm-106-disk-0` (Data%) | 99,79 % | **11,11 %** |
| `nvme-storage` occupé | 20,83 % | **17,86 %** |

Environ **29 Go rendus** au NVMe partagé par le groupe.

## ✅ Vérification finale

J'ai lancé la même vérification que le script de correction : la liste des VM dont la config contient `nvme-storage`.

```bash
for vm in $(qm list | sed 1d | awk '{print $1}'); do
    qm config $vm | grep -q nvme-storage && echo $vm
done
```

![Vérification](images/11-verification-prof.png)

- **106** fait partie de la liste ✅
- `qm status 106` → `running` ✅
- L'agent invité confirme l'IP `10.7.236.208` ✅, et SSH répond toujours ✅

## 🧪 Questions de réflexion

**1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?**
Un **HDD** stocke les données sur des plateaux magnétiques qui tournent, lus par une tête mobile : grande capacité et bas prix, mais lent (environ 150 Mo/s, accès de quelques millisecondes). Un **SSD SATA** utilise de la mémoire flash, sans pièce mobile, mais passe par l'interface SATA, limitée à environ 550 Mo/s. Un **SSD NVMe** utilise aussi de la flash, mais il est branché directement sur le bus **PCI Express**, avec un protocole conçu pour la flash (files d'attente parallèles) : plusieurs Go/s et une latence très faible.

**2. Quel est le rôle d'une partition ?**
Elle découpe un disque physique en zones indépendantes, décrites dans une table (GPT ou MBR). Chaque zone peut avoir son propre usage : système, swap, PV LVM… Ici, `nvme0n1p1` occupe tout le NVMe et sert de PV.

**3. À quoi sert un système de fichiers ?**
Il organise les données d'une partition en **fichiers et dossiers** : noms, tailles, droits, emplacement des blocs, journal pour résister aux pannes. Sans lui, une partition n'est qu'une suite de blocs. Exemples : `ext4` (la racine de ma VM), `xfs`, `vfat` (`/boot/efi`).

**4. Que signifient PV, VG et LV ?**
- **PV** (*Physical Volume*) : un disque ou une partition préparé pour LVM (`/dev/nvme0n1p1`).
- **VG** (*Volume Group*) : un groupe qui réunit un ou plusieurs PV en un seul réservoir d'espace (`nvme-vg`).
- **LV** (*Logical Volume*) : un « disque virtuel » découpé dans le VG, redimensionnable (`data`, `vm-106-disk-0`).

**5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?**
Avec le **thin provisioning**, un disque de VM n'occupe que l'espace réellement écrit. Ma VM a un disque de 32 Go, mais n'utilise que 11 % du volume. On peut donc héberger plus de VM, et LVM-Thin permet aussi les **snapshots** rapides. Le risque, c'est la **surallocation** : si toutes les VM se remplissent, le pool déborde. Proxmox l'affichait d'ailleurs pour `local-lvm` (« Sum of all thin volume sizes exceeds the size of thin pool »).

**6. Quelle commande permet d'afficher les stockages configurés dans Proxmox ?**
`pvesm status`. On peut voir le contenu d'un stockage avec `pvesm list <stockage>`, et sa configuration dans `/etc/pve/storage.cfg`.

**7. Quel est l'avantage d'utiliser un NVMe pour les machines virtuelles ?**
Des dizaines de VM font beaucoup de petites lectures et écritures en même temps. Le NVMe gère des milliers de requêtes en parallèle avec une latence très faible : démarrage plus rapide, mises à jour plus rapides, moins d'attente. Ici, il a aussi libéré `local-lvm`, qui était surchargé et partageait le disque du système Proxmox.

## 🧗 Problèmes rencontrés et solutions

| Problème | Cause | Solution |
|-|-|-|
| `lvremove 'pve/vm-106-cloudinit' error: ... in use` | Le lecteur cloud-init ne bascule pas à chaud, la VM gardait l'ancien volume ouvert | `qm reboot 106`, puis `pvesm free local-lvm:vm-106-cloudinit` |
| Disque à 100 % sur le NVMe après la copie | Le miroir écrit tous les blocs, ce qui fait perdre le thin provisioning | `discard=on,ssd=1` + `fstrim -av` dans la VM → 11 % |
| Le script de correction ne trouvera pas ma VM | `students.ps1` indique VMID `0` pour moi | Note au professeur : `"10.7.236.208|ubuntu|106"` |

## 📚 Ce que j'ai appris
- La pile du stockage Linux et Proxmox : **disque → partition → PV → VG → thin pool → stockage Proxmox → disque de VM**.
- Comment déplacer un disque de VM **sans l'arrêter**, grâce au miroir de bloc.
- Vérifier qu'une opération a **vraiment libéré** l'ancien stockage : le message de succès ne suffit pas, il faut contrôler avec `pvesm list` et `lvs`.
- Pourquoi un volume *thin* peut se remplir après une copie, et comment **TRIM** rend l'espace au pool.
- Ne jamais reformater un disque partagé : on vérifie d'abord avec `pvesm status`, `lsblk` et `lvs`.
