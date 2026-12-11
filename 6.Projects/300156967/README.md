# 6.Projects — TravelDream : Agence de voyages

**Étudiante :** Malika Haddadi  
**Matricule :** 300156967  
**Cours :** INF1085 — Administration de systèmes  
**Établissement :** Collège Boréal  
**Machine virtuelle :** VM 108 (Malika)  
**Serveur Proxmox :** server56  
**Nom d'hôte :** malika108

## 1. Présentation du projet

TravelDream est une application web dynamique de réservation de voyages, développée et déployée sur un serveur Ubuntu dans un environnement virtualisé Proxmox.

Cette application permet aux utilisateurs de découvrir différentes destinations touristiques, de rechercher des voyages selon leur budget, d'effectuer des réservations, de consulter leurs réservations et de les annuler.

Ce projet constitue une démonstration pédagogique. Les offres et les réservations sont fictives.

## 2. Objectifs du projet

- Déployer une application web dynamique sur Ubuntu Server.
- Configurer un serveur web Nginx.
- Utiliser Gunicorn pour exécuter l'application Flask.
- Créer une base de données SQLite.
- Développer une interface web moderne et interactive.
- Vérifier le fonctionnement des services et de l'application.
- Permettre l'accès au site depuis un navigateur web.

## 3. Environnement de travail

| Élément | Configuration |
| --- | --- |
| Hyperviseur | Proxmox VE |
| Serveur physique | server56 |
| Machine virtuelle | VM 108 |
| Système d'exploitation | Ubuntu Server |
| Nom d'hôte | malika108 |
| Adresse IP | 10.7.236.41 |
| Serveur web | Nginx 1.24.0 |
| Langage back-end | Python 3.12.3 |
| Framework | Flask 3.1.3 |
| Serveur d'application | Gunicorn 27.0.1 |
| Base de données | SQLite 3.45.1 |
| Front-end | HTML, CSS et JavaScript |

### Vérification de l'environnement

![Vérification de l'environnement](images/04-services.png)

## 4. Installation des outils

J'ai préparé un environnement virtuel Python afin d'isoler les dépendances de l'application. J'ai ensuite installé Flask, Gunicorn et les outils nécessaires à l'utilisation de SQLite.

![Installation des outils](images/01-installation.png)

## 5. Développement de l'application

### 5.1. Back-end

Le back-end a été développé avec Python et Flask dans le fichier `app.py`.

Il assure la gestion des destinations, le traitement des formulaires, l'enregistrement des réservations, leur consultation et leur annulation.

### 5.2. Front-end

L'interface utilisateur a été développée avec HTML, CSS et JavaScript.

L'application contient six fichiers HTML :

- `base.html` : structure générale du site.
- `index.html` : page d'accueil.
- `destinations.html` : catalogue des voyages.
- `reservation.html` : formulaire de réservation.
- `mes_reservations.html` : consultation des réservations.
- `contact.html` : informations sur l'agence et le projet.

### 5.3. Tests des routes

Les différentes routes de l'application ont été testées avec le client de test Flask. Toutes les pages testées ont retourné le code HTTP 200.

### 5.4. Ressources graphiques

Des images ont été intégrées pour illustrer les destinations et améliorer l'apparence du site.

![Ressources graphiques de TravelDream](images/09-destinations.png)

## 6. Architecture de l'application

Le navigateur communique avec Nginx sur le port 80. Nginx transmet les requêtes à Gunicorn sur le port 8000 en utilisant un reverse proxy.

Gunicorn exécute l'application Flask, qui communique avec la base de données SQLite pour gérer les réservations.

```mermaid
flowchart TD
    A[Navigateur web] -->|HTTP port 80| B[Nginx]
    B -->|Reverse proxy port 8000| C[Gunicorn]
    C --> D[Application Flask]
    D <--> E[(Base de données SQLite)]
```

## 7. Déploiement avec Nginx et Gunicorn

J'ai configuré Gunicorn pour exécuter l'application TravelDream et créé un service systemd permettant de gérer son fonctionnement.

![Configuration du service](images/03-service.png)

Nginx a été configuré comme reverse proxy afin de rendre l'application accessible depuis le réseau.

![Configuration du déploiement](images/02-configuration.png)

La commande `sudo nginx -t` a confirmé que la configuration était valide.

Le test HTTP a retourné le résultat `HTTP/1.1 200 OK`.

![Configuration Nginx et test HTTP](images/05-nginx.png)

## 8. Présentation des fonctionnalités

### 8.1. Page d'accueil

La page d'accueil présente l'agence TravelDream et permet aux visiteurs de découvrir les offres de voyages.

![Page d'accueil TravelDream](images/08-ication web dans un environnement serveur Linux.
