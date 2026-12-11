# 🖥️ Installation et vérification de Proxmox VE 9

| 👤 Identification | Informations |
|---|---|
| Étudiant | Ahmed-Islam Belkacemi |
| Matricule | 300147065 |
| Programme | Techniques des systèmes informatiques |
| Cours | INF1085 — Linux |
| Laboratoire | 2. Proxmox |
| Serveur vérifié | server197 |

---

## 🎯 Objectifs

- Comprendre l'installation de Proxmox VE 9 sur un serveur physique HP ProLiant.
- Identifier les problèmes de compatibilité avec le matériel ancien.
- Comprendre les paramètres de démarrage du noyau Linux.
- Vérifier les processeurs, la mémoire, le stockage et le réseau.
- Confirmer le fonctionnement de l'hyperviseur.

---

## 🔧 Partie 1 — Préparation et installation

### 1. Préparation du support USB

Préparation d'une clé USB amorçable contenant l'image ISO de Proxmox VE 9 à l'aide de Rufus.

<img src="./images/07-preparation-usb.jpeg" width="500">

### 2. Configuration du BIOS

Vérification des paramètres matériels et des options de démarrage du serveur HP ProLiant.

<img src="./images/08-configuration-bios.jpeg" width="500">

### 3. Démarrage de l'installateur

Démarrage sur le support d'installation de Proxmox VE.

<img src="./images/09-menu-demarrage.jpeg" width="500">

### 4. Paramètres de compatibilité

Les paramètres recommandés dans les consignes du laboratoire sont :

```text
nomodeset acpi=off
```

- `nomodeset` : limite l'initialisation graphique avancée.
- `acpi=off` : désactive ACPI pour contourner certains problèmes de compatibilité avec les anciens BIOS.

<img src="./images/10-parametres-grub.jpeg" width="500">

### 5. Sélection du disque

Sélection du support de stockage destiné à recevoir Proxmox VE.

<img src="./images/11-selection-disque.jpeg" width="500">

### 6. Difficulté rencontrée pendant l'installation

Une erreur d'installation liée au stockage a été observée pendant les manipulations en laboratoire.

<img src="./images/12-erreur-installation.jpeg" width="500">

La procédure exacte de correction de cette erreur n'a pas été documentée. Les vérifications suivantes confirment toutefois que le serveur server197 est actuellement opérationnel.

---

## 🔍 Partie 2 — Vérification du système

Connexion au serveur avec mon compte personnel :

```bash
ssh b300147065@10.7.236.197
```

### 7. Version de Proxmox et processeurs

```bash
pveversion
cat /proc/cmdline
lscpu
nproc
cat /sys/devices/system/cpu/online
```

<img src="./images/01-version-noyau-cpu.png" width="700">

| Élément | Résultat observé |
|---|---|
| Proxmox VE | 9.2.2 |
| Noyau Linux | 7.0.2-6-pve |
| Processeurs | 2 × Intel Xeon E5540 |
| Fréquence nominale | 2,53 GHz |
| Cœurs physiques | 8 |
| Threads par cœur | 2 |
| CPU logiques | 16 |
| CPU actifs | 0-15 |
| Virtualisation | Intel VT-x |

> Le serveur vérifié utilise actuellement `nomodeset`, sans `acpi=off`. Contrairement à la configuration proposée dans les consignes, les 16 CPU logiques sont disponibles. Aucun paramètre de démarrage du serveur partagé n'a été modifié.

---

### 8. Mémoire et stockage

```bash
lsmem
free -h
lsblk
```

<img src="./images/02-memoire-stockage.png" width="700">

| Élément | Résultat |
|---|---|
| Mémoire en ligne selon lsmem | 66 G |
| Mémoire totale selon free | 62 Gio |
| Swap | 8 Gio |
| Disque principal | 273,4 G |
| Disque NVMe | 953,9 G |
| Gestion des volumes | LVM |

Les volumes système et les volumes utilisés par les machines virtuelles sont détectés.

---

### 9. Périphériques PCI

```bash
lspci
```

<img src="./images/03-peripheriques-pci.png" width="700">

| Périphérique | Identification |
|---|---|
| Réseau | Broadcom NetXtreme II BCM5709 |
| RAID | HP Smart Array G6 |
| NVMe | SK hynix PC811 |
| Contrôleurs mémoire | Intel Xeon 5500 |

