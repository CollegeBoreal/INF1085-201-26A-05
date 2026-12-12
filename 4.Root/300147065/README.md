# Sécurisation de l'accès administrateur Proxmox VE

**Étudiant :** Ahmed-Islam Belkacemi  
**Numéro étudiant :** 300147065  
**Cours :** INF1085 - Linux  
**Serveur Proxmox :** server197  
**Adresse IP :** 10.7.236.197  

## Objectif

L'objectif de ce travail est de sécuriser l'administration du serveur Proxmox VE en utilisant un compte administrateur individuel plutôt que le compte partagé `root@pam`.

Le compte personnel utilisé est :

```text
b300147065
```

Cette configuration permet d'identifier les actions effectuées par chaque administrateur et d'améliorer la sécurité de l'environnement Proxmox.

## 1. Création du compte Linux

Connexion au serveur Proxmox `server197`, puis création de mon compte Linux personnel :

```bash
adduser b300147065
```

Le compte a ensuite été vérifié avec :

```bash
id b300147065
```

Résultat obtenu :

```text
uid=1006(b300147065) gid=1006(b300147065) groups=1006(b300147065),100(users)
```

![Création de l'utilisateur Linux](images/01-creation-utilisateur-linux.png)

## 2. Ajout du compte dans Proxmox

Le compte Linux a été ajouté à Proxmox avec le domaine d'authentification PAM :

```bash
pveum user add b300147065@pam
```

La liste des utilisateurs Proxmox a ensuite été vérifiée avec :

```bash
pveum user list
```

Le compte `b300147065@pam` apparaît correctement dans la liste.

![Utilisateur Proxmox PAM](images/02-utilisateur-proxmox-pam.png)

## 3. Attribution du rôle Administrator

Les permissions administrateur ont été attribuées à mon compte personnel avec :

```bash
pveum aclmod / -user b300147065@pam -role Administrator
```

Les ACL ont ensuite été vérifiées avec :

```bash
pveum acl list
```

Le résultat confirme que `b300147065@pam` possède le rôle `Administrator` sur `/`.

![Droits Administrator](images/03-droits-administrator.png)

## 4. Sécurisation de la connexion SSH

Une clé SSH ED25519 existante sur mon poste Windows a été utilisée pour sécuriser la connexion au serveur.

La clé publique a été installée dans le fichier :

```text
~/.ssh/authorized_keys
```

Les permissions suivantes ont été appliquées :

```text
~/.ssh                  700
~/.ssh/authorized_keys  600
```

La connexion a ensuite été testée depuis Windows PowerShell :

```powershell
ssh b300147065@10.7.236.197
```

La connexion au serveur `server197` s'effectue correctement avec la clé SSH, sans demander le mot de passe du compte.

![Connexion SSH avec clé](images/04-ssh-cle-sans-mot-de-passe.png)

## Résultat final

| Élément | Configuration |
|---|---|
| Serveur | server197 |
| Adresse IP | 10.7.236.197 |
| Compte Linux | b300147065 |
| Compte Proxmox | b300147065@pam |
| Rôle Proxmox | Administrator |
| Authentification | PAM |
| Accès SSH | Fonctionnel |
| Type de clé SSH | ED25519 |
| SSH sans mot de passe | Fonctionnel |
| Compte root | Réservé à l'administration et au dépannage |

## Conclusion

Le serveur Proxmox dispose maintenant de mon compte administrateur individuel `b300147065@pam`.

Le compte possède les permissions `Administrator` nécessaires et l'accès SSH est sécurisé avec une clé publique ED25519. La connexion SSH a été testée avec succès sans utilisation du mot de passe.

Cette configuration évite l'utilisation quotidienne du compte `root` et permet une administration plus sécurisée et traçable du serveur Proxmox.
## Vérification complémentaire

La commande `pveum role list` confirme la présence du rôle Administrator.
La connexion SSH avec le compte personnel est fonctionnelle.
La connexion Web avec ce compte reste à vérifier.
