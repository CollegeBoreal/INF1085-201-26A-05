# Proxmox — Liza Benhammouche

**INF1085 · 300151835**

## Accès au serveur vérifié

Le 8 décembre 2026, l’interface Web du nœud `server198` s’est ouverte à `https://10.7.236.198:8006/`. Elle affichait **Proxmox Virtual Environment 9.2.2**. La VM `201 (Liza-VM)` était visible et sa console s’ouvrait. Le [devoir 3.VMs](../../3.VMs/300151835/README.md) contient la capture de sa configuration dans Proxmox. La procédure suivante décrit les étapes d’installation et les commandes à exécuter sur l’hôte.

<img width="1272" height="117" alt="Interface Web Proxmox du serveur du laboratoire" src="https://github.com/user-attachments/assets/97e9191b-e023-4d0f-9941-1808bb730745" />


1. Confirmer le disque d’installation sur le serveur du groupe 2. Le réseau du labo est `10.7.236.0/23`, la passerelle `10.7.237.1` et le DNS `8.8.8.8`.
2. Sur le serveur attribué, démarrer l’ISO de Proxmox VE 9 avec les paramètres validés en classe. Choisir le disque système confirmé, configurer le nom d’hôte et le réseau, puis installer et redémarrer.
3. Ouvrir l’interface HTTPS sur le port 8006. Dans le terminal de l’hôte, relever les valeurs affichées.

```bash
pveversion
ip -br address
ip route
cat /proc/cmdline
lscpu
nproc
lsmem
lsblk
lspci
lsmod
```

## Questions de réflexion

1. `nomodeset` désactive la configuration vidéo précoce par le noyau, ce qui peut contourner un écran noir.
2. `acpi=off` peut contourner des problèmes de compatibilité avec les tables ACPI d’un ancien BIOS. Ce réglage peut désactiver des fonctions de gestion du matériel et de l’énergie.
3. ACPI décrit le matériel et la gestion de l’énergie. APIC gère les interruptions.
4. `nolapic` désactive le contrôleur APIC local. Selon la plateforme, cela peut empêcher l’activation de certains processeurs logiques.
5. `cat /proc/cmdline` affiche les paramètres réellement transmis au noyau.

## Configuration observée sur server198

Le [résumé du serveur](../../1.Diagnostics/300151835/README.md) indique deux sockets Intel Xeon E5540 à 2,53 GHz, huit processeurs logiques, 62,79 Gio de RAM et un démarrage en mode Legacy BIOS.

La [migration du disque de la VM 201](../../5.Storage/300151835/README.md) confirme que le stockage `nvme-storage` a reçu le disque virtuel `scsi0` de 40 Gio. La vue **Disks** du nœud affiche un disque de 293,56 Go et un NVMe de 1,02 To. Le [relevé des partitions GPT](../../1.Diagnostics/300151835/README.md#partitionnement-des-disques-de-server198) détaille leur utilisation.

## Configuration réseau vérifiée sur server198

Dans **System → Network**, le pont Linux `vmbr0` est actif et démarre automatiquement. Il relie les interfaces virtuelles au réseau physique par `nic0`. L’adresse de gestion est configurée sur le pont. La vue **System → DNS** indique `8.8.8.8` comme premier serveur DNS.

<img width="915" height="181" alt="Interface nic0 du pont vmbr0, adresse CIDR et passerelle sur server198" src="https://github.com/user-attachments/assets/791f0a99-c314-40e9-9daa-58a31653cb55" />


| Paramètre | Valeur observée |
| --- | --- |
| Hôte Proxmox | `10.7.236.198/23` |
| Passerelle | `10.7.237.1` |
| DNS | `8.8.8.8` |
| Interface de gestion | [Proxmox VE](https://10.7.236.198:8006) |

Les paramètres de dépannage `nomodeset acpi=off` figurent dans la procédure du DL360 G6. Après le démarrage, vérifier les paramètres actifs et le nombre de CPU détectés.

```bash
cat /proc/cmdline
cat /sys/devices/system/cpu/online
lscpu
```

## Vérification du démarrage sur server198

Le fichier `/proc/cmdline` contient `nomodeset` et `acpi=off`. Les deux paramètres de dépannage du cours sont donc actifs au démarrage observé.

Le fichier `/sys/devices/system/cpu/online` affiche `0-7`. La commande `lscpu` confirme huit processeurs logiques en ligne, avec deux sockets, quatre cœurs par socket et un fil d’exécution par cœur. Les deux processeurs physiques sont reconnus.

<img width="454" height="149" alt="Résultats de lscpu et paramètres du noyau sur server198" src="https://github.com/user-attachments/assets/8f65de8e-58a2-49e9-be23-bf0188a61edf" />


## Test d’accès depuis la maison du 13 décembre 2026

Après la connexion au VPN étudiant, FortiClient affichait une session active et des données reçues et envoyées. À l’adresse du [serveur attribué](../../3.VMs/.scripts/Check.md), le navigateur a reçu un certificat sur le port 8006 et affiché `NET::ERR_CERT_AUTHORITY_INVALID`.

Le serveur répond sur ce port. Le navigateur ne reconnaît pas l’autorité qui a émis le certificat. L’empreinte du certificat reste à confirmer auprès du collège.

### Accès à la console par le VPN

Après connexion à Proxmox, le résumé de `Liza-VM` indique `running` sur `server198`, avec 2 vCPU, 4 Gio de mémoire et un disque de démarrage de 32 Gio. La console noVNC a permis de terminer l’installation d’Ubuntu et de redémarrer la VM. Le résumé indique aussi `No Guest Agent configured`. Il faut donc consulter la console Linux pour relever l’adresse réseau.

<img width="366" height="281" alt="Résumé de Liza-VM en fonctionnement sur server198" src="https://github.com/user-attachments/assets/ffd7eeba-00ad-4d37-9daf-17a3f6f6a8ee" />