---

### 10. Modules Linux et interruptions

```bash
lsmod | head -20
cat /proc/interrupts | head -10
```

<img src="./images/04-modules-interruptions.png" width="700">

Les résultats montrent notamment des modules réseau, des modules de filtrage et des interruptions gérées par IO-APIC.

Les colonnes CPU0 à CPU15 confirment la présence des 16 processeurs logiques.

---

## 🌐 Partie 3 — Vérification du réseau

### 11. Interfaces et connectivité

```bash
ip -br a
ip route
ping -c 4 10.7.237.1
```

<img src="./images/05-reseau-connectivite.png" width="700">

| Paramètre | Valeur |
|---|---|
| Nom du serveur | server197 |
| Adresse IP | 10.7.236.197 |
| Préfixe | /23 |
| Masque | 255.255.254.0 |
| Réseau | 10.7.236.0/23 |
| Passerelle | 10.7.237.1 |
| Bridge | vmbr0 |
| État du bridge | UP |
| Paquets transmis | 4 |
| Paquets reçus | 4 |
| Perte | 0 % |

Le test confirme la communication avec la passerelle du réseau.

### 12. Vérification du DNS

```bash
cat /etc/resolv.conf
getent hosts www.proxmox.com
```

<img src="./images/06-verification-dns.png" width="700">

| Paramètre | Résultat |
|---|---|
| Serveur DNS | 8.8.8.8 |
| Domaine de recherche | labinfo.local |
| Résolution DNS | Réussie |

---

## 📝 Partie 4 — Questions de réflexion

### 1. À quoi sert le paramètre nomodeset ?

Il empêche l'activation du Kernel Mode Setting pendant le démarrage. Il peut résoudre certains problèmes d'affichage sur les anciennes cartes graphiques.

### 2. Pourquoi un ancien BIOS peut-il nécessiter acpi=off ?

Les tables ACPI d'un ancien BIOS peuvent être incompatibles avec un noyau Linux récent. La désactivation d'ACPI peut contourner certains blocages, mais elle peut aussi limiter des fonctionnalités matérielles et énergétiques.

### 3. Quelle est la différence entre ACPI et APIC ?

| Technologie | Fonction |
|---|---|
| ACPI | Configuration matérielle et gestion de l'énergie |
| APIC | Gestion et distribution des interruptions |

### 4. Pourquoi nolapic peut-il réduire le nombre de processeurs visibles ?

Ce paramètre désactive le contrôleur d'interruptions local. Cela peut empêcher le noyau d'initialiser correctement le fonctionnement multiprocesseur et limiter le nombre de CPU utilisables.

### 5. Quelle commande permet de vérifier les paramètres réellement utilisés au démarrage ?

```bash
cat /proc/cmdline
```

Cette commande affiche les paramètres transmis au noyau Linux lors du démarrage.

---

## 📊 Bilan final

| Vérification | État |
|---|---|
| Proxmox VE 9 | ✅ Opérationnel |
| Connexion SSH personnelle | ✅ Réussie |
| Processeurs | ✅ 16 CPU logiques |
| Mémoire | ✅ Détectée |
| Stockage principal | ✅ Détecté |
| Stockage NVMe | ✅ Détecté |
| Périphériques PCI | ✅ Détectés |
| Bridge réseau | ✅ Actif |
| Connectivité | ✅ 0 % de perte |
| DNS | ✅ Fonctionnel |

---

## 🏁 Conclusion

Ce laboratoire a permis de comprendre les étapes d'installation de Proxmox VE 9 sur un serveur HP ProLiant ainsi que les difficultés de compatibilité avec le matériel ancien.

Les vérifications réalisées le 11 décembre 2026 sur server197 confirment que l'hyperviseur est opérationnel, que les deux processeurs sont détectés et que les ressources matérielles et réseau sont disponibles.

Le serveur peut héberger les machines virtuelles nécessaires aux laboratoires INF1085.

---

## 📚 Références

- [Consignes du professeur](../README.md)
- [Documentation officielle Proxmox](https://pve.proxmox.com/pve-docs/)

---

**Ahmed-Islam Belkacemi — 300147065**
