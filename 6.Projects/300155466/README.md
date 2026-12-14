# Projet final – Task Manager

## Informations personnelles

- **Étudiante :** Hana Rekhila
- **Matricule :** 300155466
- **Cours :** INF1085 – Administration Linux
- **Session :** Automne 2026

## 1. Présentation du projet

Task Manager est une application Web permettant
de gérer et d'organiser les tâches quotidiennes,
personnelles et scolaires.

## 2. Objectifs du projet

- Développer une application Web interactive.
- Ajouter, modifier et supprimer des tâches.
- Gérer les catégories et les priorités.
- Suivre la progression des tâches.
- Préparer l'application pour un déploiement Web.

## 3. Technologies utilisées

- Flutter
- Dart
- SharedPreferences
- Visual Studio Code
- Windows PowerShell
- Microsoft Edge
- Proxmox VE
- Ubuntu

## 4. Installation et exécution

Installation des dépendances :

```powershell
flutter pub get
```

Exécution de l'application :

```powershell
flutter run -d edge --web-port=8080
```

Adresse locale :

http://localhost:8080

## 5. Fonctionnalités de l'application

### 5.1. Interface d'accueil

L'interface principale permet de consulter les tâches
et leur progression.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/01-interface-accueil.png?raw=true" width="600">

### 5.2. Ajout d'une tâche

L'utilisateur peut ajouter une tâche en choisissant
son nom, sa catégorie et sa priorité.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/02-ajout-tache.png?raw=true" width="600">

### 5.3. Progression des tâches

La barre de progression calcule le pourcentage
des tâches terminées.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/03-progression.png?raw=true" width="600">

### 5.4. Application Web

Exécution de l'application dans le navigateur Microsoft Edge.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/04-application-web.png?raw=true" width="600">

### 5.5. Modification d'une tâche

L'utilisateur peut modifier le nom, la catégorie
et la priorité d'une tâche existante.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/05-modification-tache.png?raw=true" width="600">

### 5.6. Test de l'application

Vérification du fonctionnement des différentes
fonctionnalités de Task Manager.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/05-test-application.png?raw=true" width="600">

### 5.7. Filtrage des tâches

L'application permet d'afficher toutes les tâches,
les tâches en cours ou les tâches terminées.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/07-filtre-terminees.png?raw=true" width="600">

## 6. Compilation Web

J'ai compilé mon application avec la commande :

```powershell
flutter build web
```

La compilation a été réalisée avec succès.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/06-compilation-web.png?raw=true" width="600">

### 6.1. Fichiers générés

Les fichiers nécessaires au déploiement Web
sont générés dans le dossier `build/web`.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/fichiers-web.png?raw=true" width="600">

## 7. Environnement Linux

### 7.1. Machine virtuelle Proxmox

Préparation de l'environnement Ubuntu sur Proxmox VE.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/07-machine-virtuelle.png?raw=true" width="600">

### 7.2. Vérification réseau

Vérification des informations réseau pour préparer
la connexion au serveur.

<img src="https://github.com/CollegeBoreal/INF1085-201-26A-05/blob/main/6.Projects/300155466/08-adresse-ip.png?raw=true" width="600">

## 8. Résultats des tests

| Fonctionnalité | Résultat |
|---|---|
| Ajout de tâches | Réussi |
| Modification de tâches | Réussie |
| Suppression de tâches | Testée |
| Barre de progression | Fonctionnelle |
| Filtrage des tâches terminées | Fonctionnel |
| Mode clair | Fonctionnel |
| Mode sombre | Fonctionnel |
| Compilation Web | Réussie |
| Exécution locale | Réussie |
| Déploiement Ubuntu | Non finalisé |

## 9. Difficultés rencontrées

J'ai rencontré des difficultés lors de la connexion
SSH au serveur Ubuntu. J'ai donc poursuivi le
développement et les tests dans un environnement local.

## 10. Conclusion

Ce projet m'a permis de développer une application
Web interactive avec Flutter et Dart, de tester
ses fonctionnalités et de préparer les fichiers
nécessaires à son déploiement.

L'application fonctionne correctement en local.
Le déploiement sur Ubuntu reste à finaliser.
