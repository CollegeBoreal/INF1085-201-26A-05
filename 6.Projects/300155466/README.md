# Projet final – Task Manager

## Informations personnelles

- Étudiante : Hana Rekhila
- Matricule : 300155466
- Cours : INF1085 – Administration Linux
- Session : Automne 2026

## 1. Présentation du projet

Task Manager est une application Web permettant
de gérer et d'organiser les tâches quotidiennes,
personnelles et scolaires.

## 2. Objectif du projet

Développer une application Web interactive
avec Flutter et Dart, permettant de gérer
les tâches et de suivre leur progression.

## 3. Technologies utilisées

- Flutter
- Dart
- SharedPreferences
- Visual Studio Code
- Windows PowerShell
- Microsoft Edge

## 4. Installation et configuration

Installation des dépendances :

```powershell
flutter pub get
```

Installation du package de sauvegarde :

```powershell
flutter pub add shared_preferences
```

## 5. Exécution de l'application

```powershell
flutter run -d edge --web-port=8080
```

Adresse locale : http://localhost:8080

## 6. Interface principale

L'application possède une interface simple
avec un tableau de progression.

![Accueil](images/01-interface-accueil.png)

## 7. Ajout des tâches

L'utilisateur peut ajouter une tâche,
choisir une catégorie et définir sa priorité.

![Ajout](images/02-ajout-tache.png)

## 8. Gestion de la progression

La progression est calculée automatiquement
selon le nombre de tâches terminées.

![Progression](images/03-progression.png)

## 9. Mode sombre

L'utilisateur peut changer le thème
de l'application.

![Mode sombre](images/04-mode-sombre.png)

## 10. Modification des tâches

L'utilisateur peut modifier le nom,
la catégorie et la priorité d'une tâche.

![Modification](images/05-modification-tache.png)

## 11. Sauvegarde automatique

Les tâches sont enregistrées localement
avec SharedPreferences et restent disponibles
après l'actualisation du navigateur.

![Sauvegarde](images/06-sauvegarde-automatique.png)

## 12. Filtrage des tâches

L'application propose trois filtres :

- Toutes
- En cours
- Terminées

![Filtrage](images/07-filtre-terminees.png)

## 13. Compilation Web

```powershell
flutter build web
```

La compilation a été réalisée avec succès.
Les fichiers générés se trouvent dans build/web.

![Compilation](images/08-compilation-finale.png)

## 14. Tests et vérification

| Fonctionnalité | Résultat |
|---|---|
| Ajout des tâches | Réussi |
| Modification | Réussi |
| Progression | Réussi |
| Mode sombre | Réussi |
| Sauvegarde locale | Réussi |
| Filtre Terminées | Réussi |
| Suppression | À vérifier |
| Compilation Web | Réussi |

## 15. Difficultés rencontrées

J'ai rencontré des difficultés de connexion
SSH au serveur Linux.

J'ai poursuivi le développement sous Windows.
Le déploiement avec Nginx sur Ubuntu
reste à réaliser.

## 16. Conclusion

Ce projet m'a permis de développer une
application Web avec Flutter, de gérer
les données locales et de tester plusieurs
fonctionnalités interactives.

L'application fonctionne localement
dans le navigateur.
