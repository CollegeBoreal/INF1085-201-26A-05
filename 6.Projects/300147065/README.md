# Projet : Serveur Web sécurisé

**Étudiant :** Ahmed-Islam Belkacemi
**Numéro étudiant :** 300147065
**Cours :** INF1085 - Linux
**Date :** 11 décembre 2026

## Objectif

Déployer un serveur Web sécurisé avec Nginx, HTTPS et UFW sur une machine virtuelle Ubuntu hébergée dans Proxmox.

## Environnement technique

| Élément | Configuration |
|---|---|
| Hyperviseur | Proxmox VE |
| Serveur | server197 |
| Machine virtuelle | 102 - Ahmed-Linux |
| Système | Ubuntu 24.04.5 LTS |
| Adresse IP initiale | 10.7.236.163 |
| Serveur Web | Nginx 1.24.0 |
| Pare-feu | UFW |
| Certificat | Autosigné RSA 2048 bits |

## 1. Installation de Nginx

```bash
sudo apt update
sudo apt install nginx -y
```

![Installation de Nginx](images/01-installation-nginx.png)

## 2. Vérification du serveur Web

```bash
systemctl is-active nginx
curl -I http://localhost
```

Le service est actif et retourne HTTP 200 OK.

![Nginx actif](images/02-nginx-actif-http200.png)

## 3. Configuration HTTPS

Création d'un certificat autosigné valable 365 jours.

```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /etc/ssl/private/nginx-selfsigned.key -out /etc/ssl/certs/nginx-selfsigned.crt -subj "/CN=ahmed-server" -addext "subjectAltName=DNS:ahmed-server,IP:10.7.236.163"
```

Configuration du port 443 et activation des protocoles TLS 1.2 et TLS 1.3.

```bash
sudo nginx -t
sudo systemctl reload nginx
```

![Configuration HTTPS](images/03-configuration-https.png)

## 4. Création de la page Web

Une page HTML personnalisée a été créée dans `/var/www/html/index.html`.

```bash
curl -kI https://localhost
```

Le serveur retourne HTTP 200 OK.

![Test HTTPS](images/04-test-https-200.png)

## 5. Configuration du pare-feu UFW

```bash
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw --force enable
sudo ufw status verbose
```

Les connexions entrantes sont bloquées par défaut, sauf les ports autorisés : 22, 80 et 443.

![Pare-feu actif](images/05-pare-feu-ufw-actif.png)

## 6. Redirection HTTP vers HTTPS

La configuration Nginx redirige automatiquement les requêtes HTTP vers HTTPS.

```nginx
server {
    listen 80 default_server;
    server_name _;
    return 301 https://$host$request_uri;
}
```

Résultats des tests :

- HTTP : 301 Moved Permanently
- HTTPS : 200 OK

![Redirection HTTPS](images/06-redirection-http-https.png)

## 7. Test initial depuis Windows

L'accès direct à la VM depuis Windows étant bloqué, un tunnel SSH passant par le serveur Proxmox a été utilisé.

```powershell
ssh -N -L 8443:127.0.0.1:443 -J b300147065@10.7.236.197 ahmed@10.7.236.163
```

Adresse utilisée dans Chrome : `https://localhost:8443`

![Page Web finale](images/07-page-web-finale.png)

Le navigateur affiche un avertissement, car le certificat est autosigné et ne correspond pas au nom localhost. Le chiffrement HTTPS fonctionne, mais le certificat n'est pas reconnu comme fiable par le navigateur.

## Résultats avant correction réseau

| Fonctionnalité | Résultat |
|---|---|
| Installation Nginx | Réussie |
| Service Web | Actif |
| HTTPS | Fonctionnel |
| Pare-feu UFW | Actif |
| Redirection HTTP vers HTTPS | Fonctionnelle |
| Page Web personnalisée | Accessible via tunnel SSH |

## Conclusion du projet initial

Le serveur Web Nginx a été déployé avec succès sur Ubuntu. Le projet intègre le chiffrement HTTPS, la redirection HTTP vers HTTPS et la protection des connexions entrantes avec UFW.

Ce laboratoire permet de mettre en pratique l'administration Linux, la configuration des services réseau et la sécurisation d'un serveur Web.

---

## Serveur Web Nginx avec HTTPS

**Ahmed-Islam Belkacemi — 300147065 | INF1085**

## Mise à jour du 13 décembre 2026
Corrections réalisées avec l’aide de Ouassim Ahmed Benamira.

## Objectif
Rendre accessible le serveur Web existant sur Ubuntu, VM 102, à l’adresse assignée 10.7.236.162. La correction réseau du TP 3.VMs a rétabli son accès.

```mermaid
flowchart LR
    A[Navigateur] -->|HTTP port 80| B[Nginx]
    B -->|Redirection 301| C[HTTPS port 443]
    C --> D[Page Web]
```

## Validation technique
```bash
sudo nginx -t
systemctl is-active nginx
systemctl is-enabled nginx
curl -I http://10.7.236.162
curl -kI https://10.7.236.162
sudo ufw status
```

| Contrôle | Résultat |
|---|---|
| Syntaxe Nginx | Valide |
| Service | Actif et activé au démarrage |
| HTTP | 301 vers HTTPS |
| HTTPS | 200 OK |
| UFW | Actif, OpenSSH et Nginx Full autorisés |

![Tests Nginx](images/01-tests.png)

## Démonstration
Le navigateur affiche la page personnalisée Ahmed-Islam Belkacemi à l’adresse https://10.7.236.162/.

![Page HTTPS](images/02-site.png)

Le test `curl -k` ne valide pas la confiance du certificat. Aucun redémarrage ni test de confiance TLS complet n’a été documenté. Nginx était déjà installé ; il n’a pas été réinstallé pendant cette correction.

