
# 🔐 Laboratoire 4 – Sécurisation de l'accès Root

## Informations

- Étudiante : Hana Rekhila
- Matricule : 300155466
- Cours : INF1085-201-26A-05
- Serveur : server46
- Adresse IP : 10.7.236.199
- Machine virtuelle : 108 (hana)
- Proxmox VE : 9.2.2

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de sécuriser l'accès à Proxmox VE en utilisant un compte individuel plutôt que le compte root et en configurant une connexion SSH avec une clé publique.

## 2. Vérification du compte Linux

J'ai vérifié l'existence de mon compte Boréal avec la commande suivante :

```bash
id B300155466
```

Le résultat confirme que mon utilisateur existe sur le serveur Linux.

<img src="images/01-utilisateur.png" width="650">

## 3. Connexion à Proxmox VE

J'ai accédé à l'interface Web de Proxmox :

https://10.7.236.199:8006

Je me suis connectée avec mon compte personnel :

`B300155466@pam`

<img src="images/02-proxmox.png" width="650">

## 4. Vérification du compte Proxmox

Dans Datacenter > Users, j'ai vérifié que mon compte est actif et appartient au domaine PAM.

<img src="images/03-users.png" width="650">

## 5. Vérification des permissions

J'ai consulté les permissions de mon utilisateur dans Proxmox.

Mon compte possède des permissions sur ma machine virtuelle 108.

<img src="images/04-permissions.png" width="650">

## 6. Connexion SSH avec mot de passe

Depuis Windows PowerShell, j'ai utilisé la commande suivante :

```powershell
ssh B300155466@10.7.236.199
```

La connexion au serveur server46 a réussi.

<img src="images/05-ssh.png" width="650">

## 7. Vérification des clés SSH

J'ai vérifié les clés SSH déjà présentes sur mon ordinateur.

```powershell
Get-ChildItem ~/.ssh
```

Les fichiers utilisés sont :

- ma_cle.pk : clé privée
- ma_cle.pub : clé publique

<img src="images/06-cles.png" width="650">

## 8. Installation de la clé publique

J'ai transféré ma clé publique vers le serveur depuis PowerShell.

```powershell
Get-Content "$HOME\.ssh\ma_cle.pub" | ssh B300155466@10.7.236.199 "umask 077; mkdir -p ~/.ssh; cat >> ~/.ssh/authorized_keys"
```

La clé publique a été ajoutée au fichier authorized_keys.

## 9. Connexion SSH sans mot de passe

J'ai testé la connexion avec ma clé privée.

```powershell
ssh -o PasswordAuthentication=no -i "$HOME\.ssh\ma_cle.pk" B300155466@10.7.236.199
```

La connexion a réussi sans demander le mot de passe du compte Linux.

<img src="images/07-ssh-sans-password.png" width="650">

## 10. Vérification des privilèges Root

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

<img src="images/08-root.png" width="650">

## 11. Limitation des droits sur le serveur

Les commandes de vérification demandées sont :

```bash
pveum user list
pveum role list
pveum acl list
```

Mon compte Linux ne possède pas les droits sudo sur le serveur physique. La vérification en ligne de commande est donc limitée.

J'ai utilisé l'interface Web de Proxmox pour vérifier mon compte et les permissions accordées sur ma VM 108.

Le rôle Administrator global sur le chemin / n'a pas été confirmé.

## 12. Bonnes pratiques de sécurité

- Utiliser un compte individuel.
- Ne pas partager le mot de passe root.
- Utiliser une clé SSH.
- Protéger la clé privée.
- Limiter les permissions aux ressources nécessaires.
- Réserver le compte root aux interventions administratives nécessaires.

## Conclusion

Ce laboratoire m'a permis de comprendre la différence entre un utilisateur normal et le compte root.

J'ai réussi à accéder à Proxmox avec mon compte personnel, à vérifier mes permissions sur ma machine virtuelle et à établir une connexion SSH sans mot de passe grâce à ma clé SSH.
