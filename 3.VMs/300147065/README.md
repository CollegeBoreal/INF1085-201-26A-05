# 🖥️ Création d'une VM Ubuntu Server sur Proxmox VE

**Étudiant :** Ahmed-Islam Belkacemi  
**Numéro étudiant :** 300147065  
**Cours :** INF1085 — Linux  
**Groupe :** 5  

---

## 🎯 Objectif

L'objectif de ce laboratoire est de créer et configurer une machine virtuelle Ubuntu Server dans l'environnement Proxmox VE, puis de permettre son administration à distance à l'aide du protocole SSH.

Les principales tâches réalisées sont :

- création et configuration de la machine virtuelle ;
- installation d'Ubuntu Server 24.04.5 LTS ;
- configuration du réseau ;
- installation d'OpenSSH Server ;
- ajout de la clé SSH fournie par le professeur ;
- connexion à la VM depuis Windows PowerShell ;
- vérification du fonctionnement de la VM et de SSH.

---

## ⚙️ Étape 1 — Configuration de la machine virtuelle

Une nouvelle machine virtuelle nommée **Ahmed-Linux** a été préparée dans Proxmox.

La configuration matérielle de la VM a été définie avant l'installation d'Ubuntu Server.

<img src="./images/01-configuration-vm.png" width="700">

---

## 🖥️ Étape 2 — Création de la VM

Après validation des paramètres, la machine virtuelle a été créée dans Proxmox.

<img src="./images/02-vm-creee.png" width="700">

---

## 🌐 Étape 3 — Configuration réseau pendant l'installation

Pendant l'installation d'Ubuntu Server, l'interface réseau de la VM a été configurée afin de permettre sa connexion au réseau.

<img src="./images/03-reseau-ubuntu.png" width="700">

---

## 💾 Étape 4 — Configuration du stockage

Le stockage destiné à Ubuntu Server a été préparé pendant l'installation.

Le partitionnement du disque a été vérifié avant de poursuivre l'installation du système.

<img src="./images/04-partitions-disque.png" width="700">

---

## 🔐 Étape 5 — Installation du serveur SSH

L'option **Install OpenSSH server** a été activée pendant l'installation d'Ubuntu Server.

Cette configuration permet d'administrer la machine virtuelle à distance à partir d'un autre ordinateur.

<img src="./images/05-installation-ssh.png" width="700">

---

## ✅ Étape 6 — Installation terminée

L'installation d'Ubuntu Server s'est terminée correctement et le système était prêt à être redémarré.

<img src="./images/06-installation-terminee.png" width="700">

---

## 🐧 Étape 7 — Premier démarrage d'Ubuntu Server

Après le redémarrage, Ubuntu Server **24.04.5 LTS** a démarré correctement.

Le compte utilisateur utilisé sur la VM est :

```text
ahmed
```

Le nom d'hôte configuré est :

```text
ahmed-server
```

<img src="./images/07-demarrage-ubuntu.png" width="700">

---

## 🔐 Étape 8 — Vérification de SSH

Le fonctionnement de SSH a été vérifié sur Ubuntu.

Le socket SSH est actif et écoute les connexions sur le port **22**.

<img src="./images/08-ssh-socket.png" width="700">

---

## 💻 Étape 9 — Connexion depuis Windows PowerShell

Une connexion SSH vers la VM a été réalisée depuis Windows PowerShell.

Lors du laboratoire initial, la VM utilisait une adresse attribuée automatiquement par DHCP.

La connexion SSH a permis d'accéder au terminal Ubuntu avec le compte :

```text
ahmed@ahmed-server
```

<img src="./images/09-connexion-powershell.png" width="700">

---

## 🔑 Étape 10 — Vérification finale et clé SSH

La configuration SSH a été vérifiée dans le répertoire :

```bash
~/.ssh
```

Les permissions du répertoire `.ssh` et du fichier `authorized_keys` ont également été vérifiées.

La clé SSH fournie par le professeur est présente dans le fichier `authorized_keys`.

La vérification finale a également permis de confirmer :

```text
Utilisateur : ahmed
Hostname    : ahmed-server
```

<img src="./images/10-verification-finale.png" width="700">

---

## 🌐 Vérification avant correction réseau

La VM est toujours fonctionnelle sous **Ubuntu Server 24.04.5 LTS**.

Lors de la vérification récente, les commandes suivantes ont été utilisées :

```bash
hostname
hostname -I
whoami
```

Les résultats obtenus étaient :

```text
ahmed-server
10.7.236.173
ahmed
```

L'ancienne adresse IPv4 de l'interface `ens18` est donc :

```text
10.7.236.173
```

Cette adresse est attribuée dynamiquement et peut changer.

Une connexion SSH a également été réalisée avec succès depuis Windows PowerShell :

```powershell
ssh ahmed@10.7.236.173
```

---

## 📋 Configuration avant correction

| Composant | Configuration |
|---|---|
| **VM** | Ahmed-Linux |
| **VM ID** | 102 |
| **Système** | Ubuntu Server 24.04.5 LTS |
| **Utilisateur** | ahmed |
| **Hostname** | ahmed-server |
| **Interface réseau** | ens18 |
| **Ancienne adresse IP** | 10.7.236.173 |
| **Attribution IP** | DHCP |
| **SSH** | Fonctionnel |
| **Port SSH** | 22 |
| **Clé du professeur** | Configurée |

---

## ✅ Conclusion

La machine virtuelle **Ahmed-Linux** a été créée et Ubuntu Server **24.04.5 LTS** a été installé avec succès.

Le réseau de la VM fonctionne et une adresse IPv4 est attribuée automatiquement par DHCP.

Le serveur OpenSSH a été installé afin de permettre l'administration distante de la machine. La clé SSH fournie par le professeur a également été ajoutée et vérifiée.

Enfin, une connexion SSH depuis Windows PowerShell vers la VM a été réalisée avec succès, confirmant le bon fonctionnement de l'environnement Ubuntu Server.

---

## Correction réseau de la VM 102

**Ahmed-Islam Belkacemi — 300147065 | INF1085**

## Mise à jour du 13 décembre 2026
Corrections réalisées avec l’aide de Ouassim Ahmed Benamira.

## Diagnostic
La VM Ahmed-Linux utilisait DHCP et recevait 10.7.236.163, au lieu de l’adresse assignée 10.7.236.162. Le ping et SSH vers .162 échouaient.

![Diagnostic initial](images/01-diagnostic.png)
![Configuration DHCP](images/02-dhcp.png)

## Correction
Le fichier `/etc/netplan/50-cloud-init.yaml` a été sauvegardé dans `/root/50-cloud-init.yaml.bak`. Une adresse temporaire a permis de reprendre la connexion SSH, puis Netplan a été configuré ainsi :

```yaml
network:
  version: 2
  ethernets:
    ens18:
      dhcp4: false
      addresses:
        - 10.7.236.162/23
      routes:
        - to: default
          via: 10.7.237.1
      nameservers:
        addresses:
          - 8.8.8.8
```

```bash
sudo netplan generate
sudo netplan try --timeout 120
ip -br a
ip route
ping -c 3 10.7.237.1
systemctl is-active ssh
ssh-keygen -lf ~/.ssh/authorized_keys
```

## Résultat
Adresse .162 seule sur ens18, route statique, passerelle accessible (0 % de perte), SSH actif et clé du professeur présente. La connexion réelle du professeur et la persistance après redémarrage restent à tester.

![Validation réseau](images/03-validation.png)

