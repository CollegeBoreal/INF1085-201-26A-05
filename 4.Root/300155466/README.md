
# 🔐 Laboratoire 4 – Root

## Informations personnelles

- Étudiante : Hana Rekhila
- Matricule : 300155466
- Cours : INF1085-201-26A-05
- Serveur : server46
- Adresse IP : 10.7.236.199
- Machine virtuelle : 108 (hana)
- Proxmox VE : 9.2.2

## 🎯 Objectif

L'objectif de ce laboratoire est de sécuriser l'accès au système Linux en utilisant un compte personnel plutôt que le compte root.

## 1. Accès Root

Cette étape permet de comprendre les privilèges du compte root.

![Accès Root](images/01-acces-root.png)

## 2. Connexion avec mon compte personnel

Je me suis connectée au serveur avec mon compte personnel depuis PowerShell.

```powershell
ssh B300155466@10.7.236.199
```

![Connexion personnelle](images/01-connexion-personnelle.png)

## 3. Vérification de la machine virtuelle

J'ai vérifié ma machine virtuelle 108, nommée hana, dans Proxmox.

![Machine virtuelle](images/02-etat-machine-virtuelle.png)

## 4. Informations du système

J'ai consulté les informations du système Linux.

![Informations système](images/02-informations-systeme.png)

## 5. Vérification de mon utilisateur

```bash
id B300155466
```

Cette commande permet de vérifier mon identifiant et mes groupes.

![Vérification utilisateur](images/03-verification-utilisateur.png)

## 6. Vérification des permissions sudo

```bash
sudo -l
```

Cette commande permet de vérifier les permissions administratives.

![Permissions sudo](images/04-permissions-sudo.png)

## 7. Test des privilèges Root

Dans ma machine virtuelle Ubuntu, j'ai exécuté les commandes suivantes :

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
- L'accès sans sudo est refusé.

![Test sudo](images/06-test-sudo.png)

## 8. Console Proxmox

Cette capture présente la console de mon environnement de travail.

![Console personnelle](images/08-console-compte-personnel.png)

## 9. Configuration de la clé SSH

J'ai vérifié les clés disponibles sur mon ordinateur.

```powershell
Get-ChildItem ~/.ssh
```

- ma_cle.pub : clé publique.
- ma_cle.pk : clé privée.

J'ai ajouté ma clé publique sur le serveur.

```powershell
Get-Content "$HOME\.ssh\ma_cle.pub" | ssh B300155466@10.7.236.199 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys"
```

## 10. Connexion SSH sans mot de passe

```powershell
ssh -o PasswordAuthentication=no -i "$HOME\.ssh\ma_cle.pk" B300155466@10.7.236.199
```

Résultat : la connexion SSH a réussi sans demander le mot de passe du compte.

## 11. Vérification des permissions Proxmox

- Utilisateur : B300155466@pam
- Compte activé : Oui
- Machine virtuelle : 108
- Chemin des permissions : /vms/108

J'ai vérifié les permissions depuis l'interface Web de Proxmox.

## 12. Vérification des droits administratifs

```bash
pveum user list
/usr/sbin/pveum user list
sudo /usr/sbin/pveum user list
```

Mon compte personnel ne possède pas les droits sudo sur le serveur physique.

Le rôle Administrator global sur le chemin / n'a pas été confirmé.

## 13. Bonnes pratiques de sécurité

- Utiliser un compte personnel.
- Limiter l'utilisation du compte root.
- Utiliser une clé SSH.
- Protéger la clé privée.
- Ne jamais partager les mots de passe.
- Limiter les permissions des utilisateurs.

## ✅ Conclusion

Ce laboratoire m'a permis de comprendre la différence entre un utilisateur normal et le compte root.

J'ai réussi à utiliser mon compte personnel, à configurer une connexion SSH par clé et à vérifier les permissions de ma machine virtuelle.

J'ai également compris l'importance de la sécurité et de la gestion des privilèges sous Linux.
