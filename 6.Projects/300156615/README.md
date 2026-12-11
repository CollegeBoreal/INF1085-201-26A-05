<h1 align="center">⚽ walidkoraa</h1>
<h3 align="center">Site de résultats de football : automatisé, sécurisé et supervisé</h3>

<p align="center">
<img src="https://img.shields.io/badge/INF1085-Administration%20Linux-2563eb?style=for-the-badge" alt="Cours">
<img src="https://img.shields.io/badge/Kali-Linux-557C94?style=for-the-badge" alt="Kali">
<img src="https://img.shields.io/badge/Nginx-HTTPS-009639?style=for-the-badge" alt="Nginx">
<img src="https://img.shields.io/badge/Python-3-3776AB?style=for-the-badge" alt="Python">
<img src="https://img.shields.io/badge/UFW-actif-E57000?style=for-the-badge" alt="UFW">
<img src="https://img.shields.io/badge/Fail2ban-actif-dc2626?style=for-the-badge" alt="Fail2ban">
<img src="https://img.shields.io/badge/Etudiant-300156615-7c3aed?style=for-the-badge" alt="Etudiant">
</p>

<p align="center"><b>VM 10.7.236.184</b> · Données football-data.org · HTTPS</p>

---

## 🎯 Objectif

Publier sur ma VM un site de résultats de football alimenté par une **API réelle**, le mettre à jour **automatiquement**, le **sécuriser** et le **superviser**.

## 🏗️ Architecture

```mermaid
flowchart LR
    api[API football-data.org] -->|15 min| fetch[fetch.py]
    fetch --> data[matchs.csv et standings.json]
    data -->|1 min| maj[maj.py]
    maj --> nginx[Nginx HTTPS]
    nginx --> user[Visiteur]
    maj --> statut[statut.html]
    nginx --> visites[visites.html]
    secu[UFW + Fail2ban + SSH durci] --> nginx
    classDef bleu fill:#2563eb,color:#fff,stroke:#1e40af
    classDef vert fill:#16a34a,color:#fff,stroke:#166534
    classDef rouge fill:#dc2626,color:#fff,stroke:#991b1b
    classDef orange fill:#E57000,color:#fff,stroke:#9a3412
    class api,fetch,maj bleu
    class nginx,user vert
    class secu rouge
    class statut,visites orange
```

## 🖼️ Le site

<p align="center"><img src="images/web3.png" width="92%"><br><em>Page d'accueil, avec le match Arsenal – Real Madrid ouvert</em></p>

| 🎛️ Fonction | ✅ Ce que montre la capture |
|---|---|
| 🛡️ Identité | Logo et nom dans l'en-tête, onglets **Scores** et **Favoris**, thème clair/sombre |
| 🔍 Recherche et filtres | Barre de recherche, boutons **LIVE · Tous · Terminés · À venir** avec compteurs |
| 📅 Navigation par date | Flèches ‹ › (ouverture sur le jour le plus proche qui contient des matchs) |
| 🏆 Compétitions | Matchs groupés (UEFA Champions League), écussons fournis par l'API |
| 📋 Détail d'un match | Score, date et heure, 📍 stade avec lien carte, 🎙️ arbitre, onglets **Statistiques · Événements · Classement · Forme & H2H** |

## 🩺 Supervision

<p align="center"><img src="images/web2.png" width="92%"><br><em>Page /statut.html</em></p>

Une page de contrôle générée **chaque minute** affiche l'état de la page, des données de l'API, de Nginx, de cron, de Fail2ban, de SSH, des sauvegardes, du disque (35 %), de la mémoire (11 %) et du CPU.

> [!WARNING]
> Sur la capture, la tuile **« Données API »** est **rouge** : la dernière récupération datait de **21 h**. La supervision a donc bien détecté que la récupération planifiée n'avait pas tourné.

## 📊 Visites

<p align="center"><img src="images/web1.png" width="92%"><br><em>Tableau de bord GoAccess (/visites.html)</em></p>

Rapport généré par **GoAccess** à partir des journaux Nginx (adresses IP anonymisées), mis à jour par cron toutes les 10 minutes.

> [!NOTE]
> Au moment de la capture, GoAccess n'avait encore analysé **aucune requête** (compteurs à 0).

## 🔐 Sécurité

| 🛡️ Mesure | 🔧 Détail |
|---|---|
| 🔒 **HTTPS** | Certificat auto-signé (`openssl`), redirection `301` de HTTP vers HTTPS |
| 🧱 **Pare-feu UFW** | `deny incoming` ; ports **22, 80, 443** autorisés *avant* l'activation |
| 🚫 **Fail2ban** | 3 essais SSH, bannissement de 10 minutes |
| 🔑 **SSH durci** | `PermitRootLogin no` · `MaxAuthTries 3` · `X11Forwarding no` · `LoginGraceTime 30` |
| 📈 **Audit Lynis** | Hardening index **66** avant et après le durcissement SSH |
| 🗝️ **Clé d'API** | Stockée uniquement sur la VM (droits `600`), exclue des sauvegardes |

```diff
- Avant : SSH par défaut (root autorisé, 6 essais, X11 actif)
+ Après : PermitRootLogin no, MaxAuthTries 3, X11Forwarding no
```

> [!TIP]
> Le score Lynis n'a pas bougé : quatre réglages SSH pèsent peu dans l'indice. J'ai refusé les suggestions risquées (mot de passe GRUB, âge des mots de passe) et appliqué les simples.

## ⚙️ Automatisation

| ⏱️ Tâche | 🔁 Fréquence |
|---|---|
| Génération de la page (`maj.py`) | Toutes les minutes |
| Récupération des données (`fetch.py`, avec `flock`) | Toutes les 15 minutes |
| Sauvegarde du dossier (archive datée, 7 jours conservés) | Toutes les heures |
| Page de statut | Toutes les minutes |

## ⚠️ Limites connues

| ⚠️ Limite | 💬 Explication |
|---|---|
| 📉 **Statistiques simulées** | L'API gratuite ne fournit ni possession, ni tirs, ni corners. Ils sont générés de façon cohérente avec le score et signalés par un avertissement sur le site |
| 📺 **Diffusion télé** | Non fournie par l'API : affichée « non renseignée » |
| ⏳ **Scores différés** | Limite de l'offre gratuite de football-data.org |
| 🕐 **Données anciennes** | Récupération non exécutée depuis 21 h au moment des captures (tuile rouge) |

## 🧩 Problèmes rencontrés

```diff
- Long collage bloqué dans le terminal (heredoc>)
+ Fichiers préparés dans le Bloc-notes, envoyés avec scp

- sudo impossible via ssh en une ligne
+ Option -t pour obtenir un terminal

- Ligne cron collée à un commentaire (ignorée)
+ Ligne remise sur sa propre ligne, sans #

- fail2ban-client : "Failed to access socket"
+ Lancé moins d'une seconde après le redémarrage : attendre quelques secondes

- Aucun match affiché le jour même
+ Navigation par date et ouverture sur le jour le plus proche avec des matchs
```

## 🏁 Conclusion

J'ai construit un site complet : service web (**Nginx en HTTPS**), données réelles par **API**, **automatisation** (Python et cron), **sécurité** (UFW, Fail2ban, SSH durci) et **supervision** (page de statut et GoAccess). J'ai appris à protéger une clé d'API, à respecter les limites d'un service gratuit et à **signaler clairement** les données simulées plutôt que de les faire passer pour réelles.

<p align="center"><em>Données : football-data.org · Écussons fournis par l'API, utilisés pour ce projet de cours</em></p>