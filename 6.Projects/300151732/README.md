# ☁️ Projet Nextcloud sur Ubuntu Server

## 👨‍💻 Étudiant

| Information | Valeur |
|------------|---------|
| Nom | Nabil |
| Cours | INF1085 |
| Machine virtuelle | ubuntu-300151732 |
| Adresse IP | 10.7.236.171 |
| Serveur Proxmox | 10.7.236.198 |
| Groupe | USE025N7B5 |

---

# 📚 Table des matières

- Introduction
- Objectifs
- Analyse des ressources
- Mise à jour du système
- Installation de l'environnement Web
- Création de la base de données
- Installation de Nextcloud
- Configuration Apache
- Configuration Nextcloud
- Validation du fonctionnement
- Difficultés rencontrées
- Conclusion

---

# 🎯 Introduction

L'objectif de ce projet était de déployer une plateforme infonuagique privée à l'aide de Nextcloud sur une machine virtuelle Ubuntu Server.

Nextcloud est une solution libre permettant le stockage, le partage et la synchronisation de fichiers. Cette plateforme offre des fonctionnalités similaires à Google Drive ou OneDrive tout en étant hébergée sur une infrastructure contrôlée par l'utilisateur.

---

# ✅ Objectifs du projet

- Installer et configurer Ubuntu Server.
- Déployer Apache.
- Installer MariaDB.
- Installer PHP.
- Déployer Nextcloud.
- Créer une base de données dédiée.
- Configurer l'accès Web.
- Vérifier le fonctionnement de la plateforme.
- Documenter l'ensemble du projet.

---

# 🔍 Analyse des ressources de la machine virtuelle

Avant le début du projet, les ressources de la machine virtuelle ont été vérifiées afin de confirmer qu'elles étaient suffisantes pour exécuter Nextcloud.

<p align="center">
  <img src="images/01-Analyse-Ressources-VM.png" width="850">
</p>

<p align="center">
  <em>Figure 1 — Analyse des ressources disponibles sur la machine virtuelle.</em>
</p>

### Résultats observés

- 2 vCPU
- 3,8 Go de RAM
- Espace disque disponible suffisant
- Connectivité réseau fonctionnelle

---

# 🔄 Mise à jour du système

Une mise à jour complète du système Ubuntu a été réalisée avant l'installation des différents services.

<p align="center">
  <img src="images/02-MiseAJour-Systeme.png" width="850">
</p>

<p align="center">
  <em>Figure 2 — Mise à jour et validation du système Ubuntu.</em>
</p>

Cette étape a permis d'obtenir les dernières corrections de sécurité et les versions les plus récentes des paquets.

---

# 🌐 Installation de l'environnement Web

Les composants nécessaires au déploiement de Nextcloud ont été installés.

### Composants installés

- Apache2
- MariaDB Server
- PHP
- Modules PHP requis

<p align="center">
  <img src="images/03-Installation-Environnement-Web.png" width="850">
</p>

<p align="center">
  <em>Figure 3 — Installation des services Apache, MariaDB et PHP.</em>
</p>

---

# 🗄️ Création de la base de données

Une base de données dédiée a été créée pour l'application Nextcloud.

| Paramètre | Valeur |
|------------|---------|
| Base de données | nextcloud |
| Utilisateur | nextclouduser |

<p align="center">
  <img src="images/04-Creation-Base-De-Donnees.png" width="850">
</p>

<p align="center">
  <em>Figure 4 — Création de la base de données et de l'utilisateur Nextcloud.</em>
</p>

---

# ☁️ Installation de Nextcloud

Le paquet officiel Nextcloud a été téléchargé puis extrait dans le répertoire Web du serveur.

```text
/var/www/nextcloud
```

Les permissions appropriées ont ensuite été appliquées.

<p align="center">
  <img src="images/05-Installation-Nextcloud.png" width="850">
</p>

