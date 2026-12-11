# 🏢 Projet final : serveur web d'entreprise sécurisé et surveillé

> **Étudiant :** 300157416 (lounisyounes) · Groupe 4
> **Serveur :** VM 106 `VM-300157416` · Ubuntu 24.04.5 LTS · **https://10.7.236.208** · disque sur `nvme-storage` (Proxmox `10.7.236.200`)

TechNord Services est une **petite entreprise fictive** de soutien informatique. Elle a besoin d'un site web qui soit : 

1. **en ligne** (Nginx, HTTPS) ;
2. **géré à plusieurs**, chaque employé ayant les droits de son rôle et pas plus ;
3. **protégé** (pare-feu, SSH durci, bannissement automatique des attaques) ;
4. **sauvegardé et surveillé automatiquement**, avec réparation de Nginx s'il tombe.

Tout a été fait sur ma VM, en ligne de commande. Chaque capture ci-dessous montre les **vraies commandes** et leurs **vrais résultats**.

## 📑 Table des matières
- [🗺️ Architecture](#️-architecture)
- [👥 1. Utilisateurs, groupe et permissions](#-1-utilisateurs-groupe-et-permissions)
- [🌐 2. Serveur web Nginx en HTTPS](#-2-serveur-web-nginx-en-https)
- [🔒 3. Sécurité](#-3-sécurité)
- [⚙️ 4. Automatisation : scripts Bash et cron](#️-4-automatisation--scripts-bash-et-cron)
- [💥 5. Tests de panne](#-5-tests-de-panne)
- [🖥️ 6. Le site en ligne](#️-6-le-site-en-ligne)
- [🎤 Démonstration en classe](#-démonstration-en-classe)
- [🧗 Problèmes rencontrés](#-problèmes-rencontrés)
- [📚 Ce que j'ai appris](#-ce-que-jai-appris)

## 🗺️ Architecture

```text
 Internet / labo                     VM-300157416 (10.7.236.208)
 ───────────────     ┌──────────────────────────────────────────────────┐
                     │  UFW : seuls 22, 80, 443 entrent                │
  navigateur ──80──▶ │  Nginx :80  ──301──▶ :443 (TLS, en-têtes sécu)  │
  navigateur ─443──▶ │  Nginx :443 ──▶ /var/www/technord  (root:webdev)│
                     │                     ▲ écrit par alice, bob      │
  admin ─────22────▶ │  SSH (clé seulement, root interdit)             │
                     │   └─ fail2ban : 3 échecs → banni 1 h            │
                     │                                                  │
                     │  cron ─ */5 min ─▶ surveillance.sh ─▶ statut.html│
                     │       └ 2 h ─────▶ sauvegarde.sh  ─▶ /var/backups│
                     └──────────────────────────────────────────────────┘
```

| Fichier du dépôt | Installé dans la VM | Rôle |
|-|-|-|
| [`site/`](site/) | `/var/www/technord/` | Pages du site (accueil, équipe, 404, style) |
| [`config/technord.nginx`](config/technord.nginx) | `/etc/nginx/sites-available/technord` | Site Nginx : redirection HTTPS, TLS, en-têtes |
| [`config/99-technord.conf`](config/99-technord.conf) | `/etc/ssh/sshd_config.d/` | Durcissement SSH |
| [`config/jail.local`](config/jail.local) | `/etc/fail2ban/jail.local` | Règles fail2ban |
| [`config/technord.cron`](config/technord.cron) | `/etc/cron.d/technord` | Tâches planifiées |
| [`config/technord.logrotate`](config/technord.logrotate) | `/etc/logrotate.d/technord` | Rotation des journaux |
| [`scripts/sauvegarde.sh`](scripts/sauvegarde.sh) | `/usr/local/bin/` | Sauvegarde + rotation (7 jours) |
| [`scripts/surveillance.sh`](scripts/surveillance.sh) | `/usr/local/bin/` | Surveillance, auto-réparation, page d'état |
| [`scripts/restauration.sh`](scripts/restauration.sh) | `/usr/local/bin/` | Remise en place du site à partir d'une sauvegarde |

## 👥 1. Utilisateurs, groupe et permissions

| Compte | Rôle | Groupe | Droits sur le site |
|-|-|-|-|
| `alice` | Développeuse web | `webdev` | lecture + écriture |
| `bob` | Intégrateur web | `webdev` | lecture + écriture |
| `charlie` | Service à la clientèle | aucun | lecture seulement |
| `ubuntu` | Administrateur | `sudo` | tous les droits |

```bash
sudo groupadd webdev
sudo useradd -m -s /bin/bash -c "Alice - developpeuse web" -G webdev alice
sudo useradd -m -s /bin/bash -c "Bob - integrateur web" -G webdev bob
sudo useradd -m -s /bin/bash -c "Charlie - service clientele" charlie
```

![Utilisateurs et groupe](images/01-utilisateurs-groupe.png)

Le dossier du site appartient à `root:webdev`. Les dossiers sont en **`2775`** et les fichiers en **`664`** :

```bash
sudo chown -R root:webdev /var/www/technord
sudo find /var/www/technord -type d -exec chmod 2775 {} +
sudo find /var/www/technord -type f -exec chmod 664 {} +
```

| Chiffre | Signification |
|-|-|
| `2` | **setgid** : tout nouveau fichier créé dans le dossier appartient au groupe `webdev`, quel que soit son créateur |
| `7` | propriétaire (root) : lecture, écriture, exécution |
| `7` | groupe `webdev` : lecture, écriture, exécution, donc alice et bob peuvent modifier |
| `5` | les autres (charlie, Nginx `www-data`) : lecture seulement |

![Permissions du site](images/02-permissions-site.png)

**Test des droits.** Alice crée un fichier, Bob (même groupe) le modifie, Charlie peut le lire mais **pas écrire** :

![Test des permissions](images/03-test-permissions.png)

Le fichier créé par alice appartient bien au groupe `webdev` : c'est l'effet du bit setgid. Charlie reçoit `Permission denied`.

## 🌐 2. Serveur web Nginx en HTTPS

```bash
sudo apt install nginx fail2ban curl
# Certificat auto-signé valable 1 an pour l'IP du serveur
sudo openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -subj "/C=CA/ST=Ontario/L=Sudbury/O=TechNord Services/CN=10.7.236.208" \
  -addext "subjectAltName=IP:10.7.236.208" \
  -keyout /etc/ssl/technord/technord.key -out /etc/ssl/technord/technord.crt
sudo ln -sf /etc/nginx/sites-available/technord /etc/nginx/sites-enabled/technord
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx
```

![HTTPS et Nginx](images/04-https-nginx.png)

- `http://` → **301** vers `https://` : aucune page n'est servie en clair.
- `server_tokens off` : Nginx ne révèle plus sa version (`Server: nginx` au lieu de `nginx/1.24.0 (Ubuntu)`).
- En-têtes de sécurité : `X-Frame-Options` (contre le clickjacking), `X-Content-Type-Options`, `Referrer-Policy`.
- La clé privée TLS est en `600` dans un dossier `700` : seul root peut la lire.
- Les fichiers cachés (`.git`, `.htaccess`…) sont refusés (`deny all`), et une page 404 personnalisée est en place.

> ℹ️ Le certificat est **auto-signé** : c'est normal dans un labo sans nom de domaine. Le navigateur affiche donc un avertissement la première fois. En entreprise, on utiliserait Let's Encrypt (`certbot`) avec un vrai nom de domaine.

## 🔒 3. Sécurité

### Pare-feu UFW : tout est fermé sauf SSH, HTTP et HTTPS

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow OpenSSH            # AVANT d'activer, sinon on se coupe l'accès
sudo ufw allow 80/tcp comment "HTTP (redirection)"
sudo ufw allow 443/tcp comment "HTTPS"
sudo ufw --force enable
```

![Pare-feu UFW](images/05-pare-feu-ufw.png)

### SSH durci + fail2ban

[`99-technord.conf`](config/99-technord.conf) : connexion **par clé seulement**, **root interdit**, 3 essais par connexion au maximum. Le fichier est validé avec `sshd -t` avant le rechargement.

[`jail.local`](config/jail.local) : une adresse qui échoue **3 fois en 10 minutes** est **bannie 1 heure**. Deux prisons sont actives :
- `sshd` contre les attaques par force brute ;
- `nginx-botsearch` contre les robots qui cherchent `wp-login.php`, `phpmyadmin`, etc. (filtre vérifié avec `fail2ban-regex` sur le journal du site : 2 requêtes de test détectées).

![SSH et fail2ban](images/06-ssh-fail2ban.png)

## ⚙️ 4. Automatisation : scripts Bash et cron

```bash
sudo install -o root -g root -m 755 scripts/*.sh /usr/local/bin/
sudo install -o root -g root -m 644 config/technord.cron /etc/cron.d/technord
```

| Quand | Script | Ce qu'il fait |
|-|-|-|
| Chaque nuit à **2 h** | [`sauvegarde.sh`](scripts/sauvegarde.sh) | Archive `.tar.gz` du site **et** de toute la configuration (Nginx, certificat, SSH, fail2ban, cron) dans `/var/backups/technord` (`700`, archives `600`). Garde les **7 dernières** et écrit dans `/var/log/technord/sauvegarde.log` |
| **Toutes les 5 min** | [`surveillance.sh`](scripts/surveillance.sh) | Vérifie Nginx, la réponse HTTPS, SSH, fail2ban, UFW, le disque (< 80 %), la RAM (< 90 %) et l'âge de la dernière sauvegarde (< 26 h). **Redémarre Nginx** s'il est tombé, écrit un journal et publie la page [`/statut.html`](#️-6-le-site-en-ligne) |

![Sauvegarde et cron](images/07-sauvegarde-cron.png)

![Surveillance](images/08-surveillance.png)

Points de qualité des scripts :
- `set -euo pipefail` : le script s'arrête dès la première erreur.
- Ils vérifient qu'ils tournent en root.
- Chaque action est **datée** dans un journal, et `logrotate` compresse les journaux chaque semaine.
- La page d'état est écrite dans un fichier temporaire puis renommée (`mv`), pour qu'un visiteur ne voie jamais une page à moitié écrite.
- `surveillance.sh` renvoie comme code de sortie le **nombre de problèmes** détectés (0 = tout va bien).

## 💥 5. Tests de panne

### Panne n° 1 : Nginx s'arrête

```bash
sudo systemctl stop nginx          # le site ne répond plus (code 000)
sudo /usr/local/bin/surveillance.sh
```

![Panne Nginx](images/09-panne-nginx.png)

Le script **détecte** la panne, **redémarre Nginx** tout seul, le **note** dans le journal (`ALERTE ... redémarré automatiquement`), et le site répond de nouveau **200**. Avec cron, cette réparation se fait d'elle-même en 5 minutes au plus.

### Panne n° 2 : une employée supprime la page d'accueil par erreur

```bash
sudo -u alice rm /var/www/technord/index.html   # alice en a le droit (groupe webdev)
sudo /usr/local/bin/restauration.sh              # restaure la dernière sauvegarde
```

![Restauration](images/10-restauration.png)

Sans `index.html`, le site renvoie **403** (pas de page d'accueil, et la liste des fichiers est volontairement désactivée). Après la restauration, la page est revenue avec ses droits d'origine, et le site répond **200**.

### Attaque n° 3 : force brute SSH

Depuis une autre machine du labo (le Proxmox `10.7.236.200`, avec mon compte `B300157416`), j'ai fait **4 tentatives** de connexion avec un utilisateur inexistant (`pirate`) et une mauvaise clé :

```bash
for i in 1 2 3 4; do ssh -i cle-bidon pirate@10.7.236.208 true; done
```

![Test fail2ban](images/11-test-fail2ban.png)

fail2ban a vu les échecs (`Found 10.7.236.200`) et a **banni** l'adresse à la 3ᵉ tentative. Comme c'était un test, je l'ai ensuite débannie avec `fail2ban-client set sshd unbanip`.

## 🖥️ 6. Le site en ligne

Captures prises depuis mon PC, dans le navigateur, sur `https://10.7.236.208` :

![Accueil](images/12-site-accueil.png)

![Équipe](images/13-site-equipe.png)

La page **État du serveur** est générée par `surveillance.sh`. Cette capture vient de l'exécution lancée **par cron tout seul** à 00:25:01 (`(root) CMD ( /usr/local/bin/surveillance.sh)` dans le journal de cron). Après la panne de 00:21, le bilan est revenu à « Tout fonctionne normalement » :

![État du serveur](images/14-site-statut.png)

## 🎤 Démonstration en classe

| # | Je montre | Commande |
|-|-|-|
| 1 | Le site en HTTPS | ouvrir `https://10.7.236.208` |
| 2 | La redirection HTTP → HTTPS | `curl -I http://10.7.236.208` |
| 3 | Les droits par rôle | `sudo -u charlie touch /var/www/technord/x` → refusé |
| 4 | Le pare-feu | `sudo ufw status verbose` |
| 5 | fail2ban | `sudo fail2ban-client status sshd` |
| 6 | La panne et la réparation | `sudo systemctl stop nginx`, puis `sudo surveillance.sh` |
| 7 | La sauvegarde et la restauration | `sudo sauvegarde.sh`, `sudo ls -l /var/backups/technord` |
| 8 | Les journaux | `sudo tail /var/log/technord/*.log` |

## 🧗 Problèmes rencontrés

| Problème | Cause | Solution |
|-|-|-|
| Juste après `reload`, `curl http://` répondait encore `200` au lieu de `301` | `systemctl reload` remplace les processus Nginx en douceur : pendant une fraction de seconde, les anciens répondent encore | Attendre 2 secondes avant de tester. La redirection fonctionne (`301`) |
| La version de Nginx était encore visible sur le port 80 | `server_tokens off` n'était que dans le bloc HTTPS | Ajouté aussi dans le bloc HTTP |
| Risque de perdre l'accès SSH en activant UFW | Politique `deny incoming` | `ufw allow OpenSSH` **avant** `ufw enable`, et `sshd -t` avant chaque rechargement de SSH |
| Tester fail2ban sans me bannir moi-même | Les tests depuis mon PC auraient bloqué mon propre accès | Attaque simulée depuis une autre machine (le Proxmox), puis débannissement |

## 📚 Ce que j'ai appris
- Organiser les droits d'une équipe avec un **groupe** et le bit **setgid** plutôt que de tout donner à tout le monde.
- Mettre un site en **HTTPS** avec Nginx et OpenSSL, et réduire ce que le serveur révèle.
- La **défense en couches** : pare-feu, SSH par clé seulement, fail2ban.
- Écrire des scripts Bash **robustes** (vérifications, journaux, codes de sortie) et les planifier avec **cron**.
- Une sauvegarde ne vaut que si on a **testé la restauration**.
- Toujours **tester les pannes** soi-même avant qu'elles arrivent en production.
