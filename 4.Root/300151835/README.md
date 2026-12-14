# Root — Liza Benhammouche

**INF1085 · 300151835**

## Création du compte personnel sur server198

Le 13 décembre 2026, le premier contrôle avec `id B300151835` indiquait `no such user`. Après création, Linux a attribué au compte l’UID 1006 et le GID 1006. Le compte a ensuite été enregistré dans Proxmox sous `B300151835@pam`.

```bash
adduser --allow-bad-names --disabled-password --comment "" B300151835
id B300151835
pveum user add B300151835@pam
pveum acl modify / --users B300151835@pam --roles Administrator
pveum acl list | grep -F B300151835@pam
```

La ligne de contrôle affiche le chemin `/`, le rôle `Administrator`, le type `user` et `B300151835@pam`. La valeur `1` indique que les droits se propagent aux ressources sous ce chemin.

<img width="446" height="112" alt="Création du compte B300151835 et vérification du rôle Administrator dans Proxmox" src="https://github.com/user-attachments/assets/100adf24-81be-4a28-a2b3-56211ad85f17" />

## Tests de connexion à effectuer

Le compte a été créé avec le mot de passe désactivé pour permettre sa définition en privé. Après cette étape, ouvrir `https://10.7.236.198:8006` et choisir **Linux PAM** avec le nom `B300151835`. Pour SSH, utiliser le compte Linux sans suffixe `@pam`.

```bash
ssh-keygen -t ed25519
ssh-copy-id B300151835@10.7.236.198
ssh B300151835@10.7.236.198
```

Une fois connecté, vérifier le compte avec `whoami` et le nœud avec `hostname`. Les résultats attendus sont `B300151835` et `server198`.

## Traçabilité et accès de secours

Un compte nominatif permet de retrouver l’auteur des opérations dans le journal des tâches Proxmox. Le compte `root@pam` est réservé aux interventions de récupération et de maintenance d’urgence. Le rôle `Administrator` sur `/` donne des droits étendus dans Proxmox. Les droits Linux du compte se vérifient séparément avec `id`.

## Vérification du compte local dans la VM 201

Sur `ubuntu-300151835`, `whoami` renvoie `ubuntu` et `id` affiche l’UID 1000. La ligne `sudo:x:27:ubuntu` confirme que cet utilisateur appartient au groupe local `sudo`. Ces droits s’appliquent au système invité. Le rôle `Administrator` sur le nœud Proxmox se vérifie séparément dans les ACL du nœud.

<img width="830" height="154" alt="Compte ubuntu et groupe sudo dans la console de la VM 201" src="https://github.com/user-attachments/assets/6f1dfbf6-5fb5-46e5-950c-fab03c8cd508" />
