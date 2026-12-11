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

![Page d'accueil TravelDream](images/08-accueil.png)

### 8.2. Catalogue des destinations

L'application propose six destinations touristiques.

| Destination | Prix par personne |
| --- | --- |
| Maldives | 1 499 $ CAD |
| Dubai | 1 299 $ CAD |
| Paris | 899 $ CAD |
| Grèce | 1 199 $ CAD |
| Bali | 1 399 $ CAD |
| Turquie | 999 $ CAD |

![Catalogue des destinations](images/09-destinations.png)

### 8.3. Recherche et filtrage

L'utilisateur peut rechercher une destination par son nom et filtrer les offres selon son budget.

Le test effectué avec la destination Bali et un budget maximal de 1 500 $ a affiché le résultat correspondant.

![Recherche et filtrage par budget](images/10-recherche.png)

![Sélection de la destination Bali](images/13-selection-bali.png)

### 8.4. Formulaire de réservation

L'utilisateur sélectionne une destination et renseigne les informations nécessaires à la réservation :

- Nom complet.
- Adresse courriel.
- Date de départ.
- Nombre de voyageurs.

![Formulaire de réservation](images/14-formulaire-reservation.png)

### 8.5. Calcul du prix total

Le prix total est calculé en fonction du prix de la destination et du nombre de voyageurs.

Pour le test effectué avec Bali et un voyageur, le montant total est de 1 399 $ CAD.

![Calcul du prix total](images/15-calcul-total.png)

### 8.6. Consultation des réservations

Après confirmation, la réservation est enregistrée et affichée dans la rubrique Mes réservations.

![Réservation confirmée](images/16-reservation-confirmee.png)

### 8.7. Annulation d'une réservation

L'utilisateur peut annuler une réservation en cliquant sur le bouton Annuler. Une fenêtre de confirmation apparaît avant la suppression.

![Bouton d'annulation](images/17-bouton-annulation.png)

![Confirmation de l'annulation](images/19-confirmation-annulation.png)

Après confirmation, la réservation est supprimée et la page affiche le message Aucune réservation.

![Annulation réussie](images/20-annulation-reussie.png)

### 8.8. Page de contact

La page de contact présente les informations de l'agence, les horaires et les technologies utilisées pour réaliser le projet.

![Page de contact](images/06-contact.png)

## 9. Base de données SQLite

La base de données `database.db` contient une table nommée `reservations`.

| Attribut | Type | Description |
| --- | --- | --- |
| id | INTEGER | Identifiant unique |
| proprietaire | TEXT | Identifiant du propriétaire de la réservation |
| nom | TEXT | Nom du client |
| email | TEXT | Adresse courriel |
| destination | TEXT | Destination sélectionnée |
| date_depart | TEXT | Date de départ |
| voyageurs | INTEGER | Nombre de voyageurs |
| total | INTEGER | Montant total |

![Base de données SQLite](images/18-base-de-donnees.png)

![Vérification de la suppression dans SQLite](images/21-verification-annulation.png)

## 10. Vérifications finales

Les commandes suivantes ont permis de vérifier le fonctionnement du serveur et de l'application.

```bash
hostname
sudo systemctl is-active nginx traveldream
sqlite3 database.db ".tables"
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://10.7.236.41
```

La requête suivante permet de vérifier les réservations enregistrées dans SQLite.

```sql
SELECT id, destination, date_depart, voyageurs, total
FROM reservations;
```

### Résultats

| Test | Résultat |
| --- | --- |
| Service Nginx | Actif |
| Service TravelDream | Actif |
| Configuration Nginx | Valide |
| Accès HTTP | 200 OK |
| Base de données SQLite | Fonctionnelle |
| Recherche de destination | Réussie |
| Filtrage par budget | Réussi |
| Création d'une réservation | Réussie |
| Consultation d'une réservation | Réussie |
| Annulation d'une réservation | Réussie |
| Enregistrement dans SQLite | Réussi |

La dernière vérification a confirmé l'enregistrement de la réservation numéro 2 pour Bali, avec un départ le 4 février 2027, un voyageur et un montant total de 1 399 $ CAD.

![Vérification finale de TravelDream](images/22-verification-finale.png)

## 11. Accès à l'application

L'application est accessible depuis le réseau du laboratoire à l'adresse suivante :

[http://10.7.236.41](http://10.7.236.41)

## 12. Sécurité et limites

L'application est destinée à un usage pédagogique. Elle fonctionne actuellement en HTTP sur le réseau du laboratoire.

Les données personnelles de test, la base de données utilisée pendant les essais, les clés secrètes et l'environnement virtuel Python ne doivent pas être publiés sur GitHub.

## Conclusion

La réalisation du projet TravelDream m'a permis de mettre en pratique les connaissances acquises dans le cours INF1085, notamment l'administration d'un serveur Ubuntu, la virtualisation avec Proxmox, la configuration de Nginx, la gestion des services Linux et le déploiement d'une application web dynamique.

Les tests effectués ont confirmé le fonctionnement de l'application, de la base de données et des principales fonctionnalités de réservation.

Ce projet démontre ma capacité à développer, configurer, déployer et vérifier une application web dans un environnement serveur Linux.ication web dans un environnement serveur Linux.
