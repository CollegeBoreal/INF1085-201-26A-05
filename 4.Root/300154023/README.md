# 🔐 4.Root — Mon compte administrateur Proxmox

**300154023 · INF1085-201 Administration Linux · TSIQ · Groupe 2️⃣**

| 👥 Groupe | 🖥️ Serveur Proxmox | 👤 Compte Linux | 🔑 Compte Proxmox | 🛡️ Rôle | 🔐 Accès SSH |
|:-:|---|---|---|---|---|
| 2️⃣ | `server198` — [10.7.236.198](https://10.7.236.198:8006) (PVE 9.2.2) | `B300154023` | `B300154023@pam` | `Administrator` sur `/` | clé **ed25519**, sans mot de passe |

## 🎯 Objectif

Ne plus administrer Proxmox avec le compte partagé `root@pam`, mais avec **mon propre compte administrateur** : un compte Linux, déclaré dans Proxmox, avec le rôle `Administrator`, et accessible en SSH **par clé** plutôt que par mot de passe.

## ✅ Résultat

| Critère | Preuve | État |
|---|---|:-:|
| 🥉 Utilisateur créé | `uid=1005(B300154023)` + `B300154023@pam` dans `pveum user list` — [§2](#2-créer-mon-compte-linux) [§3](#3-déclarer-le-compte-dans-proxmox) | ✅ |
| 🥈 Assigné Administrateur | `/ │ Administrator │ user │ B300154023@pam │ 1` dans `pveum acl list` — [§4](#4-donner-le-rôle-administrator) | ✅ |
| 🥇 Clé SSH étudiant créée | `ssh B300154023@10.7.236.198` **sans mot de passe** — [§6](#6-créer-ma-clé-ssh-ed25519) à [§8](#8-test--connexion-sans-mot-de-passe) | ✅ |
| 🏆 README | Démarche complète, 14 captures, explications et difficultés | ✅ |

## 📑 Table des matières

1. [Pourquoi ne pas tout faire en root ?](#-pourquoi-ne-pas-tout-faire-en-root-)
2. [Connexion au serveur en root](#1-connexion-au-serveur-en-root)
3. [Créer mon compte Linux](#2-créer-mon-compte-linux)
4. [Déclarer le compte dans Proxmox](#3-déclarer-le-compte-dans-proxmox)
5. [Donner le rôle Administrator](#4-donner-le-rôle-administrator)
6. [Connexion à l'interface web](#5-connexion-à-linterface-web-avec-mon-compte)
7. [Créer ma clé SSH](#6-créer-ma-clé-ssh-ed25519)
8. [Déposer la clé sur le serveur](#7-déposer-la-clé-publique-sur-le-serveur)
9. [Connexion sans mot de passe](#8-test--connexion-sans-mot-de-passe)
10. [Vérifications finales](#9-vérifications-finales-en-root)
11. [Difficultés rencontrées](#-difficultés-rencontrées)

---

## 🤔 Pourquoi ne pas tout faire en root ?

Mon serveur m'a donné la réponse dès ma première connexion :

```text
Last login: Wed Dec  9 19:07:26 2026 from 10.7.237.151
```

Quelqu'un s'est connecté en `root` la veille depuis le poste `10.7.237.151`. **Impossible de savoir qui.** Le journal des tâches de Proxmox montre la même chose ([§5](#5-connexion-à-linterface-web-avec-mon-compte)) :

| User name | Action | Qui était-ce ? |
|---|---|---|
| `b300151732@pam` | VM 102 - Reboot | ✅ L'étudiant 300151732 |
| `root@pam` | VM/CT 100 - Console | ❓ N'importe qui connaissant le mot de passe root |

| | `root@pam` partagé | Un compte par administrateur |
|---|:-:|:-:|
| Savoir **qui** a fait une action | ❌ | ✅ |
| Retirer l'accès d'**une** personne | ❌ il faut changer le mot de passe de tout le monde | ✅ on désactive son compte |
| Mot de passe connu de toute la classe | ❌ | ✅ chacun le sien |
| Droits adaptés à chacun | ❌ tout ou rien | ✅ grâce aux **ACL** |

➡️ `root` reste réservé aux urgences (dépannage, récupération, réinitialisation de mots de passe).

### 🧭 Comment Proxmox gère les droits

```text
   Utilisateur            Rôle                  Chemin
 B300154023@pam  ──▶  Administrator  ──▶  /  (tout le serveur)
       │                    │                 │
   realm PAM         ensemble de          /, /nodes/server198,
 (mot de passe       privilèges           /vms/175, /storage/…
  de Linux)          (VM.*, Sys.*…)
```

- **Realm `pam`** : Proxmox ne stocke pas mon mot de passe, il demande à **Linux** de le vérifier. C'est pourquoi le compte doit d'abord **exister sous Linux** (`adduser`), puis être **déclaré** dans Proxmox (`pveum user add`).
- **ACL** (*Access Control List*) : une règle « tel utilisateur a tel rôle sur tel chemin ».

---

## 1️⃣ Connexion au serveur en root

Depuis PowerShell sur mon poste :

```powershell
ssh root@10.7.236.198
```

<img src="images/01-ssh-root-empreinte.png" alt="Empreinte ED25519 de server198 : SHA256:ZbHiD8aX..." width="640">

À la première connexion, SSH affiche l'**empreinte** de la clé du serveur : `SHA256:ZbHiD8aXxVpnmRdg1tcUMaPXJRxKo8LuBJMhNhVQ+Wk`. Je réponds `yes` : elle est enregistrée dans mon `known_hosts`, et SSH m'avertira si elle change un jour (signe possible d'une attaque *man-in-the-middle*).

<img src="images/03-connexion-root-server198.png" alt="root@server198, pveversion : pve-manager/9.2.2" width="640">

```bash
hostname ; pveversion
```

| Commande | Résultat | Signification |
|---|---|---|
| `hostname` | `server198` | Je suis sur le bon serveur (groupe 2) |
| `pveversion` | `pve-manager/9.2.2` (noyau `7.0.2-6-pve`) | Proxmox VE 9.2.2 |

---

## 2️⃣ Créer mon compte Linux

```bash
adduser B300154023
id B300154023
ls -ld /home/B300154023
```

<img src="images/04-adduser.png" alt="adduser B300154023, id, ls -ld /home/B300154023" width="640">

| Étape d'`adduser` | Ce que j'ai fait |
|---|---|
| `New password` / `Retype` | Un mot de passe **personnel**, différent de celui de root |
| `Full Name` | `Ngouontche Silaje Michel Stive` |
| `Room Number`, `Work Phone`, `Home Phone`, `Other` | Laissés vides : informations de contact facultatives (champ *GECOS* de `/etc/passwd`) |

✅ Résultat :
- `uid=1005(B300154023) gid=1005(B300154023) groups=1005(B300154023),100(users)` : `adduser` a créé l'utilisateur **et** son groupe personnel ;
- `/home/B300154023` en `drwx------` : mon dossier personnel n'est lisible que par moi.

> 💡 `adduser` (Debian) est la version « conviviale » de `useradd` : elle crée en plus le dossier `/home`, copie les fichiers de `/etc/skel` et demande le mot de passe.

---

## 3️⃣ Déclarer le compte dans Proxmox

```bash
pveum user add B300154023@pam --comment "Ngouontche Silaje Michel Stive - 300154023"
pveum user list | grep -E "userid|B300154023"
```

| Champ affiché | Valeur | Signification |
|---|---|---|
| `userid` | `B300154023@pam` | Nom **Linux** + **@realm** |
| `comment` | `Ngouontche Silaje Michel Stive - 300154023` | Permet de savoir à qui appartient le compte |
| `enable` | `1` | Compte actif |
| `expire` | `0` | Pas de date d'expiration |
| `realm-type` | `pam` | Le mot de passe est vérifié par Linux |

> 💡 Le `| grep -E "userid|B300154023"` garde seulement l'en-tête et **ma** ligne, au lieu des comptes de toute la classe.

---

## 4️⃣ Donner le rôle Administrator

```bash
pveum aclmod / -user B300154023@pam -role Administrator
pveum acl list | grep -E "path|B300154023"
```

<img src="images/05-pveum-user-acl.png" alt="pveum user add, user list, aclmod, acl list : / Administrator user B300154023@pam 1" width="900">

| Colonne | Valeur | Signification |
|---|---|---|
| `path` | `/` | La **racine** : tout le serveur (nœuds, VM, stockages…) |
| `roleid` | `Administrator` | Rôle prédéfini avec **tous** les privilèges |
| `type` | `user` | L'ACL vise un utilisateur (on pourrait aussi viser un **groupe**) |
| `ugid` | `B300154023@pam` | Mon compte |
| `propagate` | `1` | Le droit **s'hérite** sur tout ce qui est sous `/` |

> 🧠 Pour une vraie équipe, on donnerait plutôt les droits à un **groupe** (`pveum group add admins`, puis `pveum aclmod / -group admins -role Administrator`), et on ajouterait chaque personne au groupe : une seule règle à maintenir.

---

## 5️⃣ Connexion à l'interface web avec mon compte

`https://10.7.236.198:8006`, puis **Logout** de `root@pam` :

<img src="images/06-login-web-B300154023.png" alt="Proxmox VE Login : B300154023, Linux PAM" width="480">

| Champ | Valeur |
|---|---|
| User name | `B300154023` (sans `@pam`) |
| Password | **mon** mot de passe Linux |
| Realm | **Linux PAM standard authentication** ← c'est ce choix qui ajoute `@pam` |

<img src="images/07-web-B300154023-admin.png" alt="Interface Proxmox connectée en B300154023@pam, Datacenter et VM visibles" width="900">

✅ En haut à droite : **`B300154023@pam`**. J'ai accès à tout le Datacenter (nœud `server198`, VM, stockages, menu **Permissions**) : le rôle Administrator fonctionne.

On voit aussi que ma VM **175 (vm-300154023)** du laboratoire [3.VMs](../../3.VMs/300154023/README.md) tourne toujours (*uptime* de plus de 2 jours).

📌 Le journal **Tasks** en bas illustre parfaitement le §[Pourquoi](#-pourquoi-ne-pas-tout-faire-en-root-) : les actions faites avec un compte personnel (`b300151732@pam`) sont **traçables**, celles faites en `root@pam` ne le sont pas.

---

## 6️⃣ Créer ma clé SSH ed25519

Dans un **nouvel onglet** PowerShell, sur **mon poste** (pas sur le serveur). D'abord, je vérifie que je n'ai pas déjà une clé, pour ne pas l'écraser :

```powershell
dir $env:USERPROFILE\.ssh
```

<img src="images/08-pas-de-cle.png" alt="Dossier .ssh : seulement known_hosts et known_hosts.old" width="560">

Seulement `known_hosts` : la liste des **serveurs** connus (ma VM 175, server198). Ce n'est pas une clé. Je crée donc la paire :

```powershell
ssh-keygen -t ed25519 -C "B300154023@5M2D3F3"
type $env:USERPROFILE\.ssh\id_ed25519.pub
```

<img src="images/09-ssh-keygen.png" alt="ssh-keygen ed25519 : empreinte SHA256:pcpRCAIdP..., randomart, clé publique" width="800">

| Élément | Valeur |
|---|---|
| Type | **ed25519** (courbe elliptique : clé courte, rapide et très sûre) |
| Commentaire (`-C`) | `B300154023@5M2D3F3` : *qui* (mon compte) `@` *quelle machine* (mon poste) |
| Clé **privée** 🔒 | `C:\Users\300154023\.ssh\id_ed25519` : **ne quitte jamais mon poste** |
| Clé **publique** 🔓 | `C:\Users\300154023\.ssh\id_ed25519.pub` : peut être distribuée |
| Empreinte | `SHA256:pcpRCAIdP/ARoOmnJCUrSlefKXxkZOSS0LQcBNDi0vs` |
| Phrase de passe | Aucune (choix de laboratoire, voir ci-dessous) |

> ⚠️ **Phrase de passe** : sans elle, quiconque copie mon fichier `id_ed25519` peut se connecter à ma place. En production, on en met une, et on utilise l'agent SSH (`ssh-agent`) pour ne pas la retaper à chaque fois.

---

## 7️⃣ Déposer la clé publique sur le serveur

Sous Linux, on utiliserait `ssh-copy-id`, mais **cette commande n'existe pas sous Windows**. On fait la même chose à la main, avec un **tube** (`|`) :

```powershell
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh B300154023@10.7.236.198 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

<img src="images/10-envoi-cle-publique.png" alt="type id_ed25519.pub | ssh B300154023@10.7.236.198 ... : mot de passe demandé une dernière fois" width="640">

| Morceau | Exécuté sur | Rôle |
|---|---|---|
| `type …\id_ed25519.pub` | 💻 mon poste | Lit la clé **publique** |
| `\|` | | Envoie ce texte à la commande suivante |
| `ssh B300154023@10.7.236.198 "…"` | | Se connecte avec mon compte (**dernière fois** avec mot de passe) |
| `mkdir -p ~/.ssh` | 🖥️ serveur | Crée le dossier s'il n'existe pas |
| `chmod 700 ~/.ssh` | 🖥️ serveur | `drwx------` |
| `cat >> ~/.ssh/authorized_keys` | 🖥️ serveur | **Ajoute** la clé reçue à la fin du fichier (`>>` ajoute, `>` écraserait) |
| `chmod 600 ~/.ssh/authorized_keys` | 🖥️ serveur | `-rw-------` |
| `&&` | | Passe à la suite **seulement si** l'étape précédente a réussi |

Aucun message ensuite : sous Linux, *pas de message* veut dire *pas d'erreur*.

---

## 8️⃣ Test : connexion sans mot de passe

```powershell
ssh B300154023@10.7.236.198
```

<img src="images/11-ssh-sans-mot-de-passe.png" alt="ssh B300154023@10.7.236.198 : connecté sans ligne password" width="640">

✅ **Aucune ligne `password:`** entre la commande et l'invite `B300154023@server198:~$`.

### 🔄 Ce qui se passe pendant la connexion

```mermaid
sequenceDiagram
    participant P as 💻 Mon poste (id_ed25519)
    participant S as 🖥️ server198 (authorized_keys)
    P->>S: Je suis B300154023, voici ma clé publique
    S->>S: Cette clé est-elle dans ~/.ssh/authorized_keys ? ✅
    S->>P: Défi : signe ces données aléatoires
    P->>P: Signature avec la clé PRIVÉE (elle ne quitte jamais le poste)
    P->>S: Signature
    S->>S: Vérification avec la clé PUBLIQUE ✅
    S->>P: Connexion acceptée, sans mot de passe
```

### Vérification côté serveur

```bash
whoami ; hostname
ls -ld ~/.ssh ; ls -l ~/.ssh/authorized_keys
cat ~/.ssh/authorized_keys
```

<img src="images/12-verification-cle.png" alt="whoami B300154023, .ssh drwx------, authorized_keys -rw-------, contenu identique à la clé publique" width="800">

| Vérification | Résultat | Verdict |
|---|---|:-:|
| Utilisateur | `B300154023` | ✅ Mon compte, pas root |
| Serveur | `server198` | ✅ |
| Dossier `.ssh` | `drwx------` | ✅ 700 |
| `authorized_keys` | `-rw-------`, 101 octets | ✅ 600 |
| Contenu | `ssh-ed25519 AAAAC3…YQdN B300154023@5M2D3F3` | ✅ identique à `id_ed25519.pub` |

> 🔍 **Détail Windows/Linux** : la ligne fait 99 caractères, mais le fichier fait **101 octets**. Les 2 octets de plus sont la fin de ligne **Windows** (`CR LF`) envoyée par `type`, alors que Linux utilise seulement `LF`. OpenSSH l'accepte (le `CR` se retrouve à la fin du commentaire), comme le prouve la connexion réussie.

> 🔒 **Pourquoi 700/600 ?** Avec `StrictModes yes` (par défaut), `sshd` **ignore** un `authorized_keys` modifiable par d'autres utilisateurs, car n'importe qui pourrait y ajouter sa propre clé.

---

## 9️⃣ Vérifications finales (en root)

```bash
pveum user list | grep -E "userid|B300154023"
pveum acl list | grep -E "path|B300154023"
last -n 5 B300154023
```

<img src="images/13-verification-root.png" alt="pveum user list, pveum acl list, last B300154023" width="640">

| Commande | Résultat | Critère |
|---|---|:-:|
| `pveum user list` | `B300154023@pam │ Ngouontche Silaje Michel Stive - 300154023 │ 1 │ … │ pam` | 🥉 |
| `pveum acl list` | `/ │ Administrator │ user │ B300154023@pam │ 1` | 🥈 |
| `last B300154023` | `B3001540  pts/1  10.7.237.147  Thu Dec 10 17:13 - still logged in` | 🥇 traçabilité |

📌 **`last`** montre **qui** s'est connecté, **depuis quelle machine** (`10.7.237.147`, mon poste) et **quand**. C'est exactement l'information qui manquait pour la connexion `root` anonyme du [début](#-pourquoi-ne-pas-tout-faire-en-root-).

> 💡 Deux détails de `last` :
> - le nom affiché est **tronqué à 8 caractères** (`B3001540`). `last -w` affiche le nom complet ;
> - l'envoi de la clé ([§7](#7-déposer-la-clé-publique-sur-le-serveur)) n'apparaît pas : c'était une **commande** à distance, sans terminal (*pty*). `last` n'enregistre que les sessions interactives.

---

## 📋 Configuration finale

| Élément | Valeur |
|---|---|
| Serveur | `server198` — 10.7.236.198 — Proxmox VE 9.2.2 |
| Compte Linux | `B300154023` — uid/gid 1005 — `/home/B300154023` (700) |
| Compte Proxmox | `B300154023@pam` — actif, sans expiration |
| Droits | ACL `/` → `Administrator`, propagée |
| Clé SSH | ed25519 `SHA256:pcpRCAIdP/ARoOmnJCUrSlefKXxkZOSS0LQcBNDi0vs` (`B300154023@5M2D3F3`) |
| `authorized_keys` | `/home/B300154023/.ssh/authorized_keys` (600) |
| Empreinte du serveur | ED25519 `SHA256:ZbHiD8aXxVpnmRdg1tcUMaPXJRxKo8LuBJMhNhVQ+Wk` |

### ✅ Recommandations appliquées

| Méthode | Recommandation | Mon cas |
|---|:-:|---|
| Utiliser seulement `root@pam` | ❌ | Remplacé par `B300154023@pam` |
| Un compte par administrateur | ✅ | ✅ |
| SSH avec mot de passe | ⚠️ | Utilisé **une seule fois**, pour déposer la clé |
| SSH avec clé publique | ✅ | ✅ ed25519 |
| Partager le compte root | ❌ | `root` gardé pour les urgences |
| Utiliser les ACL Proxmox | ✅ | ✅ `/` → Administrator |

---

## 🧗 Difficultés rencontrées

| # | Problème | Cause | Solution |
|:-:|---|---|---|
| 1 | `ssh root@10.7.236.198` → **`Connection timed out`** | Mon portable était sur le **Wi-Fi du collège** (`10.7.143.x`), un réseau séparé du labo (`10.7.236.0/23`) | Se brancher sur le **réseau du labo** (`ipconfig` → `10.7.237.147`) |
| 2 | **`Permission denied, please try again`** en root | Le mot de passe affiché `Boreal@2️⃣02️⃣6` contient des **émojis** décoratifs. Il faut taper de vrais chiffres, et `@` = **AltGr + 2** sur un clavier français canadien | Taper `Boreal@2026` correctement |
| 3 | `Connection closed by … port 22` | Mot de passe tapé trop tard : `LoginGraceTime` (120 s) | Taper le mot de passe sans attendre |
| 4 | `ssh-copy-id` n'existe pas sous Windows | Commande propre à Linux/macOS | `type … .pub \| ssh … "cat >> ~/.ssh/authorized_keys"` |
| 5 | `authorized_keys` fait 101 octets au lieu de 99 | Fin de ligne Windows `CR LF` | Sans conséquence ; on pourrait la retirer avec `sed -i 's/\r$//' ~/.ssh/authorized_keys` |

<img src="images/14-wifi-timeout.png" alt="ipconfig 10.7.143.146 (Wi-Fi), Test-NetConnection 10.7.236.198 port 8006 : failed" width="640">

*Difficulté 1 : sur le Wi-Fi (`10.7.143.146`), `Test-NetConnection` échoue sur les ports 8006 et 22.*

<img src="images/02-root-permission-denied.png" alt="Permission denied, please try again" width="640">

*Difficulté 2 : `Permission denied` (mauvais mot de passe), à ne pas confondre avec `Connection closed` (délai dépassé).*

> 🧠 **Diagnostiquer un échec SSH** : `Connection timed out` = problème **réseau** (on n'atteint pas le serveur) · `Connection refused` = le serveur répond mais SSH n'écoute pas · `Permission denied` = on atteint SSH mais l'**authentification** échoue · `Connection closed` = le serveur a coupé (délai, trop d'essais).

---

## 📚 Ce que j'ai appris

- Pourquoi un compte `root` **partagé** est dangereux : pas de traçabilité, pas de révocation individuelle
- La différence entre le **compte Linux** (`adduser`) et le **compte Proxmox** (`pveum user add …@pam`), et le rôle du **realm PAM**
- Les **ACL** Proxmox : utilisateur/groupe + **rôle** + **chemin**, et l'héritage (`propagate`)
- Créer une paire de clés **ed25519** et distinguer clé **privée** / clé **publique**
- Déposer une clé sans `ssh-copy-id`, avec un tube PowerShell
- Les permissions **700/600** exigées par SSH (`StrictModes`)
- Retrouver qui s'est connecté avec **`last`**
- Diagnostiquer une connexion SSH à partir du message d'erreur

---

## 📎 Références

- [README du cours — 4.Root](../README.md)
- [Proxmox VE — User Management (`pveum`)](https://pve.proxmox.com/wiki/User_Management)
- [Proxmox VE — Administration Guide : Permission Management](https://pve.proxmox.com/pve-docs/chapter-pveum.html)
- [OpenSSH — `ssh-keygen`](https://man.openbsd.org/ssh-keygen) · [`sshd_config`](https://man.openbsd.org/sshd_config) (`StrictModes`, `LoginGraceTime`)
- [Debian — `adduser`](https://manpages.debian.org/adduser)
