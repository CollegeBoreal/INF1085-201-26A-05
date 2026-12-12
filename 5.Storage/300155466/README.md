# 💾 5. Storage – Stockage sous Linux et Proxmox VE

## Informations personnelles

- Étudiante : Hana Rekhila
- Matricule : 300155466
- Cours : INF1085-201-26A-05
- Serveur : server46
- Adresse IP : 10.7.236.199
- Machine virtuelle : 108 (hana)
- Proxmox VE : 9.2.2

## 🎯 Objectif

Comprendre le stockage sous Linux, identifier les disques et les partitions, comprendre LVM-Thin et déplacer le disque d'une machine virtuelle vers un stockage NVMe.

## 1. Identification des disques

Connexion au serveur avec PowerShell et SSH :

```bash
ssh B300155466@10.7.236.199
```

Affichage des disques :

```bash
lsblk -d
```

Résultat :

- sda : 273,4 Go
- nvme0n1 : 953,9 Go

<img src="images/01-disques.png" width="600">

## 2. Vérification des partitions

```bash
lsblk -o NAME,SIZE,TYPE | grep -E 'disk$|part$'
```

Le disque NVMe possède déjà une partition nvme0n1p1 de 953,9 Go.

<img src="images/02-partitions.png" width="600">

## 3. Vérification du stockage LVM-Thin

```bash
lsblk
```

Le stockage NVMe contient déjà :

- VG : nvme-vg
- Thin Pool : data
- Capacité du Thin Pool : 953,6 Go

Le stockage étant déjà utilisé par plusieurs machines virtuelles, je n'ai pas recréé les partitions ni les volumes LVM.

<img src="images/03-lvm.png" width="600">

## 4. Vérification des stockages Proxmox

```bash
pvesm status
```

J'ai également essayé :

```bash
sudo pvesm status
```

Mon compte ne possède pas les permissions administratives nécessaires pour exécuter cette commande.

## 5. Identification de la machine virtuelle

Dans Proxmox, j'ai sélectionné la VM 108 (hana), puis Hardware.

Configuration :

- RAM : 2 Go
- CPU : 2
- Disque : scsi0
- Taille : 32 Go
- Stockage actuel : local-lvm

<img src="images/04-avant.png" width="600">

## 6. Migration vers le stockage NVMe

Dans Hardware, j'ai sélectionné :

Hard Disk (scsi0) → Disk Action → Move Storage

La commande prévue dans le laboratoire est :

```bash
qm move_disk 108 scsi0 nvme-storage
```

Cependant, le stockage de destination n'était pas accessible dans l'interface. La migration reste à effectuer après vérification des permissions.

## 🧠 Questions de réflexion

### 1. Quelle est la différence entre HDD, SSD SATA et NVMe ?

Le HDD utilise des composants mécaniques. Le SSD SATA est plus rapide et le NVMe utilise PCI Express pour obtenir de meilleures performances.

### 2. Quel est le rôle d'une partition ?

Elle permet de diviser et d'organiser l'espace d'un disque.

### 3. À quoi sert un système de fichiers ?

Il permet d'organiser, de stocker et de retrouver les fichiers.

### 4. Que signifient PV, VG et LV ?

- PV : Physical Volume
- VG : Volume Group
- LV : Logical Volume

### 5. Pourquoi Proxmox utilise-t-il LVM-Thin ?

Il permet d'allouer dynamiquement l'espace de stockage selon les besoins des machines virtuelles.

### 6. Quelle commande affiche les stockages Proxmox ?

```bash
pvesm status
```

### 7. Quel est l'avantage du NVMe pour les VM ?

Il améliore la vitesse de lecture et d'écriture des données.

## ✅ Conclusion

Ce laboratoire m'a permis de comprendre les disques, les partitions et le stockage LVM-Thin sous Proxmox. J'ai identifié le stockage actuel de ma machine virtuelle. La migration vers le NVMe reste à réaliser en raison du problème d'accès rencontré.
