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

### Connexion par clé personnelle à vérifier

Sur un poste personnel, créer une paire de clés si nécessaire, installer la clé publique et tester la connexion.

```bash
ssh-keygen -t ed25519
ssh-copy-id B300151835@10.7.236.198
ssh B300151835@10.7.236.198
```

Le test par clé doit permettre de se connecter sans saisir le mot de passe du compte Linux.

## Traçabilité et accès de secours

Un compte nominatif permet de retrouver l’auteur des opérations dans le journal des tâches Proxmox. Le compte `root@pam` est réservé aux interventions de récupération et de maintenance d’urgence. Le rôle `Administrator` sur `/` donne des droits étendus dans Proxmox. Les droits Linux du compte se vérifient séparément avec `id`.

## Vérification du compte local dans la VM 201

Sur `ubuntu-300151835`, `whoami` renvoie `ubuntu` et `id` affiche l’UID 1000. La ligne `sudo:x:27:ubuntu` confirme que cet utilisateur appartient au groupe local `sudo`. Ces droits s’appliquent au système invité. Le rôle `Administrator` sur le nœud Proxmox se vérifie séparément dans les ACL du nœud.

<img width="830" height="154" alt="Compte ubuntu et groupe sudo dans la console de la VM 201" src="https://github.com/user-attachments/assets/6f1dfbf6-5fb5-46e5-950c-fab03c8cd508" />
