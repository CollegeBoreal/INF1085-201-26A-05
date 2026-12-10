# 4.Root — Compte administrateur individuel

## Étudiante

- Nom : Malika Haddadi
- Matricule : 300156967
- Serveur : server56

## Objectif

Configurer un compte administrateur individuel sur Proxmox et vérifier les connexions Web, Linux et SSH.

## 1. Configuration du compte individuel

- Compte Linux : B300156967
- Compte Proxmox : B300156967@pam
- Domaine : PAM
- UID : 1007
- GID : 1007
- Répertoire personnel : /home/B300156967
- Rôle : Administrator
- Chemin ACL : /
- Propagation : activée

![Compte et permissions](images/Root-01-compte-et-permissions.png)

## 2. Connexion Web à Proxmox

Je me suis connectée à Proxmox avec mon compte individuel B300156967@pam en utilisant le domaine Linux PAM.

La connexion Web a réussi.

![Connexion Web](images/Root-02-connexion-web.png)

## 3. Vérification du compte Linux

J'ai exécuté les commandes suivantes :

- `whoami` : vérifier mon identité.
- `hostname` : identifier le serveur.
- `id` : vérifier mon UID et mon GID.
- `pwd` : vérifier mon répertoire personnel.

Les résultats confirment que mon compte Linux est fonctionnel.

![Connexion Linux](images/Root-03-connexion-linux.png)

## 4. Connexion SSH

Depuis Windows PowerShell, j'ai exécuté :

```bash
ssh B300156967@10.7.236.200
```

Après la connexion, j'ai exécuté :

```bash
whoami
hostname
id
echo "$SSH_CONNECTION"
```

La connexion SSH au serveur server56 sur le port 22 a réussi.

![Connexion SSH](images/Root-04-connexion-ssh.png)

## Conclusion

Le compte individuel a été configuré avec succès. Le rôle Administrator et les permissions ACL ont été vérifiés. Les connexions Web, Linux et SSH sont fonctionnelles.
