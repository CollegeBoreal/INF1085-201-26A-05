# 🔐 4.Root : mon compte administrateur Proxmox personnel

> Un compte par administrateur, une clé SSH par personne, et `root` réservé aux urgences.

## 📑 Sommaire
- [🎯 Objectif](#-objectif)
- [❌ Pourquoi ne pas partager root@pam](#-pourquoi-ne-pas-partager-rootpam)
- [🧭 Le modèle de droits Proxmox](#-le-modèle-de-droits-proxmox)
- [🛠️ Réalisation pas à pas](#️-réalisation-pas-à-pas)
- [🧪 Vérifications](#-vérifications)
- [🚨 Quand utiliser root quand même ?](#-quand-utiliser-root-quand-même-)
- [🧗 Problèmes rencontrés](#-problèmes-rencontrés)
- [📚 Ce que j'ai appris](#-ce-que-jai-appris)

## 🎯 Objectif 

Sur le Proxmox de mon groupe (groupe 4, `10.7.236.200`, `server56`), remplacer l'usage du compte partagé `root@pam` par **mon propre compte administrateur** `B300157416@pam`, accessible :
- par l'interface web (`https://10.7.236.200:8006`, realm *Linux PAM*) une fois mon mot de passe défini avec `passwd` ;
- en SSH **par clé publique**, sans mot de passe.

## ❌ Pourquoi ne pas partager root@pam

| Problème avec un `root` partagé | Ce que change un compte personnel |
|-|-|
| Impossible de savoir **qui** a fait une modification | Chaque action est enregistrée avec mon nom (journal des tâches Proxmox, `journalctl`) |
| Le mot de passe est connu de tout le monde | Chacun a son propre mot de passe et sa propre clé |
| Si quelqu'un part, il faut changer le mot de passe de tous | On désactive **un** compte (`pveum user modify ... --enable 0`) |
| Une erreur de `root` peut tout casser | Les droits peuvent être limités par rôle et par chemin (ACL) |

## 🧭 Le modèle de droits Proxmox

Dans Proxmox, une permission est une **ACL** qui associe trois éléments :

```text
  QUI ?               QUOI ?                OÙ ?
utilisateur   +   rôle (privilèges)  +   chemin
B300157416@pam    Administrator          /   (tout le datacenter, propagé)
```

- **Realm `pam`** : le compte est un vrai utilisateur **Linux** du serveur, et Linux vérifie le mot de passe. Il faut donc créer l'utilisateur Linux **avant** de le déclarer dans Proxmox.
- **Realm `pve`** (l'autre option) : le compte existe seulement dans Proxmox, sans accès SSH au système.
- **Rôle `Administrator`** : contient tous les privilèges (`VM.*`, `Datastore.*`, `Sys.*`…).
- **Chemin `/`** avec `propagate=1` : le droit s'applique à tout (nœuds, VM, stockages).

## 🛠️ Réalisation pas à pas

Toutes les commandes ont été exécutées en `root` sur `server56`. Les captures montrent la sortie réelle.

### 👤 1. Créer l'utilisateur Linux

```bash
adduser --disabled-password --comment "Younes Lounis" B300157416
id B300157416
```

`--disabled-password` crée le compte **sans** mot de passe. Le mot de passe se définit ensuite de façon interactive avec `passwd B300157416` : il n'apparaît ainsi jamais dans une commande ni dans l'historique.

![Création de l'utilisateur Linux](images/01-adduser.png)

Résultat : `uid=1010(B300157416) gid=1010(B300157416) groups=1010(B300157416),100(users)`

### 🖥️ 2. Déclarer l'utilisateur dans Proxmox

```bash
pveum user add B300157416@pam --email younes.lounis@monboreal.ca --comment "Compte admin personnel"
pveum user list
```

![Liste des utilisateurs Proxmox](images/02-pveum-user.png)

### 🔑 3. Lui donner le rôle Administrator

```bash
pveum aclmod / -user B300157416@pam -role Administrator
pveum acl list
```

![ACL Administrator sur /](images/03-pveum-acl.png)

La ligne `/  Administrator  user  B300157416@pam  1` confirme l'ACL.

### 🔐 4. Connexion SSH par clé

J'ai déposé la **clé publique** de mon PC (`ma_cle.pub`, ed25519) dans le compte :

```bash
install -d -m 700 -o B300157416 -g B300157416 /home/B300157416/.ssh
echo 'ssh-ed25519 AAAA...Xyq9 younes.lounis@monboreal.ca' > /home/B300157416/.ssh/authorized_keys
chown B300157416:B300157416 /home/B300157416/.ssh/authorized_keys
chmod 600 /home/B300157416/.ssh/authorized_keys
```

> Dans la capture, `set -x` affiche la commande `echo` mais pas la redirection `> authorized_keys` : c'est normal, Bash n'affiche pas les redirections.

![Clé publique installée](images/04-cle-ssh.png)

#### 🔄 Comment fonctionne la connexion par clé ?
1. Le serveur connaît ma **clé publique** (dans `authorized_keys`).
2. À la connexion, il m'envoie un défi aléatoire.
3. Mon PC le **signe** avec ma **clé privée** (`ma_cle.pk`), qui ne quitte jamais mon PC.
4. Le serveur vérifie la signature avec la clé publique. Si elle est valide, j'entre sans mot de passe.

Même si quelqu'un vole la clé publique, il ne peut rien en faire. Et aucun mot de passe ne circule sur le réseau.

### 🧪 5. Test : connexion depuis mon PC, sans mot de passe

```powershell
ssh -i ~/.ssh/ma_cle.pk B300157416@10.7.236.200
```

![Connexion SSH par clé](images/05-ssh-sans-mot-de-passe.png)

Aucun mot de passe n'est demandé. `whoami` répond `B300157416`, et on est bien sur `server56`.

### 🔎 6. Mot de passe et permissions effectives

Le mot de passe, qui sert à l'interface web (realm *Linux PAM*), a été choisi de façon interactive avec `passwd B300157416`. `passwd -S` confirme qu'il est défini : `P` = *password set*, alors que le compte était `L` (*locked*) juste après sa création.

Pour vérifier ce que mon compte peut **réellement** faire dans Proxmox, interface web comprise, j'ai demandé ses **permissions effectives** sur ma VM :

```bash
passwd -S B300157416
pveum user permissions B300157416@pam --path /vms/106
```

![Permissions effectives de B300157416@pam sur la VM 106](images/07-permissions-effectives.png)

Grâce à l'ACL `Administrator` sur `/` (propagée), `B300157416@pam` hérite de **48 privilèges** sur `/vms/106` : créer, configurer, démarrer et arrêter (`VM.PowerMgmt`), ouvrir la console, migrer, sauvegarder, faire des snapshots… Le `(*)` signifie que le privilège est **propageable** vers les objets enfants.

> La connexion à l'interface web avec ce compte (`https://10.7.236.200:8006`, utilisateur `B300157416`, realm *Linux PAM*) pourra être montrée en classe.

## 🧪 Vérifications

| Vérification | Commande | Résultat |
|-|-|-|
| Utilisateur Linux | `id B300157416` | uid 1010 ✅ |
| Utilisateur Proxmox | `pveum user list` | `B300157416@pam`, enable = 1 ✅ |
| Droits | `pveum acl list` | `/ Administrator B300157416@pam 1` ✅ |
| Rôles disponibles | `pveum role list` | `Administrator`, `PVEAdmin`, `PVEVMUser`… ✅ |
| SSH par clé | `ssh B300157416@10.7.236.200` | connexion sans mot de passe ✅ |
| Mot de passe | `passwd -S B300157416` | `P` (défini) ✅ |
| Permissions effectives | `pveum user permissions B300157416@pam --path /vms/106` | 48 privilèges, dont `VM.*` ✅ |

![Rôles Proxmox](images/06-pveum-roles.png)

**Choisir le bon rôle :** `Administrator` donne tout. Pour un stagiaire, `PVEVMUser` sur `/vms/106` suffirait (utiliser une VM sans pouvoir la supprimer) : c'est le principe du **moindre privilège**.

## 🚨 Quand utiliser root quand même ?

`root@pam` est conservé, mais **seulement** pour :
- 🔧 le dépannage quand les autres comptes ne fonctionnent plus ;
- 🔄 la réinitialisation de mots de passe ;
- 🛠️ la maintenance d'urgence (mises à jour du système, réseau) ;
- 🚑 la récupération du système.

> ⚠️ Limite à connaître : avec le realm `pam`, l'ACL `Administrator` donne tous les droits dans **Proxmox** (interface web et API), mais **pas** les droits root sous Linux. En SSH, `B300157416` est un utilisateur normal : des commandes comme `qm` ou `pveum` demandent toujours `root`.

| Méthode | Recommandation |
|-|-|
| Utiliser seulement `root@pam` | ❌ |
| Un compte par administrateur | ✅ |
| SSH avec mot de passe | ⚠️ |
| SSH avec clé publique | ✅ |
| Partager le compte root | ❌ |
| Utiliser les ACL Proxmox | ✅ |

## 🧗 Problèmes rencontrés

| Problème | Solution |
|-|-|
| `pveum user list --columns ...` : `Unknown option: columns` | Cette version de `pveum` n'a pas l'option `--columns` : j'ai utilisé `--noborder` et `cut` pour un affichage lisible |
| Le compte `pam` doit exister sous Linux avant `pveum user add` | J'ai créé l'utilisateur Linux en premier (étape 1) |

## 📚 Ce que j'ai appris
- La différence entre les realms **`pam`** (utilisateur Linux) et **`pve`** (utilisateur Proxmox seulement).
- Une **ACL** Proxmox associe trois choses : un utilisateur (ou groupe), un **rôle** et un **chemin**.
- Pourquoi un compte nominatif rend les actions **traçables**, et pourquoi `root` doit rester réservé aux urgences.
- Comment fonctionne l'authentification par **clé publique**, et pourquoi elle est plus sûre qu'un mot de passe.
- Le principe du **moindre privilège** : donner seulement les droits nécessaires.
