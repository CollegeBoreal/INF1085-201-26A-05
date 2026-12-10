# 🐧 Installation d’Ubuntu Server sur Proxmox

**Cours** · INF1085-201 — Administration Linux  
**Matricule** · 300155524  
**Groupe** · 3  
**Identifiant Proxmox** · 110

## 🖥️ Création de la machine virtuelle

J’ai créé la VM sur le nœud `server46` avec **2 cœurs**, **2 Gio de RAM** et un disque virtuel `scsi0` de **20 Gio** sur `local-lvm`. J’ai monté l’ISO Ubuntu Server 24.04.3 LTS dans le lecteur virtuel `ide2`. La carte réseau VirtIO est reliée au pont `vmbr0`.

![Résumé de la configuration initiale de la VM 110 dans Proxmox](images/configuration-proxmox.png)

Au premier démarrage, QEMU a signalé que le serveur ne fournissait pas la fonction AES exigée par le type de processeur `x86-64-v2-AES`. Dans les paramètres de la VM, j’ai sélectionné `x86-64-v2`. Le menu d’installation Ubuntu s’est ensuite affiché.

## 🌐 Installation et réseau

J’ai choisi le stockage guidé avec LVM et activé OpenSSH dans l’installateur. J’ai configuré une adresse IPv4 statique sur l’interface `ens18`.

| Paramètre | Valeur |
|---|---|
| Réseau | `10.7.236.0/23` |
| Adresse de la VM | `10.7.236.179` |
| Passerelle | `10.7.237.1` |
| Serveur DNS | `8.8.8.8` |

![Option d’installation d’OpenSSH cochée](images/configuration-openssh.png)

Après le redémarrage, je me suis connecté à la console avec le compte `cherif`. Ubuntu a affiché la version **24.04.3 LTS** et l’adresse IPv4 `10.7.236.179` sur `ens18`.

![Premier démarrage d’Ubuntu et adresse de l’interface réseau](images/premier-demarrage.png)

## 🔑 Accès SSH pour la correction

Depuis Windows PowerShell, j’ai ouvert une session SSH avec `ssh cherif@10.7.236.179`. J’ai ensuite ajouté la clé publique du professeur au fichier `authorized_keys` du compte `ubuntu`, prévu pour la correction, et vérifié sa présence.

![Vérification de la présence de la clé du professeur pour le compte ubuntu](images/cle-ssh-professeur-ubuntu.png)
