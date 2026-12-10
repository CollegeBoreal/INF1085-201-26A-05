# Projet final — Aide-mémoire Linux interactif

**Étudiant :** Bourhane Kessouri  
**Matricule :** 300150411  
**Cours :** INF1085 — Administration Linux

## Objectif

Déployer sur une machine virtuelle Ubuntu un petit site Web qui aide à retrouver des commandes courantes d’administration Linux. Le site permet de rechercher et filtrer les commandes par catégorie, puis de les copier pour les utiliser dans le terminal.

Ce projet met en pratique la mise en place d’un serveur Web Nginx, sa configuration et la documentation de son exploitation.

## Fonctionnalités

- Recherche dans les commandes et leurs descriptions.
- Filtres Système, Réseau, Stockage et Services.
- Copie d’une commande avec un bouton.
- Mise en page adaptée aux téléphones et ordinateurs.
- En-têtes de sécurité et refus d’accès aux fichiers de configuration dans Nginx.

## Captures d’écran

### Liste des commandes et filtres

![Liste des commandes Linux et filtres du site Linux Pratique](images/01-commandes-linux.png)

### Page d’accueil

![Page d’accueil du site Linux Pratique](images/02-accueil-linux-pratique.png)

## Fichiers

- `site/` : page Web, styles et interactions.
- `nginx/linux-pratique.conf` : configuration du site dans Nginx sur le port 8080.
- `install.sh` : installe Nginx, copie les fichiers et valide la configuration avant le démarrage.

## Installation sur Ubuntu

Depuis la racine du dépôt, se placer dans le dossier du projet et lancer le script :

```bash
cd 6.Projects/300150411
sudo bash install.sh
```

Le script installe Nginx, configure le site sur le port 8080 et vérifie la configuration avant d’activer le service.

Si le pare-feu UFW est actif, autoriser le port du site tout en gardant l’accès SSH :

```bash
sudo ufw allow OpenSSH
sudo ufw allow 8080/tcp
sudo ufw status
```

Pour connaître l’adresse actuelle de la VM :

```bash
hostname -I
```

Depuis un appareil du réseau du collège, ouvrir `http://ADRESSE_DE_LA_VM:8080` en remplaçant l’adresse par celle affichée par Ubuntu ou Proxmox.

## Vérifications sur la VM

```bash
sudo nginx -t
systemctl is-active nginx
ss -ltnp | grep ':8080'
curl -I http://127.0.0.1:8080
```

### Résultat vérifié le 10 décembre 2026

L’installation a été effectuée sur Ubuntu Server 24.04.5 LTS. Nginx a validé sa configuration et le service est actif. La vérification locale avec `curl -I http://127.0.0.1:8080` a retourné `HTTP/1.1 200 OK`.

L’adresse observée pour la VM pendant cette vérification était `10.7.236.163`. Pour essayer le site depuis le réseau du collège : [http://10.7.236.163:8080](http://10.7.236.163:8080). Cette adresse peut changer si l’adresse réseau de la VM est attribuée automatiquement; vérifier alors `hostname -I` et remplacer l’adresse dans le lien. La réponse HTTP a été vérifiée depuis la VM; l’accès depuis un autre appareil dépend aussi du réseau et du pare-feu.

## Sécurité et limites

Le serveur écoute sur le réseau local du laboratoire en HTTP et ne doit pas recevoir de mots de passe ni de données personnelles. La configuration ajoute des en-têtes de sécurité et masque la version de Nginx. HTTPS n’est pas configuré : une utilisation publique demanderait un nom de domaine et un certificat TLS.
