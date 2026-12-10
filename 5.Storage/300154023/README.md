# 💾 5.Storage — Le stockage NVMe de server198 et ma VM 175

**300154023 · INF1085-201 Administration Linux · TSIQ · Groupe 2️⃣**

| 👥 Groupe | 🖥️ Serveur | 💽 NVMe | 🧻 Stockage Proxmox | 🆔 Ma VM | 📍 Disque |
|:-:|---|---|---|:-:|---|
| 2️⃣ | `server198` — [10.7.236.198](https://10.7.236.198:8006) (PVE 9.2.2) | SK hynix PC811, 953,9 GiB | `nvme-storage` (LVM-Thin) | **175** | `nvme-storage:vm-175-disk-0` (32 G) |

## 🎯 Objectif

Comprendre comment le stockage est organisé sur notre serveur Proxmox (disques → partitions → LVM → stockages Proxmox) et vérifier que le disque de ma machine virtuelle se trouve sur le **SSD NVMe** plutôt que sur `local-lvm`.

## ✅ Résultat

| Critère | Preuve | État |
|---|---|:-:|
| 🥉 NVMe Storage créé | `nvme-storage  lvmthin  active  20.61%` dans `pvesm status` — [§5](#5-les-stockages-proxmox) | ✅ |
| 🥈 Disque de la VM sur le NVMe | `scsi0: nvme-storage:vm-175-disk-0,iothread=1,size=32G` — [§6](#6-lab--le-disque-de-ma-vm-175) | ✅ |
| 🥇 `local-lvm` libéré | `pvesm list local-lvm --vmid 175` → **aucun disque** ; aucune ligne `pve-vm--175` dans `lsblk` — [§6](#6-lab--le-disque-de-ma-vm-175) | ✅ |
| 🏆 README | 7 captures du vrai serveur, analyse des chiffres, réponses aux questions | ✅ |

> 📌 **Mon cas particulier : aucun `qm move_disk` n'a été nécessaire.** Au laboratoire [3.VMs](../../3.VMs/300154023/README.md), j'ai créé ma VM 175 **directement** sur `nvme-storage`. Le disque n'a donc jamais été sur `local-lvm`. La date de création du volume le prouve ([§6](#6-lab--le-disque-de-ma-vm-175)).

## 📑 Table des matières

1. [Architecture de server198](#-architecture-de-server198)
2. [Les disques du serveur](#1-les-disques-du-serveur--lsblk)
3. [La partition du NVMe](#2-la-partition-du-nvme--fdisk--l)
4. [LVM : PV, VG, LV](#3-lvm--pv--vg--lv)
5. [Le thin provisioning en chiffres](#4-le-thin-provisioning-en-chiffres)
6. [Les stockages Proxmox](#5-les-stockages-proxmox)
7. [Lab : le disque de ma VM 175](#6-lab--le-disque-de-ma-vm-175)
8. [Vue dans l'interface web](#7-vue-dans-linterface-web)
9. [Sécurité sur un serveur partagé](#-sécurité-sur-un-serveur-partagé)
10. [Questions de réflexion](#-questions-de-réflexion)

---

## 🏗️ Architecture de server198

Reconstruite à partir des commandes ci-dessous :

```text
┌──────────────────────── sda  273,4 G (RAID, disques durs) ────────────────────────┐
│ sda1 1007K (BIOS boot)   sda2 1G vfat (EFI)   sda3 272,4G  ──▶  PV /dev/sda3       │
│                                                               │                    │
│                                                        VG  pve  (16 G libres)      │
│                              ┌────────────────┬──────────────┴───────────────┐    │
│                         pve-root 78,1G   pve-swap 8G        thin pool pve/data     │
│                          ext4  /          [SWAP]            166,9G = local-lvm     │
└────────────────────────────────────────────────────────────────────────────────────┘
┌──────────────────── nvme0n1  953,9 G (SK hynix PC811, PCIe) ───────────────────────┐
│ nvme0n1p1 953,9G (GPT)  ──▶  PV /dev/nvme0n1p1  ──▶  VG nvme-vg (0 libre)           │
│                                                        │                           │
│                                    thin pool nvme-vg/data 953,6G = nvme-storage     │
│                    ┌──────┬──────┬──────┬──────┬──────┼──────┬──────┬──────┐      │
│                  vm-100 vm-101 vm-102 vm-103 vm-104 vm-105 ★vm-175 vm-197 vm-201    │
└────────────────────────────────────────────────────────────────────────────────────┘
```

| Couche | Sur `sda` (disques durs) | Sur `nvme0n1` (SSD NVMe) |
|---|---|---|
| Disque | `sda` 273,4 G | `nvme0n1` 953,9 G |
| Partition | `sda3` 272,4 G | `nvme0n1p1` 953,9 G |
| **PV** (Physical Volume) | `/dev/sda3` | `/dev/nvme0n1p1` |
| **VG** (Volume Group) | `pve` | `nvme-vg` |
| **LV** thin pool | `pve/data` | `nvme-vg/data` |
| Stockage Proxmox | `local-lvm` | **`nvme-storage`** |
| LV thin (disques VM) | `pve/vm-…` | `nvme-vg/vm-…`, dont **`vm-175-disk-0`** |

---

## 1️⃣ Les disques du serveur : `lsblk`

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT | grep -v "^loop"
```

<img src="images/01-lsblk.png" alt="lsblk : sda 273.4G avec pve-root, pve-swap, pve-data ; nvme0n1 953.9G avec nvme--vg-data et les disques des VM" width="760">

| Ce que je lis | Explication |
|---|---|
| `sda 273.4G disk` | Le volume RAID des disques durs du serveur |
| `sda3 … LVM2_member` | Cette partition est un **PV** LVM |
| `pve-root 78.1G lvm ext4 /` | Le système Proxmox lui-même, formaté en **ext4** et monté sur `/` |
| `pve-swap 8G … [SWAP]` | Mémoire d'échange |
| `pve-data_tmeta` / `pve-data_tdata` | Les deux parties d'un **thin pool** : *métadonnées* (qui possède quel bloc) et *données*. C'est pourquoi chaque thin pool et ses disques apparaissent **deux fois** dans l'arbre |
| `nvme0n1 953.9G disk` → `nvme0n1p1 … LVM2_member` | Le SSD NVMe : une seule partition, utilisée comme PV |
| `nvme--vg-vm--175--disk--0 32G` | ⭐ **Le disque de ma VM**, sur le NVMe |
| `nvme--vg-vm--101--cloudinit 4M iso9660` | Petit CD virtuel *cloud-init* de la VM 101 (format ISO) |

> 💡 **Pourquoi des doubles tirets (`nvme--vg`) ?** Le *device mapper* nomme un volume `VG-LV`. Comme le nom du VG contient déjà un tiret (`nvme-vg`), chaque tiret « réel » est doublé pour éviter toute confusion : `nvme-vg` / `vm-175-disk-0` → `nvme--vg-vm--175--disk--0`.

> 🔍 **Observation** : les VM **102** et **201** apparaissent **à la fois** sous `sda` (`pve-vm--102--disk--0`, `pve-vm--201--disk--0/1`) **et** sous `nvme0n1`. Leur disque a été copié vers le NVMe **sans supprimer l'original**, ce qui laisse environ 104 G occupés pour rien sur `local-lvm`. Ma VM 175 n'a **aucune** ligne sous `sda`.

---

## 2️⃣ La partition du NVMe : `fdisk -l`

```bash
fdisk -l /dev/nvme0n1 | head -15
```

> ⚠️ Le **`-l`** (*list*) est essentiel : il **affiche** seulement. Sans `-l`, `fdisk` ouvre l'éditeur de partitions.

<img src="images/02-fdisk-nvme.png" alt="fdisk -l /dev/nvme0n1 : PC811 SK hynix 1024GB, gpt, nvme0n1p1 2048-2000408575 953.9G" width="640">

| Ligne | Explication |
|---|---|
| `Disk model: PC811 SK hynix 1024GB` | Le SSD **SK hynix PC811** cité dans le cours |
| `953.87 GiB, 1024209543168 bytes` | Le fabricant compte en **GB** (10⁹ octets) : 1024 GB. Linux compte en **GiB** (2³⁰ octets) : 1 024 209 543 168 ÷ 1 073 741 824 = **953,87 GiB**. C'est le même disque |
| `Sector size: 512 bytes` | Taille d'un secteur |
| `Disklabel type: gpt` | Table de partitions **GPT** (créée avec `g`). Contrairement à MBR, elle gère les disques de plus de 2 To et plus de 4 partitions primaires |
| `nvme0n1p1  2048  2000408575` | La partition commence au secteur **2048** (= 1 MiB) : elle est **alignée**, ce qui évite qu'une écriture chevauche deux blocs internes du SSD |
| `Type: Linux filesystem` | Type par défaut de la commande `n`. Le type « Linux LVM » (`t` → `44`) serait plus explicite, mais LVM ne s'en sert pas : seul `pvcreate` compte |

---

## 3️⃣ LVM : PV → VG → LV

```bash
pvs ; echo ; vgs ; echo ; lvs nvme-vg
```

<img src="images/03-pvs-vgs-lvs.png" alt="pvs, vgs, lvs nvme-vg : thin pool data 953.63g 20.61%, vm-175-disk-0 32g 14.13%" width="640">

### PV et VG

| PV | VG | Taille | Libre |
|---|---|---|---|
| `/dev/nvme0n1p1` | `nvme-vg` | 953,87 G | **0** : le thin pool a pris tout l'espace (`lvcreate -l 100%FREE`) |
| `/dev/sda3` | `pve` | 272,40 G | 16 G, laissés libres par l'installateur Proxmox (utiles pour des instantanés ou pour agrandir `root`) |

`vgs` indique aussi `#LV 11` pour `nvme-vg` : le thin pool `data` + 10 disques de VM.

### LV : les lettres de la colonne `Attr`

| Attr | LV | Signification |
|---|---|---|
| `t`wi-aotz-- | `data` | **t** = *thin pool* |
| `V`wi-a**o**tz-- | `vm-175-disk-0` | **V** = volume *virtuel* (thin), **a** = actif, **o** = **ouvert** (utilisé par une VM en marche) |
| `V`wi-a-tz-- | `vm-101-disk-0` | Pas de **o** : la VM 101 est **arrêtée** (icône grise dans Proxmox) |

---

## 4️⃣ Le thin provisioning en chiffres

Le **LVM-Thin** permet de **promettre** plus d'espace qu'on n'en consomme : un bloc n'est réellement pris dans le pool que lorsque la VM **écrit** dedans.

| Disque | Taille annoncée | `Data%` | Réellement utilisé |
|---|---:|---:|---:|
| vm-100-disk-0 | 32 G | 37,45 % | 12,0 G |
| vm-101-disk-0 | 32 G | 100,00 % | 32,0 G |
| vm-102-disk-0 | 32 G | 22,26 % | 7,1 G |
| vm-103-disk-0 | 32 G | 100,00 % | 32,0 G |
| vm-104-disk-0 | 32 G | 100,00 % | 32,0 G |
| vm-105-disk-0 | 32 G | 15,44 % | 4,9 G |
| ⭐ **vm-175-disk-0** | **32 G** | **14,13 %** | **4,5 G** |
| vm-197-disk-0 | 32 G | 100,00 % | 32,0 G |
| vm-201-disk-0 | 40 G | 100,00 % | 40,0 G |
| **Total** | **≈ 296 G promis** | | **≈ 196,5 G écrits** |

✅ Vérification : 196,5 G ÷ 953,63 G = **20,6 %**, exactement le `Data%` du thin pool (`20.61`).

| | LVM classique (*thick*) | LVM-Thin |
|---|---|---|
| Ma VM de 32 G occupe | 32 G tout de suite | **4,5 G** (ce qui est écrit) |
| Instantanés (*snapshots*) | Lents, taille fixe | Rapides et économes |
| Risque | Aucun | Si les VM remplissent tout ce qui est promis, le pool **déborde** et les VM se figent : il faut surveiller `Data%` **et** `Meta%` (ici 15,97 %) |

> 💡 Les disques à **100 %** (101, 103, 104, 197, 201) ont probablement été entièrement écrits pendant l'installation ou la copie (`qm move_disk` copie *tout* le disque, y compris les zéros, sauf si l'option *discard* est utilisée).

---

## 5️⃣ Les stockages Proxmox

```bash
pvesm status
cat /etc/pve/storage.cfg
```

<img src="images/04-pvesm-qm-config.png" alt="pvesm status, qm config 175, pvesm list nvme-storage et local-lvm pour la VM 175" width="900">

| Nom | Type | Total | Utilisé | % |
|---|---|---:|---:|---:|
| `local` | `dir` | 76,3 GiB | 8,6 GiB | 11,33 % |
| `local-lvm` | `lvmthin` | 166,9 GiB | 5,5 GiB | 3,31 % |
| **`nvme-storage`** | **`lvmthin`** | **953,6 GiB** | **196,5 GiB** | **20,61 %** |

<img src="images/05-storage-cfg.png" alt="/etc/pve/storage.cfg : dir local, lvmthin local-lvm, lvmthin nvme-storage" width="520">

| Stockage | Où sont les données | Contenu autorisé | Usage |
|---|---|---|---|
| `local` | dossier `/var/lib/vz` (sur `pve-root`) | `iso`, `vztmpl`, `backup`, `import` | Images ISO, modèles de conteneurs, sauvegardes |
| `local-lvm` | VG `pve`, thin pool `data` (disques durs) | `images`, `rootdir` | Disques de VM et de conteneurs |
| `nvme-storage` | VG `nvme-vg`, thin pool `data` (**NVMe**) | `images`, `rootdir` | Disques de VM et de conteneurs, **rapides** |

Le bloc `lvmthin: nvme-storage` est exactement ce qu'a écrit la commande du cours :

```bash
pvesm add lvmthin nvme-storage --vgname nvme-vg --thinpool data --content images,rootdir
```

> 💡 Les deux thin pools s'appellent `data`, sans conflit : un LV est identifié par **`VG/LV`** (`pve/data` ≠ `nvme-vg/data`).

> 💡 `/etc/pve/storage.cfg` est dans **`/etc/pve`**, le système de fichiers de cluster de Proxmox (*pmxcfs*) : dans un cluster, ce fichier serait automatiquement partagé entre tous les nœuds.

---

## 6️⃣ Lab : le disque de ma VM 175

### Identifier la VM et son disque

```bash
qm config 175 | grep -E "^(scsi|ide|boot|name)"
```

| Ligne | Signification |
|---|---|
| `name: vm-300154023` | C'est bien ma VM |
| `scsi0: nvme-storage:vm-175-disk-0,iothread=1,size=32G` | ✅ Le disque est sur **`nvme-storage`** |
| `scsihw: virtio-scsi-single` | Contrôleur VirtIO paravirtualisé ; avec `iothread=1`, un fil d'exécution est dédié aux entrées/sorties du disque |
| `boot: order=scsi0;ide2;net0` | La VM démarre d'abord sur son disque NVMe |
| `ide2: none,media=cdrom` | L'ISO d'installation a bien été retirée |

### Vérifier les deux stockages

```bash
pvesm list nvme-storage --vmid 175
pvesm list local-lvm --vmid 175
```

| Stockage | Résultat | Verdict |
|---|---|:-:|
| `nvme-storage` | `nvme-storage:vm-175-disk-0  raw  images  34359738368  175` | ✅ 🥈 |
| `local-lvm` | *(en-tête seulement, aucun volume)* | ✅ 🥇 libéré |

`34359738368` octets = 32 × 1024³ = **exactement 32 GiB**. Le format `raw` est le seul possible sur LVM : un LV est un bloc brut, sans en-tête (contrairement à `qcow2` sur un stockage de type dossier).

### Pourquoi je n'ai pas eu besoin de `qm move_disk`

La date du volume dans l'interface web ([§7](#7-vue-dans-linterface-web)) est **`2026-11-26 16:23:34`**. C'est **la même seconde** que la tâche de création de ma VM au laboratoire 3.VMs (`VM 175 - Create`, 16:23:33 → 16:23:34). Le disque a donc été **créé sur le NVMe**, pas déplacé.

```text
Création de la VM (3.VMs)            Résultat (5.Storage)
──────────────────────────           ─────────────────────
Disks → Storage : nvme-storage  ──▶  nvme-storage
                                       └── vm-175-disk-0 ✅
                                     local-lvm
                                       └── (rien) ✅
```

Si mon disque avait été sur `local-lvm`, voici ce que j'aurais fait :

```bash
qm config 175 | grep scsi0                               # 1. repérer le disque
qm disk move 175 scsi0 nvme-storage --delete 1           # 2. copier vers le NVMe ET supprimer l'original
qm config 175 | grep scsi0                               # 3. vérifier : nvme-storage:vm-175-disk-0
pvesm list local-lvm --vmid 175                          # 4. vérifier que local-lvm est vide
```

> ⚠️ **L'option `--delete 1` est la clé du critère 🥇.** Sans elle, Proxmox garde l'ancien disque comme `unused0`, et il continue d'occuper `local-lvm`. C'est ce qui est arrivé aux VM 102 et 201 ([§1](#1-les-disques-du-serveur--lsblk)). `qm move_disk` (avec tiret bas) est l'ancien nom de `qm disk move`, et les deux fonctionnent.

---

## 7️⃣ Vue dans l'interface web

Connecté avec mon compte **`B300154023@pam`** (laboratoire [4.Root](../../4.Root/300154023/README.md)) : **server198 → nvme-storage (server198)**.

### Summary

<img src="images/07-web-summary.png" alt="nvme-storage Summary : Enabled, Active, Disk image Container, LVM-Thin, 20.61% (211.04 GB of 1.02 TB)" width="900">

| Champ | Valeur |
|---|---|
| Enabled / Active | Yes / Yes |
| Content | Disk image, Container (= `images,rootdir`) |
| Type | LVM-Thin |
| Usage | **20,61 % (211,04 GB of 1,02 TB)** |

> 💡 Même 20,61 % qu'en ligne de commande, mais affiché en unités **décimales** : 196,5 **GiB** = 211,04 **GB**, et 953,6 GiB = 1,02 **TB**. Le graphique montre la taille totale (vert) et l'espace réellement utilisé (bleu, environ 200 G), stable sur la dernière heure.

### VM Disks

<img src="images/06-web-vm-disks.png" alt="nvme-storage VM Disks : vm-175-disk-0 2026-11-26 16:23:34 raw 32.00 GiB" width="900">

✅ **`vm-175-disk-0` · 2026-11-26 16:23:34 · raw · 32.00 GiB** : mon disque, avec sa date de création (voir [§6](#pourquoi-je-nai-pas-eu-besoin-de-qm-move_disk)).

---

## 🛡️ Sécurité sur un serveur partagé

Le NVMe de `server198` contient les disques de **tout le groupe**. Pour ce laboratoire, j'ai utilisé **uniquement des commandes de lecture** :

| ✅ Commandes de lecture (utilisées) | ⛔ Commandes destructives (évitées) |
|---|---|
| `lsblk`, `fdisk -l`, `blkid` | `fdisk /dev/nvme0n1` puis `g` / `n` / `w` : **réécrit la table de partitions** |
| `pvs`, `vgs`, `lvs` | `wipefs -a`, `pvcreate`, `vgcreate`, `lvcreate` sur un disque déjà utilisé |
| `pvesm status`, `pvesm list` | `pvesm remove nvme-storage`, `lvremove` |
| `qm config`, `qm list` | `qm destroy`, `qm disk move` sur la VM d'un autre |
| `cat /etc/pve/storage.cfg` | Modifier `storage.cfg` à la main |

> Refaire `pvcreate` ou `fdisk … w` sur `/dev/nvme0n1` **effacerait les 10 disques de VM** du groupe en une seconde. Sur un serveur en production, on vérifie **toujours** avec `lsblk` qu'un disque est vide avant d'y toucher.

---

## 🧪 Questions de réflexion

**1. Quelle est la différence entre un HDD, un SSD SATA et un NVMe ?**

| | HDD | SSD SATA | SSD NVMe |
|---|---|---|---|
| Technologie | Plateaux magnétiques + tête mécanique | Mémoire flash | Mémoire flash |
| Interface | SATA / SAS | SATA (≈ 600 Mo/s max) | **PCI Express** (plusieurs Go/s) |
| Accès aléatoire | Lent (la tête doit se déplacer) | Rapide | Très rapide, avec de nombreuses files d'attente en parallèle |
| Sur server198 | `sda` (RAID, 273 G) | — | `nvme0n1` (SK hynix PC811, 954 G) |

**2. Quel est le rôle d'une partition ?** Découper un disque en zones indépendantes, décrites par une **table de partitions** (ici GPT). Sur `sda`, une partition sert au démarrage BIOS (`sda1`), une à l'EFI (`sda2`) et une à LVM (`sda3`).

**3. À quoi sert un système de fichiers ?** À organiser les données en **fichiers et dossiers** (noms, droits, emplacement des blocs). Ex. : `pve-root` est en **ext4**, `sda2` en **vfat**. Les disques de VM sur LVM-Thin n'ont **pas** de système de fichiers côté Proxmox : c'est le système **invité** (Ubuntu) qui formate son disque virtuel.

**4. Que signifient PV, VG et LV ?**
- **PV**, *Physical Volume* : un disque ou une partition préparé pour LVM (`/dev/nvme0n1p1`) ;
- **VG**, *Volume Group* : un réservoir qui regroupe un ou plusieurs PV (`nvme-vg`) ;
- **LV**, *Logical Volume* : un volume découpé dans le VG (`data`, `vm-175-disk-0`).

**5. Pourquoi Proxmox utilise-t-il souvent LVM-Thin ?** Parce que l'espace n'est consommé qu'à l'écriture (ma VM de 32 G n'occupe que 4,5 G), et que les **instantanés** sont rapides et économes. On peut ainsi héberger plus de VM sur le même disque, à condition de surveiller le remplissage du pool.

**6. Quelle commande affiche les stockages configurés ?** `pvesm status` (et `cat /etc/pve/storage.cfg` pour leur configuration).

**7. Quel est l'avantage du NVMe pour les VM ?** Dix VM partagent le même disque et font des milliers de petites lectures et écritures **aléatoires** en même temps. Le NVMe, branché en PCIe et capable de traiter de nombreuses files d'attente en parallèle, les sert bien plus vite qu'un disque dur, où la tête mécanique devrait sauter d'une VM à l'autre.

---

## 🧗 Difficultés et observations

| # | Situation | Explication / solution |
|:-:|---|---|
| 1 | Pas de déplacement à faire : ma VM était déjà sur le NVMe | Le prouver plutôt que refaire : `qm config`, `pvesm list` des deux stockages, et date de création du volume |
| 2 | `lsblk` affiche chaque disque de VM **deux fois** | Le thin pool a deux composants (`_tmeta` et `_tdata`) ; `lsblk` dessine l'arbre sous chacun |
| 3 | 953,87 GiB pour un disque vendu « 1024 GB », et 196,5 GiB = 211,04 GB | Unités **binaires** (GiB, Linux) contre **décimales** (GB, fabricant et interface web) |
| 4 | Partition de type « Linux filesystem » et non « Linux LVM » | Sans conséquence : LVM identifie le PV par sa signature (`LVM2_member`), pas par le type de partition |
| 5 | Risque de détruire les VM du groupe | Uniquement des commandes de lecture, et `fdisk -l` plutôt que `fdisk` |

---

## 📚 Ce que j'ai appris

- Lire un arbre `lsblk` complet : disque → partition → PV → VG → thin pool → disques de VM
- Distinguer **GPT**, **partition alignée**, **GiB** et **GB**
- Les trois couches **LVM** et le sens des lettres `Attr` (`t`, `V`, `o`)
- Calculer l'**occupation réelle** d'un thin pool à partir de `lvs`
- Le lien entre `pvesm add` et le fichier `/etc/pve/storage.cfg`
- Vérifier sur quel stockage se trouve le disque d'une VM, et pourquoi `--delete 1` est indispensable pour libérer `local-lvm`
- Travailler **sans risque** sur un serveur partagé : lire avant d'agir

---

## 📎 Références

- [README du cours — 5.Storage](../README.md)
- [Proxmox VE — Storage](https://pve.proxmox.com/wiki/Storage) · [LVM-Thin](https://pve.proxmox.com/wiki/Storage:_LVM_Thin)
- [Proxmox VE — `qm` (disk move)](https://pve.proxmox.com/pve-docs/qm.1.html) · [`pvesm`](https://pve.proxmox.com/pve-docs/pvesm.1.html)
- [`lvmthin(7)`](https://man7.org/linux/man-pages/man7/lvmthin.7.html) · [`lvs(8)`](https://man7.org/linux/man-pages/man8/lvs.8.html) (colonne `Attr`)
- [`lsblk(8)`](https://man7.org/linux/man-pages/man8/lsblk.8.html) · [`fdisk(8)`](https://man7.org/linux/man-pages/man8/fdisk.8.html)
