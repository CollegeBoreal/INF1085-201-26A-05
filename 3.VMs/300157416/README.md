# 🏗️ 3.VMs : ma machine virtuelle Ubuntu Server sur Proxmox

> ⚠️ **Note pour le professeur : changement d'adresse IP**
>
> L'adresse prévue pour moi dans la liste, **`10.7.236.192`**, est déjà utilisée par une autre machine (Debian, MAC `bc:24:11:87:15:c6`). Cette machine ne fait partie d'**aucune VM du Proxmox du groupe 4** (`10.7.236.200`).
> Pour éviter un conflit d'adresses, ma VM utilise **`10.7.236.208`** : j'ai vérifié par ARP qu'elle était libre, et elle n'est attribuée à personne dans `students.ps1`. 
> 👉 Pour la vérification automatique, la ligne qui me concerne devient : `"10.7.236.208|ubuntu|106"`.

## 📑 Table des matières
- [🎯 Objectif](#-objectif)
- [🧱 Configuration de ma VM](#-configuration-de-ma-vm)
- [🛠️ Étapes réalisées](#️-étapes-réalisées)
- [✅ Vérifications](#-vérifications)
- [🧗 Problèmes rencontrés et solutions](#-problèmes-rencontrés-et-solutions)
- [📚 Ce que j'ai appris](#-ce-que-jai-appris)

## 🎯 Objectif

Créer ma propre machine virtuelle sur le serveur Proxmox de mon groupe (groupe 4), y installer Ubuntu Server avec une **adresse IP fixe**, et autoriser le professeur à s'y connecter en SSH grâce à sa **clé publique**.

## 🧱 Configuration de ma VM

| Paramètre | Valeur |
|-|-|
| 🖥️ Hôte Proxmox | `10.7.236.200` (`server56`, Proxmox VE 9.2) |
| 🔢 VMID | **106** |
| 🏷️ Nom | `VM-300157416` |
| 🐧 Système | Ubuntu Server **24.04.5 LTS** (noble), noyau 6.8 |
| ⚙️ CPU / RAM | 2 cœurs (type `host`) / 2 Go |
| 💽 Disque | 32 Go sur `local-lvm` (contrôleur VirtIO SCSI) |
| 🌐 Carte réseau | VirtIO sur `vmbr0`, MAC `bc:24:11:81:6e:95` |
| 🔗 Adresse IP | **`10.7.236.208/23`** |
| 🚪 Passerelle | **`10.7.237.1`** |
| 🧭 DNS | `8.8.8.8` |
| 👤 Utilisateur | `ubuntu` (membre du groupe `sudo`) |
| 🔁 Démarrage auto | oui (`onboot: 1`) |

![VM 106 dans la liste du Proxmox (qm list, qm status)](images/01-proxmox-summary.png)

## 🛠️ Étapes réalisées

### 1. Choix du VMID et de l'adresse IP

Le Proxmox propose le prochain numéro libre :

```bash
pvesh get /cluster/nextid      # → 106
```

Pour l'adresse IP, un simple `ping` ne suffit pas : les VM qui ont un pare-feu ne répondent pas au ping, même quand elles existent. J'ai donc utilisé **ARP**, que le pare-feu ne bloque pas, car c'est le mécanisme qui relie une IP à une adresse MAC :

```bash
arping -c 2 -I vmbr0 10.7.236.192   # répond → occupée (MAC bc:24:11:87:15:c6)
arping -c 3 -I vmbr0 10.7.236.208   # aucune réponse → libre
```

Pour vérifier que la machine sur `.192` n'est pas une VM de notre serveur, j'ai comparé sa MAC avec celles de toutes les VM du Proxmox (`grep net0 /etc/pve/qemu-server/*.conf`) : aucune ne correspond.

### 2. Création de la VM à partir d'une image cloud Ubuntu

Au lieu d'installer depuis l'ISO, écran par écran, j'ai utilisé l'**image cloud officielle d'Ubuntu 24.04**. C'est un disque déjà installé, qui se configure tout seul au premier démarrage grâce à **cloud-init**.

```bash
# Création de la VM (sans disque)
qm create 106 --name VM-300157416 --memory 2048 --cores 2 --cpu host --ostype l26 \
  --net0 virtio,bridge=vmbr0,firewall=1 --scsihw virtio-scsi-pci --agent enabled=1

# Import de l'image cloud comme disque système, puis agrandissement à 32 Go
qm set 106 --scsi0 local-lvm:0,import-from=/var/lib/vz/template/iso/noble-server-cloudimg-amd64.img
qm disk resize 106 scsi0 32G
```

![Configuration matérielle de la VM 106 (qm config)](images/02-proxmox-hardware.png)

### 3. Configuration avec cloud-init (utilisateur, clés, IP fixe)

Proxmox ajoute à la VM un petit lecteur CD **cloud-init**. Au premier démarrage, Ubuntu y lit sa configuration : utilisateur, clés SSH, réseau.

```bash
qm set 106 --ide2 local-lvm:cloudinit --boot order=scsi0
qm set 106 --ciuser ubuntu --sshkeys cles.pub --nameserver 8.8.8.8
qm set 106 --ipconfig0 ip=10.7.236.208/23,gw=10.7.237.1
qm set 106 --onboot 1
qm start 106
```

Le fichier `cles.pub` contenait **ma clé publique** et la **clé publique du professeur** (`b300098957@ramena`). Il n'y a pas de mot de passe : la connexion se fait uniquement par clé.

![Configuration cloud-init générée par Proxmox (qm cloudinit dump)](images/03-proxmox-cloudinit.png)

### 4. Adresse IP fixe (Netplan)

cloud-init a transformé `ipconfig0` en configuration **Netplan** dans la VM :

```yaml
network:
  version: 2
  ethernets:
    eth0:
      match:
        macaddress: "bc:24:11:81:6e:95"
      addresses:
      - "10.7.236.208/23"
      nameservers:
        addresses:
        - 8.8.8.8
      set-name: "eth0"
      routes:
      - to: "default"
        via: "10.7.237.1"
```

- **`/23`** correspond au masque `255.255.254.0` : le réseau va de `10.7.236.0` à `10.7.237.255` (510 adresses). C'est pour ça que la passerelle `10.7.237.1` est dans le même réseau que `10.7.236.208`.
- La **route par défaut** envoie vers la passerelle tout ce qui ne fait pas partie du réseau local, Internet par exemple.
- Une **IP fixe** est indispensable pour un serveur : le professeur et ses scripts doivent toujours le retrouver à la même adresse.

### 5. Mises à jour et agent invité

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y qemu-guest-agent      # permet à Proxmox de voir l'IP et d'arrêter proprement la VM
sudo systemctl enable --now qemu-guest-agent
sudo systemctl enable ssh                 # SSH démarre à chaque boot
sudo reboot                               # nouveau noyau installé
```

### 6. Clé SSH du professeur

La clé du professeur se trouve dans `~/.ssh/authorized_keys`, avec les bonnes permissions :

```text
700 /home/ubuntu/.ssh
600 /home/ubuntu/.ssh/authorized_keys
```

```text
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5... younes.lounis@monboreal.ca
ssh-rsa     AAAAB3NzaC1yc2EAAAAD... b300098957@ramena
```

SSH **refuse** d'utiliser `authorized_keys` si le dossier ou le fichier est modifiable par d'autres utilisateurs (`StrictModes`). Sinon, n'importe qui pourrait y ajouter sa propre clé.

![Clés autorisées](images/04-authorized-keys.png)

## ✅ Vérifications

| Test | Commande | Résultat obtenu |
|-|-|-|
| Système | `hostnamectl` | Ubuntu 24.04.5 LTS, virtualisation `kvm` |
| Adresse IP | `ip a` | `inet 10.7.236.208/23` sur `eth0` |
| Passerelle | `ip route` | `default via 10.7.237.1 dev eth0` |
| Passerelle joignable | `ping -c 3 10.7.237.1` | 3/3 reçus, 0 % de perte |
| Internet | `ping -c 3 8.8.8.8` | 3/3 reçus, ~3 ms |
| DNS | `ping -c 3 google.com` | nom résolu, 0 % de perte |
| SSH | `systemctl is-active ssh` | `active` (port 22 en écoute) |
| Agent invité | `qm agent 106 ping` (sur le Proxmox) | OK |
| Test du prof (simulation) | `ssh ubuntu@10.7.236.208 "systemctl is-active ssh"` | `active` |

![ip a et ip route](images/05-ip-route.png)
![Ping passerelle, Internet et DNS](images/06-ping.png)

## 🧗 Problèmes rencontrés et solutions

| Problème | Cause | Solution |
|-|-|-|
| `10.7.236.192` répondait déjà en SSH | Une autre machine (Debian, MAC `bc:24:11:87:15:c6`) utilise cette IP, et elle n'est pas sur notre Proxmox | Recherche d'une IP libre par ARP → `10.7.236.208`, et note au professeur |
| Le `ping` indiquait des IP « libres » qui étaient en fait occupées | Le pare-feu des VM bloque l'ICMP | Utiliser `arping`, car ARP ne peut pas être filtré sur le réseau local |
| Le serveur Proxmox n'était pas joignable depuis mon portable | J'étais sur un Wi-Fi qui n'a pas accès au réseau `10.7.236.0/23` | Connexion au réseau du labo |
| `local-lvm` affiche un avertissement de surallocation | La somme des disques *thin* des VM dépasse la taille du pool | Pas bloquant pour l'instant, le disque sera déplacé vers `nvme-storage` au devoir 5 |

## 📚 Ce que j'ai appris
- **Proxmox** est un hyperviseur de type 1 : il s'installe directement sur le serveur et fait tourner plusieurs VM isolées, chacune avec son VMID, son disque et sa carte réseau virtuelle sur le pont `vmbr0`.
- **cloud-init** permet de déployer un serveur déjà configuré (utilisateur, clés, IP) sans passer par l'installateur. C'est ce qu'on utilise en entreprise et dans le cloud.
- **Ping et ARP** : une machine peut ignorer un ping, mais elle doit répondre en ARP pour communiquer. C'est donc la bonne méthode pour savoir si une IP est vraiment libre.
- **Authentification par clé** : le serveur garde la clé **publique**, et seul le détenteur de la clé **privée** peut se connecter. C'est plus sûr qu'un mot de passe, et ça permet au professeur de vérifier nos VM automatiquement.
- **Netplan** : la configuration réseau d'Ubuntu est décrite en YAML (adresse, masque, route par défaut, DNS).
