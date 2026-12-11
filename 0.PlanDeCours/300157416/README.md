# 📘 Plan de cours : INF1085 Administration Linux

> **Étudiant :** 300157416 · GitHub [`lounisyounes`](https://github.com/lounisyounes) · Groupe 4 

## 📑 Table des matières
- [🐙 Mon compte GitHub](#-mon-compte-github)
- [🗂️ Ma page dans le dépôt du cours](#️-ma-page-dans-le-dépôt-du-cours)
- [🧭 Le plan de cours, en résumé](#-le-plan-de-cours-en-résumé)
- [🔗 Mon parcours : chaque étape et le devoir qui la prouve](#-mon-parcours--chaque-étape-et-le-devoir-qui-la-prouve)
- [🎯 Mes objectifs pour ce cours](#-mes-objectifs-pour-ce-cours)

## 🐙 Mon compte GitHub

![Mon profil GitHub](images/01-profil-github.png)

- Compte : **`lounisyounes`**, avec mes dépôts de programmation (Python, MySQL).
- [GitHub Education](https://education.github.com) offre aux étudiants le **Student Developer Pack** : GitHub Pro, Copilot, crédits cloud, noms de domaine… Il suffit de prouver son statut avec son adresse courriel du collège.

### Comment je travaille avec le dépôt du cours

```bash
# 1. Cloner le dépôt du cours (une seule fois)
git clone https://github.com/CollegeBoreal/INF1085-201-26A-05.git
cd INF1085-201-26A-05

# 2. Avant chaque devoir : récupérer le travail des autres
git pull

# 3. Ajouter mon dossier, enregistrer, envoyer
git add 0.PlanDeCours/300157416
git commit -m "300157416 - Plan de cours"
git push
```

> 💡 Je ne touche qu'à **mon** dossier `300157416` dans chaque devoir. Comme ça, mes envois n'entrent jamais en conflit avec ceux des autres étudiants.

## 🗂️ Ma page dans le dépôt du cours

Pour chaque devoir, la même structure :

```text
<devoir>/
└── 300157416/              ← mon dossier, nommé avec mon ID Boréal
    ├── README.md           ← ma documentation (texte + images)
    └── images/
        ├── .gitkeep        ← Git ne garde pas un dossier vide : ce fichier
        │                     vide permet de créer images/ dès le départ
        └── 01-....png      ← mes captures
```

![Mon travail dans le dépôt](images/02-mon-travail-git.png)

Une image s'ajoute dans le README avec un **chemin relatif** :

```markdown
![Description de l'image](images/01-profil-github.png)
```

## 🧭 Le plan de cours, en résumé

Le cours suit le travail réel d'un administrateur Linux, de l'installation à la mise en production :

```mermaid
flowchart LR
    A["🛠️ Installer"] --> B["💻 Administrer"]
    B --> C["👥 Gérer les comptes"]
    C --> D["🔒 Sécuriser"]
    D --> E["🤖 Automatiser"]
    E --> F["🌐 Déployer"]
    F --> G["📈 Surveiller"]
    G --> H["🚀 Produire"]
```

Il couvre **trois RAC** (résultats d'apprentissage) :

| RAC | Thème | Notions principales |
|-|-|-|
| 1️⃣ | **Installer** un système Linux | Ubuntu Server, machines virtuelles, SSH, configuration initiale, ligne de commande |
| 2️⃣ | **Administrer** les comptes et les permissions | utilisateurs, groupes, `sudo`, `chmod`, `chown`, ACL |
| 3️⃣ | **Optimiser, sécuriser et surveiller** | pare-feu, scripts Bash, tâches planifiées (cron), services réseau, journaux, dépannage |

Le cours se termine par un **projet final** : un serveur web complet, installé, sécurisé, configuré et **documenté**.

## 🔗 Mon parcours : chaque étape et le devoir qui la prouve

| Étape du cours | Mon devoir | Ce que j'y ai fait |
|-|-|-|
| 🧰 Matériel | [1.Diagnostics](../../1.Diagnostics/300157416/README.md) | Méthode pour un serveur qui ne démarre pas, et vérification complète du serveur du groupe |
| 🐧 Installation | [2.Proxmox](../../2.Proxmox/300157416/README.md) | Installation de Proxmox VE 9 : paramètres `nomodeset`/`acpi=off`, vérification des 16 CPU |
| 🖥️ Machines virtuelles | [3.VMs](../../3.VMs/300157416/README.md) | VM 106 Ubuntu 24.04 avec cloud-init, IP fixe, accès SSH par clé |
| 👥 Comptes et droits | [4.Root](../../4.Root/300157416/README.md) | Compte Linux et Proxmox personnel `B300157416@pam`, rôle Administrator, clé SSH |
| 💾 Stockage | [5.Storage](../../5.Storage/300157416/README.md) | Déplacement de ma VM vers le NVMe (LVM-Thin), libération de `local-lvm`, TRIM |
| 🚀 Projet final | [6.Projects](../../6.Projects/300157416/README.md) | Serveur web Nginx HTTPS, groupe `webdev`, UFW, fail2ban, sauvegarde et surveillance par cron |

## 🎯 Mes objectifs pour ce cours
- Être **autonome en ligne de commande** sur un serveur Linux.
- Savoir **sécuriser** un serveur dès son installation : comptes, clés SSH, pare-feu.
- **Automatiser** les tâches répétitives avec des scripts Bash.
- Prendre l'habitude de **documenter** chaque intervention clairement, avec des preuves.
