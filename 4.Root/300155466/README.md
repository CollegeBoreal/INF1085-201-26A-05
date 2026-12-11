
# 🔐 Laboratoire 4 – Sécurisation de l'accès Root

## 👤 Informations personnelles

- Étudiante : Hana Rekhila
- Matricule : 300155466
- Cours : INF1085-201-26A-05
- Serveur : server46
- Adresse IP : 10.7.236.199
- Machine virtuelle : 108 (hana)
- Proxmox VE : 9.2.2

## 🎯 Objectif du laboratoire

L'objectif de ce laboratoire est de sécuriser l'accès au système Linux, d'utiliser un compte personnel plutôt que le compte root et de comprendre la gestion des permissions.

## 1. Accès Root

Cette étape permet de comprendre les privilèges du compte administrateur root sous Linux.

![Accès Root](images/01-acces-root.png)

## 2. Connexion avec mon compte personnel

Je me suis connectée au serveur Proxmox avec mon compte personnel depuis PowerShell.

```powershell
ssh B300155466@10.7.236.199
```

![Connexion personnelle](images/01-connexion-personnelle.png)

## 3. Vérification de la machine virtuelle

J'ai vérifié que ma machine virtuelle 108, nommée hana, était accessible dans Proxmox.

![Machine virtuelle](images/02-etat-machine-virtuelle.png)

## 4. Informations du système

Cette étape permet de consulter les informations du système Linux et de vérifier son environnement.

![Informations système](images/02-informations-systeme.png)

## 5. Vérification de l'utilisateur

J'ai vérifié mon identité et les groupes associés à mon compte Linux.

```bash
id B300155466
```

![Vérification utilisateur](images/03-verification-utilisateur.png)

## 6. Vérification des permissions sudo

La commande suivante permet de vérifier les privilèges administratifs d'un utilisateur.

```bash
sudo -l
```

![Permissions sudo](images/04-permissions-sudo.png)

## 7. Test des privilèges Root

Dans ma machine virtuelle Ubuntu, j'ai testé les commandes suivantes :

```bash
whoami
sudo whoami
sudo ls -ld /root
ls /root
```

Résultats :

- whoami retourne ubuntu.
- sudo whoami retourne root.
- Le répertoire /root appartient à root.
- L'accès au répertoire /root sans sudo est refusé.

![Test sudo](images/06-test-sudo.png)

## 8. Configuration de la clé SSH

J'ai vérifié les clés SSH disponibles sur mon ordinateur avec PowerShell.

```powershell
Get-ChildItem ~/.ssh
```

J'ai utilisé les fichiers suivants :

- ma_cle.pub : clé publique.
- ma_cle.pk : clé privée.

J'ai ajouté ma clé publique sur le serveur avec la commande suivante :

```powershell
Get-Content "$HOME\.ssh\ma_cle.pub" | ssh B300155466@10.7.236.199 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys"
```

## 9. Test de connexion SSH sans mot de passe

```powershell
ssh -o PasswordAuthentication=no -i "$HOME\.ssh\ma_cle.pk" B300155466@10.7.236.199
```

Résultat : la connexion SSH a réussi sans demander le mot de passe du compte.

## 10. Vérification des permissions Proxmox

Dans l'interface Web de Proxmox, j'ai vérifié mon compte personnel :

- Utilisateur : B300155466@pam
- Compte activé : Oui
- Machine virtuelle : 108
- Chemin des permissions : /vms/108

Les permissions accordées concernent notamment la console, la configuration et la gestion de ma machine virtuelle.

## 11. Limitation des droits administratifs

J'ai essayé de vérifier les utilisateurs Proxmox avec les commandes suivantes :

```bash
pveum user list
/usr/sbin/pveum user list
sudo /usr/sbin/pveum user list
```

Mon compte personnel ne possède pas les droits sudo sur le serveur physique.

La vérification des permissions a donc été effectuée depuis l'interface Web de Proxmox.

Le rôle Administrator global sur le chemin / n'a pas été confirmé.

## 12. Bonnes pratiques de sécurité

- Utiliser un compte personnel.
- Limiter l'utilisation du compte root.
- Utiliser une authentification par clé SSH.
- Protéger la clé privée.
- Ne jamais partager les mots de passe.
- Limiter les permissions aux ressources nécessaires.

## ✅ Conclusion

Ce laboratoire m'a permis de comprendre la différence entre un utilisateur normal et le compte root.

J'ai réussi à me connecter au serveur Proxmox avec mon compte personnel, à configurer une authentification SSH par clé et à vérifier les permissions de ma machine virtuelle.

J'ai également compris l'importance de limiter les privilèges administratifs pour améliorer la sécurité du système.
