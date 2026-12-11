
# 🔐 Laboratoire 4 – Sécurisation de l'accès Root

## 👤 Informations personnelles

- Étudiante : Hana Rekhila
- Matricule : 300155466
- Cours : INF1085-201-26A-05
- Serveur : server46
- Adresse IP : 10.7.236.199
- Machine virtuelle : 108 (hana)
- Proxmox VE : 9.2.2

## 🎯 Objectif

L'objectif de ce laboratoire est de sécuriser l'accès au système Linux en utilisant un compte personnel plutôt que le compte root et en vérifiant les permissions des utilisateurs.

## 1. Accès Root

Cette étape concerne l'accès au compte administrateur root et la gestion des privilèges sous Linux.

<img src="images/01-acces-root.png" width="650">

## 2. Connexion avec mon compte personnel

J'ai utilisé mon compte personnel pour accéder au serveur Proxmox.

<img src="images/01-connexion-personnelle.png" width="650">

## 3. Vérification de la machine virtuelle

J'ai vérifié l'état de ma machine virtuelle 108, nommée hana, dans l'interface Proxmox.

<img src="images/02-etat-machine-virtuelle.png" width="650">

## 4. Informations du système

Cette étape permet de consulter les informations du système Linux.

<img src="images/02-informations-systeme.png" width="650">

## 5. Vérification de l'utilisateur

Les commandes suivantes permettent de vérifier l'identité de l'utilisateur et ses groupes.

```bash
whoami
id
groups
```

<img src="images/03-verification-utilisateur.png" width="650">

## 6. Vérification des permissions sudo

La commande suivante permet de vérifier les privilèges administratifs de l'utilisateur.

```bash
sudo -l
```

<img src="images/04-permissions-sudo.png" width="650">

## 7. Test de la commande sudo

La commande suivante permet de tester l'exécution d'une commande avec les privilèges root.

```bash
sudo whoami
```

<img src="images/06-test-sudo.png" width="650">

## 8. Console avec mon compte personnel

J'ai utilisé mon compte personnel pour accéder à mon environnement de travail.

<img src="images/08-console-compte-personnel.png" width="650">

## 9. Configuration de la connexion SSH

J'ai ajouté ma clé publique SSH dans le fichier authorized_keys du serveur.

Depuis PowerShell :

```powershell
Get-Content "$HOME\.ssh\ma_cle.pub" | ssh B300155466@10.7.236.199 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys"
```

J'ai ensuite testé la connexion sans authentification par mot de passe.

```powershell
ssh -o PasswordAuthentication=no -i "$HOME\.ssh\ma_cle.pk" B300155466@10.7.236.199
```

La connexion SSH a réussi sans demander le mot de passe du compte.

## 10. Vérification des permissions Proxmox

J'ai vérifié mon compte B300155466@pam dans l'interface Web de Proxmox.

Les permissions affichées concernent ma machine virtuelle :

```text
/vms/108
```

Mon compte ne possède pas les droits sudo sur le serveur physique. Je n'ai donc pas pu confirmer le rôle Administrator global avec les commandes pveum.

## 11. Bonnes pratiques de sécurité

- Utiliser un compte personnel.
- Éviter l'utilisation permanente du compte root.
- Utiliser une clé SSH.
- Protéger la clé privée.
- Limiter les permissions aux ressources nécessaires.
- Ne jamais partager les mots de passe.

## ✅ Conclusion

Ce laboratoire m'a permis de comprendre la gestion des utilisateurs, les permissions Linux et la sécurisation des connexions SSH. J'ai réussi à accéder au serveur avec mon compte personnel et à configurer une connexion SSH sans mot de passe. J'ai également vérifié les permissions accordées à ma machine virtuelle dans Proxmox.

