# 🖥️ Proxmox VE 9 sur un HP ProLiant : installation et vérification

> **Étudiant :** 300157416 (lounisyounes) · Groupe 4
> **Serveur :** `server56` · **https://10.7.236.200:8006** · rack 2 · HP ProLiant DL360 **G7** (2 × Xeon E5540, 64 Go)
 
Le Proxmox de notre groupe a été installé au laboratoire sur ce serveur. Ce document présente la **procédure**, explique les **paramètres de démarrage**, puis **vérifie sur la vraie machine** que l'installation est correcte. Ce Proxmox est celui que j'ai utilisé pour mes devoirs 3, 4 et 5 : la VM 106, le compte `B300157416@pam` et le stockage NVMe.

## 📑 Table des matières
- [🎯 Objectif](#-objectif)
- [🛠️ Procédure d'installation](#️-procédure-dinstallation)
- [📘 Les paramètres de démarrage expliqués](#-les-paramètres-de-démarrage-expliqués)
- [✅ Vérification de l'installation](#-vérification-de-linstallation)
- [🔎 Ce que la vérification m'a appris sur notre serveur](#-ce-que-la-vérification-ma-appris-sur-notre-serveur)
- [🧯 Dépannage](#-dépannage)
- [📚 Ce que j'ai appris](#-ce-que-jai-appris)

## 🎯 Objectif
- Installer **Proxmox VE 9** sur un ancien serveur HP ProLiant.
- Comprendre pourquoi un **noyau Linux récent** peut avoir du mal avec un **matériel de 2010**.
- Utiliser et comprendre les **paramètres de démarrage** du noyau (`nomodeset`, `acpi=off`).
- **Vérifier** que tous les processeurs et tout le matériel sont détectés.

## 🛠️ Procédure d'installation

```mermaid
flowchart LR
    A["💾 Clé USB<br/>ISO Proxmox VE 9<br/>(Rufus / dd)"] --> B["🔌 Démarrer sur la clé<br/>(F11 : menu de démarrage)"]
    B --> C["⌨️ Touche e dans GRUB<br/>ajouter nomodeset"]
    C --> D["📝 Installateur<br/>disque, root, réseau, nom"]
    D --> E["🔁 Redémarrage"]
    E --> F["✅ Vérifications<br/>lscpu, nproc, réseau"]
    F --> G["🌐 https://IP:8006"]
```

| Étape | Action | Valeurs pour le groupe 4 |
|-|-|-|
| 1. Clé USB | Copier l'ISO avec **Rufus** (Windows) ou `sudo dd if=proxmox-ve_9.iso of=/dev/sdX bs=4M status=progress` (Linux) | ⚠️ Avec `dd`, bien vérifier `/dev/sdX` : une erreur efface le mauvais disque |
| 2. Démarrage | **F11** au POST, puis choisir la clé USB | |
| 3. Paramètres | Dans le menu GRUB, `e`, puis ajouter les paramètres à la fin de la ligne `linux` | `nomodeset` |
| 4. Disque | Disque système = volume RAID du Smart Array | `sda`, 273,4 Go, LVM (`pve-root`, `pve-swap`, `pve-data`) |
| 4. Réseau | Adresse fixe sur le pont `vmbr0` | `10.7.236.200/23`, passerelle `10.7.237.1`, DNS `8.8.8.8` |
| 4. Nom | FQDN de la machine | `server56` |
| 5. Accès | Interface web | `https://10.7.236.200:8006` |

## 📘 Les paramètres de démarrage expliqués

| Paramètre | Ce qu'il fait | Pourquoi sur ce serveur |
|-|-|-|
| `nomodeset` | Le noyau **ne change pas le mode graphique** lui-même et garde l'affichage simple fourni par le BIOS | La carte graphique intégrée **ATI ES1000** est très ancienne : sans ce paramètre, l'écran peut rester **noir** ou l'installation **figer** |
| `acpi=off` | Désactive **ACPI**, les tables par lesquelles le BIOS décrit le matériel au noyau : processeurs, interruptions, énergie, ressources PCI | Utile si des tables ACPI anciennes ou défectueuses bloquent le démarrage. **Mais** c'est aussi par ACPI (table `APIC`/MADT) que Linux trouve les processeurs : sans ACPI, il risque de n'en voir **qu'un seul** |
| `quiet` | Moins de messages au démarrage | Par défaut |

> 💡 `nomodeset` et `acpi=off` sont des **contournements**. On les ajoute seulement s'il y a un problème, puis on **vérifie** qu'ils n'ont pas d'effet secondaire, comme un seul processeur détecté.

## ✅ Vérification de l'installation

Toutes les vérifications ont été faites en SSH avec **mon compte personnel `B300157416`** (créé au devoir 4), **sans root**.

### 1. Version, noyau, paramètres de démarrage et services

```bash
pveversion
uname -r
cat /proc/cmdline
systemctl is-active pve-cluster pvedaemon pveproxy pvestatd
```

![Version et démarrage](images/01-version-demarrage.png)

- **Proxmox VE 9.2.2**, noyau **7.0.2-6-pve**.
- Le noyau a démarré avec **`nomodeset`**, **sans** `acpi=off`.
- Les 4 services essentiels de Proxmox sont **actifs** : `pve-cluster` (configuration `/etc/pve`), `pvedaemon` (API), `pveproxy` (interface web sur le port 8006) et `pvestatd` (statistiques).

### 2. Réseau

```bash
grep -A5 "iface vmbr0" /etc/network/interfaces
ip -br addr show vmbr0
ip route | grep default
grep nameserver /etc/resolv.conf
ping -c 2 -q 8.8.8.8
```

![Réseau](images/02-reseau.png)

- Le pont **`vmbr0`** porte l'adresse `10.7.236.200/23`. Il est relié à la carte physique `enp3s0f0` (`bridge-ports`). C'est sur ce pont que sont branchées les VM, dont ma VM 106.
- La passerelle `10.7.237.1` est conforme au réseau `10.7.236.0/23` : un /23 va de `10.7.236.0` à `10.7.237.255`.
- DNS `1.1.1.1` et `8.8.8.8`, et **0 % de perte** vers Internet.

### 3. Processeurs, GRUB, ACPI et modules

```bash
nproc
cat /sys/devices/system/cpu/online
grep -H GRUB_CMDLINE /etc/default/grub /etc/default/grub.d/installer.cfg
ls /sys/firmware/acpi/tables
lsmod | grep -E "^(kvm_intel|kvm|hpsa|nvme|bnx2) "
grep server56 /etc/hosts
```

![CPU, GRUB et modules](images/03-cpu-grub-modules.png)

| Vérification | Résultat | Conclusion |
|-|-|-|
| `nproc` / `cpu/online` | **16** / `0-15` | ✅ Les 2 × 4 cœurs × 2 threads sont **tous actifs** |
| Origine de `nomodeset` | `/etc/default/grub.d/installer.cfg` | L'installateur a rendu le paramètre **permanent** : il est réappliqué à chaque `update-grub` |
| Tables ACPI | `APIC`, `DSDT`, `SRAT`, `DMAR`, `HPET`… | ✅ ACPI est **actif**. La table `APIC` liste les processeurs, et `SRAT` décrit la mémoire de chaque socket (NUMA) |
| `kvm_intel` + `kvm` | chargés, utilisés | ✅ La virtualisation matérielle **VT-x** fonctionne : indispensable pour les VM |
| `hpsa` | chargé | ✅ Pilote du contrôleur RAID **Smart Array** |
| `nvme` | chargé | ✅ SSD NVMe (stockage `nvme-storage`) |
| `bnx2` | chargé | ✅ Pilote des cartes réseau Broadcom BCM5709 |

## 🔎 Ce que la vérification m'a appris sur notre serveur

1. **Notre serveur est un G7, pas un G6.** `/sys/class/dmi/id/product_name` affiche `ProLiant DL360 G7`, comme le tableau du rack qui indique « G7 » pour `10.7.236.200`. Le G7 a le même socket LGA1366 que le G6, mais un BIOS plus récent (P68 de 2013).
2. **`acpi=off` n'a pas été nécessaire.** Sur ce G7, `nomodeset` a suffi, et ACPI est resté actif. C'est la meilleure situation : avec ACPI, Linux détecte correctement les **16 CPU** et les **2 nœuds NUMA**. Le guide du laboratoire recommande `nomodeset acpi=off` pour les G6. Si on doit utiliser `acpi=off`, il faut vérifier avec `nproc` qu'on ne perd pas le second processeur.
3. **Petite incohérence dans `/etc/hosts`.** Le nom `server56` y est associé à `192.168.100.2`, alors que l'adresse réelle est `10.7.236.200`. C'est probablement l'adresse donnée pendant l'installation, puis changée. Proxmox fonctionne quand même : les 4 services sont actifs. Mais il est recommandé que le nom de l'hôte corresponde à sa vraie adresse, surtout si on crée un **cluster** plus tard. La correction demande les droits root : `sed -i 's/^192.168.100.2 /10.7.236.200 /' /etc/hosts`. Je ne l'ai pas faite moi-même. Je la signale à l'administrateur du serveur.

## 🧯 Dépannage

| Problème | Vérification | Solution |
|-|-|-|
| Écran noir pendant l'installation | — | Ajouter `nomodeset` dans GRUB (`e`) |
| Blocage, erreurs ACPI ou PCI | Messages à l'écran | Essayer `acpi=off`, puis vérifier `nproc` |
| Un seul processeur détecté | `nproc`, `lscpu` → `Socket(s)`, `cat /sys/devices/system/cpu/online` | Retirer `acpi=off`, `noapic` ou `nolapic` s'ils sont présents. Sinon, c'est un problème matériel (voir le devoir 1.Diagnostics) |
| Paramètres actifs inconnus | `cat /proc/cmdline` | Les modifier dans `/etc/default/grub` ou `grub.d/`, puis `update-grub` |
| Interface web inaccessible | `systemctl status pveproxy`, `ss -tlnp \| grep 8006` | `systemctl restart pveproxy`, vérifier l'IP de `vmbr0` |

**ACPI** (*Advanced Configuration and Power Interface*) : les tables par lesquelles le BIOS décrit le matériel à Linux.
**APIC** (*Advanced Programmable Interrupt Controller*) : le contrôleur qui distribue les interruptions entre les processeurs. Sans lui, un seul processeur travaille.

## 📚 Ce que j'ai appris
- Un vieux serveur peut faire tourner un Proxmox moderne, à condition d'adapter les **paramètres du noyau**.
- Un paramètre de contournement (`acpi=off`) peut **régler un problème et en créer un autre**, d'où l'importance de **vérifier** après coup.
- `/proc/cmdline`, `nproc`, `/sys/firmware/acpi/tables` et `lsmod` permettent de **prouver** qu'une installation est correcte, sans droits root.
- Toujours lire ce que la machine dit vraiment : la vérification m'a montré que notre serveur est un **G7**, et que `/etc/hosts` contient une ancienne adresse.
