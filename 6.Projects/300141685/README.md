# 🌍 6.Projects — AfriGuide : serveur web Nginx sur ma VM Ubuntu

![Proxmox](https://img.shields.io/badge/Proxmox_VE-9.2.2-E57000?logo=proxmox&logoColor=white)
![Ubuntu](https://img.shields.io/badge/Ubuntu_Server-24.04.5_LTS-E95420?logo=ubuntu&logoColor=white)
![Nginx](https://img.shields.io/badge/Nginx-1.24-009639?logo=nginx&logoColor=white)
![UFW](https://img.shields.io/badge/Pare--feu-UFW-blue)

| | |
|---|---|
| 👤 **Étudiant** | Souleymane Barry |
| 🆔 **Numéro** | 300141685 |
| 📚 **Cours** | INF1085 — Collège Boréal |
| 🗄️ **Serveur** | server197 (`10.7.236.197`) |
| 💻 **VM** | 126 — B300141685 (Ubuntu Server 24.04.5) |
| 🌐 **Site** | **http://10.7.237.148** |

---

## 📝 Résumé du projet

Sur ma VM Ubuntu (Proxmox), j'ai installé le serveur web **Nginx**, puis j'y ai publié **AfriGuide**, un site qui présente les **54 pays d'Afrique** (drapeau, capitale, population, langues, monnaie).

Le site lit ses données dans une **API JSON** (`/api/pays-afrique.json`), elle aussi **servie par Nginx**. On peut **rechercher** un pays ou une capitale, et **filtrer par région**.

J'ai aussi sécurisé la VM avec le pare-feu **UFW** : seuls **SSH (22)** et **HTTP (80)** sont autorisés.

> 💡 C'est la version web de mon application mobile AfriGuide (cours INF1083), qui utilise la même API.

```
 PC (Chrome) ──HTTP:80──►  ┌──────────── VM 126 (Ubuntu) ─────────────┐
                           │  UFW : 22 + 80 autorisés                  │
 PC (PowerShell) ─SSH:22─► │  Nginx ──► /var/www/html/index.html       │
                           │        └─► /var/www/html/api/*.json       │
                           └───────────────────────────────────────────┘
```

---

## 🛠️ Étapes

### 1. Installer Nginx

```bash
ssh souleymane@10.7.237.148
sudo apt update && sudo apt install -y nginx
systemctl status nginx --no-pager
```

Nginx est **active (running)** et **enabled** : il redémarre tout seul avec la VM.

<img src="images/01-nginx-running.png" width="750">

### 2. Envoyer le site sur la VM (scp)

Depuis mon PC (PowerShell), j'ai copié le dossier du site avec **scp** (copie sécurisée par SSH) :

```powershell
scp -r "$HOME\Downloads\siteafri\site" souleymane@10.7.237.148:~/
```

<img src="images/02-scp-site.png" width="750">

### 3. Publier le site et activer le pare-feu

```bash
sudo cp -r ~/site/* /var/www/html/
sudo rm -f /var/www/html/index.nginx-debian.html
sudo ufw allow OpenSSH          # SSH autorisé AVANT d'activer le pare-feu
sudo ufw allow 'Nginx HTTP'     # port 80
sudo ufw --force enable
sudo ufw status
```

> ⚠️ J'ai autorisé **OpenSSH avant** d'activer UFW, sinon le pare-feu m'aurait coupé ma propre connexion SSH.

<img src="images/03-ufw.png" width="750">

---

## 🐞 Problème rencontré : l'API ne se chargeait pas

La page s'affichait, mais avec le message **« ❌ Impossible de charger l'API »** :

<img src="images/04-erreur-api.png" width="750">

**Diagnostic :**

```bash
ls -lR /var/www/html
curl -sI http://localhost/api/pays-afrique.json | head -1
```

```
drwx------ 2 root root 4096 Dec 10 22:15 api
ls: cannot open directory '/var/www/html/api': Permission denied
HTTP/1.1 404 Not Found
```

<img src="images/05-permissions-404.png" width="750">

**Cause :** le dossier `api` avait les permissions **`700`** (`drwx------`) : seul `root` pouvait l'ouvrir. Or **Nginx tourne avec l'utilisateur `www-data`**. Il ne pouvait donc pas lire le fichier, et il répondait **404**.

**Solution :**

```bash
sudo chmod 755 /var/www/html/api                    # dossier : lisible et traversable par tous
sudo chmod 644 /var/www/html/api/pays-afrique.json  # fichier : lisible par tous
curl -sI http://localhost/api/pays-afrique.json | head -1
# HTTP/1.1 200 OK
```

| Permission | Signification | Pour qui |
|---|---|---|
| `755` (dossier) | `rwxr-xr-x` | root modifie ; tout le monde peut **entrer** et **lister** |
| `644` (fichier) | `rw-r--r--` | root modifie ; tout le monde peut **lire** |

---

## ✅ Résultat

| Accueil : 54 pays chargés depuis l'API | Recherche « Guinée » | Recherche « mada » |
|:---:|:---:|:---:|
| <img src="images/06-site-accueil.png" width="300"> | <img src="images/07-recherche-guinee.png" width="300"> | <img src="images/08-recherche-madagascar.png" width="300"> |

- **54 pays affichés sur 54** : l'API est bien servie par Nginx.
- La **recherche** et le **filtre par région** fonctionnent (JavaScript côté navigateur).

---

## 📁 Fichiers du projet

```
6.Projects/300141685/
├── README.md
├── images/                  # captures
└── site/                    # copié dans /var/www/html sur la VM
    ├── index.html           # page AfriGuide (HTML + CSS + JavaScript)
    └── api/
        └── pays-afrique.json  # API : 54 pays d'Afrique
```

Exemple d'entrée de l'API :

```json
{ "code": "GIN", "code2": "gn", "nom": "Guinée", "capitale": "Conakry",
  "population": 14800000, "sousRegion": "Afrique de l'Ouest",
  "langues": ["Français"], "monnaies": ["Franc guinéen (FG)"] }
```

---

## ✔️ Vérifications

- [x] Nginx installé, **active (running)** et **enabled** au démarrage
- [x] Site publié dans `/var/www/html` (copie par `scp`)
- [x] API JSON servie par Nginx (`HTTP/1.1 200 OK`)
- [x] Pare-feu UFW actif : seulement **SSH** et **HTTP**
- [x] Problème de permissions (`700` → `755` / `644`) diagnostiqué et corrigé
- [x] Site accessible depuis mon PC : **http://10.7.237.148**
