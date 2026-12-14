# Root — Liza Benhammouche

**INF1085 · 300151835**

1. Les commandes ci-dessous utilisent `B300151835`, selon le format indiqué dans le cours. Depuis une session d’administration sur le nœud attribué, créer le compte s’il n’existe pas, l’enregistrer dans Proxmox et lui attribuer le rôle demandé.

```bash
adduser --allow-bad-names B300151835
id B300151835
pveum user add B300151835@pam
pveum aclmod / -user B300151835@pam -role Administrator
pveum user list
pveum acl list
```

2. Tester la connexion Web sur le port 8006 avec `B300151835@pam`.
3. Depuis le client SSH, créer une paire de clés si nécessaire et installer sa clé publique. Les commandes ci-dessous ciblent le nœud du groupe 2.

```bash
ssh-keygen -t ed25519
ssh-copy-id B300151835@10.7.236.198
ssh B300151835@10.7.236.198
```

**À relever** — rôle affiché, connexion Web et session SSH. Garder le mot de passe et la clé privée hors des captures.

## Rôle et vérification

Le domaine PAM utilise le compte Linux créé sur le nœud Proxmox du groupe 2, `10.7.236.198`. L’entrée Proxmox et la permission ACL sont deux étapes distinctes. Dans la liste des ACL, vérifier la présence de l’utilisateur, du rôle `Administrator` et du chemin `/`. Tester ensuite la connexion sur le domaine **Linux PAM** de l’interface Web et ouvrir une session SSH avec le même compte.

L’option `--allow-bad-names` permet de créer le nom avec la majuscule demandée. Pour un compte existant, employer la casse exacte de son nom dans les commandes Linux, PAM et SSH.

## Traçabilité et accès de secours

Un compte nominatif permet de retrouver l’auteur des opérations dans le journal des tâches Proxmox. Le compte `root@pam` est réservé aux interventions de récupération et de maintenance d’urgence. Le rôle `Administrator` sur `/` donne des droits étendus dans Proxmox. Les droits Linux du compte se vérifient séparément avec `id`.

## Vérifications à joindre

Dans le shell de `server198`, vérifier le compte local, son entrée PAM et le rôle attribué.

```bash
id B300151835
pveum user list | grep -F B300151835@pam
pveum role list | grep -w Administrator
pveum acl list | grep -F B300151835@pam
```

La liste des rôles confirme que `Administrator` existe. La ligne ACL doit associer `B300151835@pam`, `/` et `Administrator`.

Joindre une capture des résultats et une capture de la connexion avec le compte étudiant. Dans la session SSH, exécuter `whoami` et `hostname` pour identifier le compte et le serveur. Ces vérifications restent à effectuer sur le réseau du labo.


## Contrôle des identités sur server198 le 13 décembre 2026

La session Web ouverte via le VPN affichait `root@pam`. Elle a permis de consulter la configuration et la console de la VM 201. Dans **Datacenter → Permissions → Users**, la liste affichée ne contenait aucune entrée portant le matricule `300151835`.

Le compte `ubuntu` créé pendant l’installation appartient au système invité. Sur `server198`, la commande `id B300151835` a renvoyé `no such user`. Le système ne reconnaît donc pas encore mon identifiant. La création du compte sur le serveur partagé, son inscription dans Proxmox et les tests de connexion restent à faire.

<img width="334" height="25" alt="Résultat de la vérification de mon identifiant sur server198" src="https://github.com/user-attachments/assets/75cafcf3-dcef-4705-a5da-a80c7856dbb8" />

## Vérification du compte local dans la VM 201

Sur `ubuntu-300151835`, `whoami` renvoie `ubuntu` et `id` affiche l’UID 1000. La ligne `sudo:x:27:ubuntu` confirme que cet utilisateur appartient au groupe local `sudo`. Ces droits s’appliquent au système invité. Le rôle `Administrator` sur le nœud Proxmox se vérifie séparément dans les ACL du nœud.

<img width="830" height="154" alt="Compte ubuntu et groupe sudo dans la console de la VM 201" src="https://github.com/user-attachments/assets/6f1dfbf6-5fb5-46e5-950c-fab03c8cd508" />
