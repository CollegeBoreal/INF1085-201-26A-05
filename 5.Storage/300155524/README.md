# 5.Storage - Stockage Linux et Proxmox VE (300155524)

- **Étudiant :** Berihan Mohand Cherif (300155524)
- **Serveur Proxmox :** server46 (10.7.236.199)
- **Machine virtuelle :** 110
- **Stockage cible :** 
vme-storage (LVM-Thin)

## 1. Vérification du stockage et des disques

```bash
pvesm status
lsblk
pvs
vgs
lvs
```

![État du stockage et des disques](images/01-stockage-lsblk.png)

## 2. Déplacement du disque scsi0 de la VM 110 vers 
vme-storage et vérification

```bash
qm list
qm config 110
qm move-disk 110 scsi0 nvme-storage --delete 1
qm config 110
pvesm list nvme-storage
```

![Migration et vérification VM 110 sur nvme-storage](images/02-migration-vm110.png)
