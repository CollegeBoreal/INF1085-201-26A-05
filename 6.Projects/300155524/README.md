# 6.Projects - Projet sur VM 110 (300155524)

- **Étudiant :** Berihan Mohand Cherif (300155524)
- **Serveur Proxmox :** server46 (10.7.236.199)
- **Machine virtuelle :** 110 (10.7.236.179, stockage 
vme-storage)
- **Projet déployé :** Serveur web Nginx (index.html personnalisé)

## 1. Installation, démarrage et vérification de Nginx

```bash
sudo apt update && sudo apt install -y nginx
sudo systemctl enable --now nginx
systemctl status nginx --no-pager
curl -I -s http://localhost
curl -s http://localhost
```

![Service Nginx actif et réponse HTTP 200 OK](images/01-nginx-projet.png)

## 2. Rendu de la page web dans le navigateur (http://10.7.236.179)

![Rendu web du projet 300155524 dans le navigateur](images/02-navigateur-projet.png)
