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

## Connexion Web réussie sur server198

Après avoir défini mon mot de passe, je me suis connectée sur le port 8006 en choisissant **Linux PAM**. Le bandeau affiche `B300151835@pam` et le nœud `server198`.

<img width="1150" height="70" alt="Session Web Proxmox de B300151835@pam sur server198" src="https://github.com/user-attachments/assets/790225a8-4099-4a23-8745-bdaee5250a45" />

## Permissions effectives

Le contrôle `pveum user permissions B300151835@pam --path /` confirme notamment les permissions `Sys.Audit`, `VM.Audit` et `Permissions.Modify`. Elles permettent de consulter la configuration de l’hôte et des VM et de gérer les autorisations.

<img width="457" height="97" alt="État du compte Linux et extrait des permissions Proxmox vérifiées" src="https://github.com/user-attachments/assets/70aa41a0-ad7a-471e-864c-d1bb5911aed3" />

## Connexion SSH réussie depuis la VM 201

Depuis `ubuntu-300151835`, j’ai comparé l’empreinte ED25519 présentée par SSH avec celle affichée sur la console de `server198`. Elles correspondent. La commande suivante utilise le nom du compte Linux sans le suffixe `@pam`.

```bash
ssh -l B300151835 -o NumberOfPasswordPrompts=1 10.7.236.198 "whoami; hostname"
```

Après authentification par mot de passe, `whoami` a renvoyé `B300151835` et `hostname` a renvoyé `server198`. La session s’est terminée après ces deux commandes.

<img width="913" height="165" alt="Test SSH de la VM 201 vers server198 avec le compte B300151835" src="https://github.com/user-attachments/assets/5b0f3def-6b22-40dd-ab39-b68032a38bc9" />

### Installation de la clé SSH personnelle

J’ai créé une paire de clés Ed25519 sur mon PC Windows. La clé publique a été installée sur `server198` dans `~/.ssh/authorized_keys` du compte `B300151835`. Les empreintes SHA256 relevées sur le PC et sur le serveur sont identiques. Le répertoire `.ssh` a les permissions `700` et le fichier `authorized_keys` a les permissions `600`.

<img width="449" height="172" alt="Compte personnel, permissions et empreinte de la clé publique installée sur server198" src="https://github.com/user-attachments/assets/997b79bc-9c7a-4ac0-bb3f-57aefb29eee2" />

Le test SSH par mot de passe depuis Ubuntu a réussi. Pour vérifier séparément la connexion par clé depuis Windows, exécuter la commande suivante dans le dossier de la clé. Le mode `BatchMode` désactive la demande de mot de passe.

```powershell
ssh -o BatchMode=yes -o IdentitiesOnly=yes -i .\id_ed25519_inf1085 B300151835@10.7.236.198 "whoami; hostname"
```

Le test depuis Windows reste à confirmer. La tentative a été bloquée sur le port 22 avant l’authentification.

## Traçabilité et accès de secours

Un compte nominatif permet de retrouver l’auteur des opérations dans le journal des tâches Proxmox. Le compte `root@pam` est réservé aux interventions de récupération et de maintenance d’urgence. Le rôle `Administrator` sur `/` donne des droits étendus dans Proxmox. Les droits Linux du compte se vérifient séparément avec `id`.

## Vérification du compte local dans la VM 201

Sur `ubuntu-300151835`, `whoami` renvoie `ubuntu` et `id` affiche l’UID 1000. La ligne `sudo:x:27:ubuntu` confirme que cet utilisateur appartient au groupe local `sudo`. Ces droits s’appliquent au système invité. Le rôle `Administrator` sur le nœud Proxmox se vérifie séparément dans les ACL du nœud.

<img width="830" height="154" alt="Compte ubuntu et groupe sudo dans la console de la VM 201" src="https://github.com/user-attachments/assets/6f1dfbf6-5fb5-46e5-950c-fab03c8cd508" />
