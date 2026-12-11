# 4.Root - Comptes administrateurs Proxmox (300155524)

- **Étudiant :** Berihan Mohand Cherif (300155524)
- **Groupe :** 3
- **Serveur Proxmox :** server46 (10.7.236.199)
- **Compte administrateur :** B300155524@pam

## 1. Création de l'utilisateur Linux et Proxmox (pveum)

```bash
useradd -m -s /bin/bash B300155524
echo "B300155524:Boreal@2026" | chpasswd
id B300155524
pveum user add B300155524@pam
pveum aclmod / -user B300155524@pam -role Administrator
```

## 2. Accès SSH par clé publique (ed25519) depuis PowerShell

```powershell
ssh-keygen -t ed25519
ssh B300155524@10.7.236.199
```

## 3. Vérifications (pveum, SSH et interface Web)

```bash
sudo /usr/sbin/pveum user list
sudo /usr/sbin/pveum acl list
```

![Vérifications pveum et SSH](images/1_pveum.png)
![Connexion Web B300155524@pam](images/2_web.png)