<p align="center">
  <em>Figure 5 — Déploiement des fichiers Nextcloud sur le serveur.</em>
</p>

---

# ⚙️ Configuration d'Apache

Un hôte virtuel Apache a été créé afin de publier l'application Nextcloud.

La validation a été effectuée avec :

```bash
sudo apache2ctl configtest
```

Résultat :

```text
Syntax OK
```

<p align="center">
  <img src="images/06-Configuration-Apache-Nextcloud.png" width="850">
</p>

<p align="center">
  <em>Figure 6 — Validation de la configuration Apache.</em>
</p>

---

# 🚀 Déploiement de l'application

L'application est devenue accessible via un navigateur Web.

Adresse utilisée :

```text
http://10.7.236.171
```

<p align="center">
  <img src="images/07-Assistant-Installation-Nextcloud.png" width="900">
</p>

<p align="center">
  <em>Figure 7 — Assistant Web d'installation de Nextcloud.</em>
</p>

---

# 🔧 Configuration de Nextcloud

Cette étape consiste à créer le compte administrateur ainsi qu'à relier Nextcloud à la base de données MariaDB.

| Paramètre | Valeur |
|------------|---------|
| Type | MariaDB |
| Utilisateur | nextclouduser |
| Base | nextcloud |
| Hôte | localhost |

<p align="center">
  <img src="images/08-Configuration-Nextcloud.png" width="900">
</p>

<p align="center">
  <em>Figure 8 — Configuration du compte administrateur et de la base de données.</em>
</p>

---

# ✅ Installation terminée

L'installation a été complétée avec succès.

Les applications recommandées de Nextcloud sont maintenant disponibles.

<p align="center">
  <img src="images/09-Installation-Nextcloud-Reussie.png" width="900">
</p>

<p align="center">
  <em>Figure 9 — Finalisation de l'installation de Nextcloud.</em>
</p>

---

# 📊 Tableau de bord Nextcloud

Connexion à l'interface d'administration.

Cette étape confirme :

- Apache fonctionnel
- MariaDB fonctionnel
- PHP opérationnel
- Nextcloud pleinement déployé

<p align="center">
  <img src="images/10-Tableau-De-Bord-Nextcloud.png" width="900">
</p>

<p align="center">
  <em>Figure 10 — Tableau de bord principal de Nextcloud.</em>
</p>

---

# 📤 Validation fonctionnelle

Pour valider le fonctionnement complet de la plateforme, un fichier de test a été créé puis téléversé.

Contenu du fichier :

```text
Projet Nextcloud
Nabil
INF1085
Validation du téléversement de fichier
```

<p align="center">
  <img src="images/11-Televersement-Fichier-Test.png" width="900">
</p>

<p align="center">
  <em>Figure 11 — Téléversement et consultation d'un fichier de test.</em>
</p>

Le fichier a été stocké avec succès dans Nextcloud.

---

# ⚠️ Difficultés rencontrées

Plusieurs problèmes ont été rencontrés et résolus :

- Correction de l'adresse IP de la machine virtuelle.
- Réparation de l'accès SSH.
- Déblocage du gestionnaire de paquets Ubuntu.
- Configuration du clavier canadien-français.
- Validation des services Apache et MariaDB.
- Configuration initiale de Nextcloud.

Ces interventions ont permis de mener le projet à terme.

---

# 🏁 Conclusion

Le projet a permis de déployer avec succès une plateforme Nextcloud entièrement fonctionnelle sur Ubuntu Server.

## Résultats obtenus

✅ Apache opérationnel

✅ MariaDB opérationnel

✅ PHP configuré

✅ Nextcloud installé

✅ Tableau de bord accessible

✅ Téléversement validé

✅ Infrastructure fonctionnelle

Ce projet a permis de mettre en pratique l'administration Linux, la configuration de services Web et le déploiement d'une application infonuagique moderne dans un environnement virtualisé.