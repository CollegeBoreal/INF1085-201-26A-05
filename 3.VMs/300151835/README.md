# VMs — Liza Benhammouche

**INF1085 · 300151835**

## Configuration vérifiée dans Proxmox

| Élément | Valeur observée |
| --- | --- |
| VM | `201 (Liza-VM)` |
| Nœud | `server198` |
| Processeurs et mémoire | 2 vCPU, 4 Gio |
| Réseau virtuel | VirtIO sur `vmbr0` |
| Disque `scsi0` | 40 Gio sur `nvme-storage` |
| Disque `scsi1` | 32 Gio sur `local-lvm`, disque de démarrage Ubuntu |
| Média d’installation | Ubuntu Server 24.04.3 LTS |

![Configuration matérielle de Liza-VM dans Proxmox](https://github.com/user-attachments/assets/462d1aba-1057-4697-96aa-54f6b18333b5)

La console affiche Ubuntu 24.04.3 LTS après le redémarrage. L’adresse `10.7.236.173` est celle attribuée par le cours. La VM utilise maintenant `10.7.236.173/23` et le service SSH est actif.


1. Ouvrir Proxmox sur le serveur du groupe. Si la VM attribuée existe, ouvrir sa console. Si elle doit être créée, choisir **Create VM**.
2. Pour une nouvelle VM, choisir un VMID libre et un nom, par exemple `linux-300151835`. Sélectionner l’ISO Linux, le CPU, la mémoire, le disque et le bridge selon les consignes du groupe.
3. Démarrer la VM et ouvrir une session dans sa console. Installer Linux si la VM est neuve.
4. Sur l’hôte, vérifier la VM avec `qm status 201` et `qm config 201`. Dans la VM, lancer les commandes suivantes.

```bash
hostnamectl
ip -br address
ip route
lsblk
```

La capture matérielle identifie le nœud, le VMID, les processeurs, la mémoire et les disques. Dans Ubuntu, `findmnt /` identifie le volume racine et `lsblk` permet de retrouver le disque qui le contient.

## Vérifier la VM attribuée

Le tableau du groupe 2 associe ce numéro étudiant à `ubuntu@10.7.236.173`. Ouvrir la console de cette VM sur le nœud `10.7.236.198` et vérifier son adresse et le service SSH.

```bash
ip -br address
ip route
systemctl status ssh.socket ssh.service --no-pager
ss -ltn 'sport = :22'
```

Si `ssh.socket` est actif, le système peut démarrer `ssh.service` à la première connexion. Vérifier que le port 22 est en écoute avant de tester la connexion depuis le poste client.

Si le serveur OpenSSH manque, l’installer et démarrer le service depuis la console Ubuntu.

```bash
sudo apt update
sudo apt install openssh-server
sudo systemctl enable --now ssh
```

Depuis un poste qui a accès au réseau du collège, tester `ssh ubuntu@10.7.236.173`. Si la connexion expire, vérifier d’abord que la VM est démarrée, que son interface est reliée au bridge prévu et que son IP correspond à celle du tableau. Appliquer la consigne du cours pour autoriser la clé publique du professeur sur le compte Ubuntu, puis faire vérifier la connexion.

Le [contrôle SSH du cours](../.scripts/Check.md) du 26 novembre signale une connexion impossible pour cette VM. Le port 22 est également resté inaccessible lors d’un test depuis l’environnement de travail à distance.

## Procédure de vérification

La capture Proxmox figure dans la section Configuration vérifiée. La capture de la console figure en fin de rapport. Pour reproduire les contrôles, lancer les commandes suivantes dans la VM.

```bash
{ hostnamectl; ip -br address; ip route; lsblk; findmnt /; systemctl is-active ssh.socket ssh.service; ss -ltn 'sport = :22'; } | tee verification-vm-201.txt
```

Faire confirmer par le professeur que la connexion SSH avec sa clé publique fonctionne.


## Relevé du 13 décembre 2026 depuis le VPN étudiant

Sur `server198`, la VM `201 (Liza-VM)` fonctionne avec 4 Gio de mémoire et deux cœurs sur un socket. Le contrôleur SCSI affiché est `LSI 53C895A`. La carte VirtIO utilise le pont `vmbr0`. Le lecteur `ide2` contient `ubuntu-24.04.3-live-server-amd64.iso`.

La console affiche **Guided storage configuration**. Le disque sélectionné est `QEMU_QEMU_HARDDISK_drive-scsi1` de 32 Gio avec LVM activé. Le [relevé des volumes](../../5.Storage/300151835/README.md) permet de vérifier cette cible avant de valider le partitionnement. Le démarrage sur disque est confirmé ci-dessous. Le test local du port 22 figure en fin de rapport.


## Contrôles pendant l’installation du 13 décembre 2026

La console de la VM 201 a permis de vérifier les valeurs suivantes dans le terminal temporaire de l’installateur. Le système en cours d’installation est monté sous `/target`.

| Commande | Résultat observé |
| --- | --- |
| `cat /target/etc/hostname` | `ubuntu-300151835` |
| `ip -br -4 a` | `ens18` active, `10.7.237.136/23` |
| `ip route` | Route par défaut via `10.7.237.1` sur `ens18`, attribuée par DHCP |
| `lsblk /dev/sdb` | Disque de 32 Gio, `sdb2` monté sur `/target/boot`, volume logique sur `sdb3` monté sur `/target` |
| `df -h /target` | 15 Gio au total, 5,6 Gio utilisés, 8,4 Gio disponibles, occupation de 41 % |

Le bail DHCP et l’adresse attribuée par le cours (`10.7.236.173/23`) appartiennent au réseau `10.7.236.0/23`. Après redémarrage, vérifier l’adresse de `ens18` avant le test SSH. Dans Proxmox, l’ordre de démarrage observé est `ide2`, puis `scsi1`.


### Installation sur la VM 201

Le journal montre la création du volume LVM, l’installation de GRUB et le lancement des mises à jour de sécurité.

<img width="1070" height="740" alt="clipboard" src="https://github.com/user-attachments/assets/10c66a3f-1a31-452d-8fe9-4d2f20edecc8" />


Le terminal de l’installateur affiche le nom `ubuntu-300151835`, les paramètres réseau et les montages sous `/target`. Au moment de la capture, `df -h /target` indique 42 % d’espace utilisé.

<img width="940" height="440" alt="clipboard" src="https://github.com/user-attachments/assets/4543e7a4-c231-47e0-9956-5495093b3905" />

## Fin de l’installation et premier démarrage

L’installateur affiche « Installation complete! » après les mises à jour de sécurité.

<img width="1160" height="730" alt="Installation Ubuntu terminée dans la VM 201" src="https://github.com/user-attachments/assets/98c88919-b477-4531-b185-18fc70600acf" />

Après éjection de l’ISO du lecteur `ide2`, la VM a démarré sur `scsi1`. La console `tty1` affiche le nom `ubuntu-300151835` et la version Ubuntu 24.04.3 LTS.

<img width="335" height="30" alt="Premier démarrage sur disque de la VM 201" src="https://github.com/user-attachments/assets/6f66e063-171d-4bb8-844c-2fbfa79c3208" />

## Premier démarrage avant la configuration réseau

Le nom `ubuntu-300151835` apparaît dans la console. `ens18` était active sur `10.7.237.39/23` avec la passerelle `10.7.237.1`. Cette adresse DHCP diffère de celle du cours. Le service `ssh` était alors inactif. Les vérifications ont été effectuées dans noVNC.

`lsblk` confirme que `/boot` se trouve sur `sdb2` et que le volume logique de 15 Gio sur `sdb3` héberge `/`. `df -h /` indique 41 % d’occupation. Le disque `sda` de 40 Gio apparaît sans point de montage.

<img width="760" height="410" alt="Réseau, volumes et état SSH après démarrage" src="https://github.com/user-attachments/assets/d81c6d98-ed97-4efb-8914-89e6f0072bcf" />

## Adresse statique et validation SSH

Après trois sondes ARP sans réponse, j’ai configuré `ens18` avec Netplan et validé le changement avec `netplan try`. L’adresse est `10.7.236.173/23` et la route par défaut passe par `10.7.237.1`.

- `sshd -t` a validé la configuration d’OpenSSH Server.
- `systemctl is-enabled ssh` renvoie `enabled` et `systemctl is-active ssh` renvoie `active`.
- Depuis la VM, le port 22 de `10.7.236.173` renvoie la bannière OpenSSH 9.6p1.
- L’empreinte de la clé inscrite dans `~/.ssh/authorized_keys` correspond à celle de la clé publique du [cours](../README.md). La connexion depuis le poste du professeur reste à confirmer avec `ssh ubuntu@10.7.236.173`.

<img width="1150" height="227" alt="Adresse statique, route, service SSH et empreinte de la clé du cours" src="https://github.com/user-attachments/assets/7cc2bb99-e848-4dfa-a386-8e51d18532d0" />

## Test SSH depuis le nœud Proxmox

Depuis `server198`, la lecture de la première ligne renvoyée par `10.7.236.173` sur le port TCP 22 a donné `SSH-2.0-OpenSSH_9.6p1 Ubuntu-3ubuntu13.20`. La VM répond donc à une requête SSH venant de l’hôte. Ce test s’arrête avant l’authentification du compte `ubuntu`.

<img width="412" height="36" alt="Réponse OpenSSH de la VM 201 observée depuis server198" src="https://github.com/user-attachments/assets/df243de2-cdf9-4a44-83f1-81fea1560717" />
