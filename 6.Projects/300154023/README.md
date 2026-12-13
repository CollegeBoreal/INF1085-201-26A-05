# 🛡️ 6.Projects — Sentinelle 175 : portail d'état et de sécurité de ma VM

**300154023 · INF1085-201 Administration Linux · TSIQ · Groupe 2️⃣**

![Ubuntu](https://img.shields.io/badge/Ubuntu_Server-24.04_LTS-E95420?logo=ubuntu&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-site_durci-009639?logo=nginx&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-collecteur_+_sauvegarde-4EAA25?logo=gnubash&logoColor=white)
![systemd](https://img.shields.io/badge/systemd-timers-30D475)
![UFW](https://img.shields.io/badge/UFW-pare--feu-dc3c3d)
![Fail2ban](https://img.shields.io/badge/Fail2ban-anti_force_brute-8a2be2)

| 🖥️ Serveur Proxmox | 💻 VM | 🔗 Adresse | 🌐 Tableau de bord | 🔐 Accès SSH |
|---|:-:|---|---|---|
| `server198` — [10.7.236.198](https://10.7.236.198:8006) | **175** `vm-300154023` | `10.7.236.175/23`, passerelle `10.7.237.1` | **http://10.7.236.175/** | `ssh ubuntu@10.7.236.175` (clé du prof) |

---

## 🎯 Le projet en une phrase

**Sentinelle 175** transforme ma VM Ubuntu en serveur **surveillé, protégé et sauvegardé** : une page web affiche en direct l'état de la machine (ressources, services, pare-feu, tentatives d'intrusion, sauvegardes), pendant que le système se défend et sauvegarde sa configuration tout seul.

### 🤔 Pourquoi ce projet ?

Pendant les labos précédents, j'ai fait plusieurs constats :

- En **4.Root**, le message `Last login … from 10.7.237.151` m'a montré qu'on ne sait pas toujours **qui** se connecte à un serveur, ni **combien de tentatives** échouent.
- En **3.VMs**, j'ai configuré à la main l'IP fixe, la passerelle et la clé SSH du professeur : si ces fichiers sont perdus, **la VM devient injoignable**.
- En **5.Storage**, j'ai vu qu'un stockage qui se remplit sans surveillance finit par bloquer les VM.

Un administrateur ne peut pas taper `df -h`, `systemctl status` et `journalctl` toutes les cinq minutes. J'ai donc automatisé ces trois tâches : **observer**, **protéger**, **sauvegarder**.

---

## ✅ Ce que fait Sentinelle 175

| | Fonction | Comment |
|:-:|---|---|
| 📊 | **Tableau de bord web** en direct | Nginx sert une page HTML/CSS/JS qui relit `status.json` toutes les 15 s |
| ⏱️ | **Relevé automatique** chaque minute | Script Bash `sentinelle-collecte` lancé par un **timer systemd** |
| 📈 | **Historique d'une heure** | Courbes de la charge CPU et de la mémoire, avec infobulle au survol et vue en tableau |
| 🚦 | **Diagnostic automatique** | Pastille verte / orange / rouge + liste des points à vérifier (disque > 80 %, service arrêté, pare-feu coupé, relevé en retard…) |
| 🧱 | **Pare-feu UFW** | Tout l'entrant est refusé sauf **22/tcp** (SSH) et **80/tcp** (HTTP) |
| 🚫 | **Anti force brute** | **Fail2ban** : 5 échecs SSH en 10 min → l'adresse est bannie 15 min par une règle UFW |
| 🔒 | **Site web durci** | Version de Nginx masquée, en-têtes de sécurité (**CSP**, `X-Frame-Options`, `nosniff`…), fichiers cachés interdits |
| 💾 | **Sauvegarde quotidienne** | Archive de la configuration critique chaque nuit à 02:30, empreinte **SHA-256**, rotation sur **7 jours** |
| ⚙️ | **Installation en une commande** | `sudo bash install.sh` : installe, configure et **vérifie** tout (9 contrôles) ; peut être relancé sans risque |
| ♻️ | **Désinstallation propre** | `sudo bash desinstaller.sh` remet le site Nginx par défaut |

---

## 🏗️ Architecture

<img src="images/architecture.svg" alt="Architecture : navigateur et client SSH, pare-feu UFW, Nginx, collecteur et timers systemd, Fail2ban, sauvegardes" width="900">

**Le chemin d'une donnée, de la VM jusqu'à l'écran :**

```text
 chaque minute                                     toutes les 15 s
 ┌──────────────────────────┐   écrit   ┌─────────────────────┐   lit    ┌──────────────┐
 │ sentinelle-collecte.timer│──────────▶│ /var/www/sentinelle │◀─────────│  navigateur  │
 │   └─ sentinelle-collecte │           │     status.json     │  (Nginx) │   (app.js)   │
 └──────────────────────────┘           └─────────────────────┘          └──────────────┘
     /proc · df · ip · systemctl · ufw · fail2ban-client · journalctl
```

Le choix d'un **fichier JSON statique** est volontaire : il n'y a **aucun programme serveur** (pas de PHP, pas de base de données) exposé sur le réseau. Nginx ne fait que servir des fichiers ; tout le travail est fait en **root** par systemd, à l'intérieur de la VM. La surface d'attaque reste minimale.

---

## 📁 Organisation du dossier

```text
300154023/
├── README.md                          ← ce document
├── images/
│   └── architecture.svg               ← schéma ci-dessus
└── projet/
    ├── install.sh                     ← installation + 9 vérifications
    ├── desinstaller.sh                ← retour à l'état initial
    ├── bin/
    │   ├── sentinelle-collecte        ← relevé de l'état → status.json
    │   └── sentinelle-sauvegarde      ← archive + SHA-256 + rotation
    ├── systemd/
    │   ├── sentinelle-collecte.service / .timer     (chaque minute)
    │   └── sentinelle-sauvegarde.service / .timer   (chaque nuit, 02:30)
    ├── config/
    │   ├── nginx-sentinelle.conf      ← site Nginx
    │   ├── sentinelle-entetes.conf    ← en-têtes de sécurité HTTP
    │   └── fail2ban-sentinelle.local  ← prison sshd
    └── web/
        ├── index.html · style.css · app.js
        └── favicon.svg
```

| Fichier du projet | Installé dans |
|---|---|
| `bin/*` | `/usr/local/bin/` |
| `web/*` | `/var/www/sentinelle/` |
| `systemd/*` | `/etc/systemd/system/` |
| `config/nginx-sentinelle.conf` | `/etc/nginx/sites-available/sentinelle` (+ lien dans `sites-enabled`) |
| `config/sentinelle-entetes.conf` | `/etc/nginx/snippets/` |
| `config/fail2ban-sentinelle.local` | `/etc/fail2ban/jail.d/sentinelle.local` |

---

## 🚀 Installation sur la VM

Connecté à ma VM (`ssh ubuntu@10.7.236.175`), je récupère **uniquement mon dossier** du dépôt du cours (clonage partiel, pour ne pas télécharger les images de toute la classe) :

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/CollegeBoreal/INF1085-201-26A-05.git
cd INF1085-201-26A-05
git sparse-checkout set 6.Projects/300154023
cd 6.Projects/300154023/projet
sudo bash install.sh
```

Le script se déroule en 7 étapes et se termine par ses propres vérifications :

```text
==> 1/7  Installation des paquets
==> 2/7  Copie des scripts et du site web
==> 3/7  Configuration de Nginx
==> 4/7  Pare-feu UFW
==> 5/7  Fail2ban (protection SSH)
==> 6/7  Timers systemd (relevé chaque minute, sauvegarde chaque nuit)
==> 7/7  Vérifications
    [OK] nginx actif
    [OK] fail2ban actif (prison sshd)
    [OK] pare-feu UFW actif
    [OK] timer de relevé actif
    [OK] timer de sauvegarde actif
    [OK] page d'accueil servie (HTTP 200)
    [OK] status.json valide
    [OK] en-tête de sécurité CSP présent
    [OK] au moins une sauvegarde

Sentinelle 175 est en ligne :  http://10.7.236.175/
```

> 🔁 **Idempotent** : relancer `install.sh` (par exemple après une modification) ne casse rien ; il réécrit simplement les fichiers et redémarre ce qui doit l'être.

---

## 🧪 Démonstration : comment vérifier que tout fonctionne

### 1. Le tableau de bord

Ouvrir **http://10.7.236.175/** depuis un poste du labo.

| Zone de la page | Ce qu'on y lit |
|---|---|
| En-tête | Nom de la VM, IP, **pastille d'état global**, âge du dernier relevé |
| Tuiles | Disponibilité, charge CPU, mémoire utilisée, remplissage de `/` |
| Dernière heure | Deux courbes (charge et mémoire) — survoler pour lire chaque minute ; « Voir les données en tableau » pour les valeurs exactes |
| Services | `nginx`, `ssh`, `ufw`, `fail2ban`, `unattended-upgrades` et les deux timers |
| Stockage | Une jauge par système de fichiers (vert < 80 % ≤ orange < 90 % ≤ rouge) |
| Sécurité | État du pare-feu et ses règles, adresses bannies, échecs SSH des dernières 24 h, comptes `sudo`, mises à jour en attente |
| Sauvegardes | Dernière archive, taille, nombre conservé, prochaine exécution |
| Système | OS, noyau, processeur, IP, passerelle, swap |

> Les seuils sont **colorés et accompagnés d'un symbole** (✓ ! ✕) : l'information ne repose jamais sur la couleur seule. La page suit aussi le **thème clair ou sombre** du poste.

### 2. Les commandes de contrôle (en SSH sur la VM)

```bash
systemctl list-timers 'sentinelle*'            # les deux timers et leur prochaine exécution
curl -s http://localhost/status.json | jq .    # les données brutes du tableau de bord
sudo ufw status verbose                        # pare-feu : deny incoming, 22 et 80 ouverts
sudo fail2ban-client status sshd               # prison SSH : échecs et adresses bannies
sudo ls -lh /var/backups/sentinelle/           # les archives (7 maximum)
journalctl -t sentinelle                       # journal des sauvegardes
curl -sI http://localhost/ | grep -iE 'server|content-security'   # version masquée + CSP
```

### 3. Voir Fail2ban en action (sans se bloquer soi-même)

On peut simuler un bannissement avec une adresse de documentation (`203.0.113.0/24`, réservée aux exemples) :

```bash
sudo fail2ban-client set sshd banip 203.0.113.50     # bannir
sudo ufw status | grep 203.0.113.50                 # Fail2ban a ajouté une règle REJECT dans UFW
                                                    # → la page affiche « 1 adresse(s) bannie(s) »
sudo fail2ban-client set sshd unbanip 203.0.113.50   # lever le bannissement
```

### 4. Vérifier et restaurer une sauvegarde

Le dossier est réservé à root (`chmod 700`), on passe donc en shell root :

```bash
sudo -i
cd /var/backups/sentinelle
sha256sum -c sentinelle-*.sha256                       # intégrité : « OK » pour chaque archive
tar -tzf "$(ls -1t sentinelle-*.tar.gz | head -1)"      # contenu de la plus récente
# Restaurer un seul élément, par exemple la configuration réseau :
tar -xzf <archive>.tar.gz -C / etc/netplan
netplan apply
exit
```

---

## 🔍 Comment ça marche, pièce par pièce

### ⏱️ Les timers systemd (plutôt que cron)

```ini
# sentinelle-collecte.timer
[Timer]
OnBootSec=30s           # premier relevé 30 s après le démarrage
OnUnitActiveSec=1min    # puis toutes les minutes
AccuracySec=5s
```

```ini
# sentinelle-sauvegarde.timer
[Timer]
OnCalendar=*-*-* 02:30:00
RandomizedDelaySec=10min
Persistent=true         # si la VM était éteinte à 02:30, la sauvegarde est faite au démarrage
```

J'ai choisi systemd plutôt que `cron` parce que chaque exécution est **journalisée** (`journalctl -u sentinelle-collecte`), que `systemctl list-timers` montre la **prochaine** exécution, et que `Persistent=true` rattrape une sauvegarde manquée. Les services tournent avec `NoNewPrivileges` et `PrivateTmp`, et la sauvegarde avec une priorité d'entrées/sorties `idle` pour ne pas ralentir la VM.

### 📊 Le collecteur `sentinelle-collecte`

Il lit uniquement des sources **natives** de Linux et assemble le résultat avec `jq` (qui gère correctement les guillemets et caractères spéciaux, contrairement à un `echo` « à la main ») :

| Donnée | Source |
|---|---|
| Disponibilité, charge, mémoire | `/proc/uptime`, `/proc/loadavg`, `/proc/meminfo` (`MemAvailable`) |
| Disques | `df -P -B1` (sans `tmpfs`, `squashfs`…) |
| Réseau | `ip -4 -o addr`, `ip route show default` |
| Services | `systemctl is-active` (sur Ubuntu 24.04, `ssh` peut être lancé à la demande par `ssh.socket` : les deux sont vérifiés) |
| Pare-feu | `ufw status` |
| Bannissements | `fail2ban-client status sshd` |
| Échecs SSH 24 h | `journalctl -t sshd --since -24h` (lignes `Failed password`, `Invalid user`…) |
| Comptes administrateurs | `getent group sudo` |
| Mises à jour | `/usr/lib/update-notifier/apt-check` (total ; sécurité) |

Deux détails de robustesse :

- **Écriture atomique** : le JSON est écrit dans un fichier temporaire puis renommé (`mv`). Le navigateur ne lit donc **jamais un fichier à moitié écrit**.
- **Historique limité** : `/var/lib/sentinelle/historique.json` garde les **60 derniers relevés** (`jq '.[-60:]'`) : une heure, sans jamais grossir.

### 🌐 Nginx et les en-têtes de sécurité

| En-tête | Protection |
|---|---|
| `server_tokens off` | N'annonce plus la version de Nginx (`Server: nginx`) |
| `Content-Security-Policy: default-src 'self' …` | Le navigateur refuse tout script ou style venant d'ailleurs (protection contre l'injection) |
| `X-Frame-Options: DENY` | La page ne peut pas être intégrée dans un autre site (*clickjacking*) |
| `X-Content-Type-Options: nosniff` | Le navigateur respecte le type annoncé des fichiers |
| `Referrer-Policy: no-referrer` | Aucune adresse n'est transmise aux autres sites |
| `Cache-Control: no-store` sur `status.json` | Les données affichées sont toujours fraîches |

⚠️ **Piège rencontré** : avec Nginx, un `add_header` déclaré dans un bloc `location` **annule** tous ceux hérités du bloc `server`. J'ai donc placé les en-têtes dans un *snippet* (`sentinelle-entetes.conf`) inclus **dans chaque bloc**. De la même façon, le code JavaScript n'utilise que `textContent` (jamais `innerHTML`) : aucune donnée ne peut être interprétée comme du HTML.

### 🧱 UFW : l'ordre des commandes compte

```bash
ufw allow 22/tcp      # 1. d'abord autoriser SSH…
ufw allow 80/tcp
ufw default deny incoming
ufw --force enable    # 2. …ensuite activer le pare-feu
```

Activer le pare-feu **avant** d'autoriser le port 22 aurait coupé ma propre session SSH, et celle du professeur : la VM serait devenue inaccessible à distance.

### 🚫 Fail2ban

```ini
[DEFAULT]
bantime   = 15m
findtime  = 10m
maxretry  = 5
backend   = systemd     # lit le journal de systemd (Ubuntu 24.04)
banaction = ufw         # le bannissement devient une règle UFW visible

[sshd]
enabled = true
```

La clé du professeur et la mienne ne génèrent **aucun échec** : seuls les essais de mots de passe ou d'utilisateurs inexistants sont comptés.

### 💾 La sauvegarde

Ce qui est sauvegardé, et pourquoi :

| Élément | Raison |
|---|---|
| `/etc/netplan` | IP fixe `10.7.236.175/23` et passerelle (lab **3.VMs**) |
| `/etc/ssh/sshd_config*`, `~/.ssh/authorized_keys` | Accès SSH, dont la **clé du professeur** |
| `/etc/sudoers.d` | Droits administrateur (lab **4.Root**) |
| `/etc/nginx`, `/var/www/sentinelle` | Le site web |
| `/etc/ufw`, `/etc/fail2ban/jail.d` | Les règles de sécurité |
| unités `sentinelle-*` | Les timers eux-mêmes |

Chaque archive (`chmod 600`, lisible par root seulement, car elle contient de la configuration sensible) est accompagnée de son empreinte **SHA-256**. La rotation ne garde que les **7 plus récentes** : une semaine d'historique, sans remplir le disque.

---

## ✔️ Tests de validation

Avant de déployer sur la VM 175, j'ai testé le projet sur une **VM Ubuntu Server 24.04 vierge** :

| # | Test | Résultat attendu | Résultat |
|:-:|---|---|:-:|
| 1 | `sudo bash install.sh` sur un système vierge | 9 vérifications `[OK]` | ✅ |
| 2 | Relancer `install.sh` une 2ᵉ fois | Aucune erreur, mêmes 9 `[OK]` | ✅ |
| 3 | `curl -sI http://localhost/` | `Server: nginx` sans version + 5 en-têtes de sécurité | ✅ |
| 4 | `status.json` après 1 min | JSON valide (`jq .`), nouveau point dans l'historique | ✅ |
| 5 | `fail2ban-client set sshd banip 203.0.113.50` | Règle `REJECT` dans UFW, « 1 bannie » sur la page | ✅ |
| 6 | 8 sauvegardes de suite | Seulement 7 archives conservées, `sha256sum -c` : `OK` | ✅ |
| 7 | `sudo bash desinstaller.sh` | Page « Welcome to nginx! » de retour, timers supprimés | ✅ |
| 8 | Réinstallation après désinstallation | 9 `[OK]` | ✅ |

---

## 🔗 Lien avec les labos du cours

| Lab | Ce qu'il m'a apporté | Où on le retrouve dans le projet |
|---|---|---|
| **1.Diagnostics** | Inventorier le matériel (CPU, mémoire, disques) | Tuiles et carte « Système » : `/proc/cpuinfo`, `/proc/meminfo`, `df` |
| **2.Proxmox** | Installer l'hyperviseur | La VM tourne sur `server198` |
| **3.VMs** | IP fixe, passerelle, clé du prof | Affichées sur la page **et** sauvegardées chaque nuit (`/etc/netplan`, `authorized_keys`) |
| **4.Root** | Pas de `root` partagé, accès par clé | Comptes `sudo` affichés, échecs SSH comptés, Fail2ban |
| **5.Storage** | Surveiller le remplissage d'un stockage | Jauges de disques avec seuils 80 % / 90 % |

---

## 🧗 Choix techniques et difficultés

| # | Situation | Solution retenue |
|:-:|---|---|
| 1 | Afficher des données système sur une page web **sans** exposer un programme serveur | Un JSON statique régénéré par systemd ; Nginx ne sert que des fichiers |
| 2 | Le navigateur pourrait lire `status.json` pendant son écriture | Écriture dans un fichier temporaire puis `mv` (opération atomique) |
| 3 | `add_header` d'un `location` qui efface les en-têtes du `server` | *Snippet* inclus dans chaque bloc |
| 4 | Sur Ubuntu 24.04, `ssh.service` peut apparaître « inactif » alors que SSH répond | Vérifier aussi `ssh.socket` (activation à la demande) |
| 5 | Ne pas se couper l'accès en activant le pare-feu | Autoriser 22/tcp **avant** `ufw enable` |
| 6 | Avertissement `allowipv6 not defined` de Fail2ban sur Ubuntu 24.04 | Valeur explicite dans `/etc/fail2ban/fail2ban.d/sentinelle.local` |
| 7 | Une politique CSP stricte interdit les scripts et styles « en ligne » | Tout le code est dans `app.js` et `style.css` ; les graphiques sont dessinés en SVG par le DOM, sans bibliothèque externe |

---

## 🧹 Désinstallation

```bash
cd INF1085-201-26A-05/6.Projects/300154023/projet
sudo bash desinstaller.sh
```

Par prudence, le pare-feu **reste actif** (on ne réouvre pas une VM par erreur) et les sauvegardes sont **conservées**.

---

## 🔭 Améliorations possibles

- Servir la page en **HTTPS** (certificat auto-signé ou autorité interne du labo)
- Envoyer une **alerte** (courriel ou webhook) quand la pastille passe au rouge
- Copier les sauvegardes **hors de la VM** (vers le stockage Proxmox ou un autre serveur) : une sauvegarde sur le même disque ne protège pas d'une panne de ce disque
- Surveiller **plusieurs VM** depuis une seule page

---

## 📚 Ce que j'ai appris

- Écrire des scripts Bash **robustes** : `set -euo pipefail`, écriture atomique, scripts idempotents
- Créer mes propres **services et timers systemd**
- Construire du JSON proprement avec **`jq`**
- **Durcir** un serveur web : en-têtes HTTP, CSP, masquage de version
- Configurer un **pare-feu** sans se bloquer et relier **Fail2ban** à UFW
- Concevoir une **sauvegarde** utile : quoi sauvegarder, vérifier l'intégrité, limiter la rétention, savoir restaurer

---

## 📎 Références

- [README du cours — 6.Projects](../README.md)
- [`systemd.timer(5)`](https://www.freedesktop.org/software/systemd/man/latest/systemd.timer.html) · [`systemd.exec(5)`](https://www.freedesktop.org/software/systemd/man/latest/systemd.exec.html)
- [Nginx — `add_header`](https://nginx.org/en/docs/http/ngx_http_headers_module.html#add_header) · [MDN — Content-Security-Policy](https://developer.mozilla.org/fr/docs/Web/HTTP/Headers/Content-Security-Policy)
- [Ubuntu Server — Firewall (UFW)](https://documentation.ubuntu.com/server/how-to/security/firewalls/) · [Fail2ban](https://github.com/fail2ban/fail2ban)
- [`jq` manual](https://jqlang.org/manual/) · [`proc_meminfo(5)`](https://man7.org/linux/man-pages/man5/proc_meminfo.5.html)
