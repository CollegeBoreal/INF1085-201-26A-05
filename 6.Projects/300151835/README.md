# Projects — Liza Benhammouche

**INF1085 · 300151835**

## Projet — Inventaire d’une VM Linux

Le script `inventaire.sh` enregistre le système, le nombre de processeurs logiques, la mémoire, les disques et les interfaces réseau. Il peut être exécuté avec un compte utilisateur ordinaire sur une VM Debian ou Ubuntu.

## Vérifier le projet sur la VM 201

Depuis le réseau du collège, avec la clé privée correspondant à la clé du cours, exécuter cette commande pour lire le rapport existant dans le répertoire personnel du compte `ubuntu`.

```bash
ssh ubuntu@10.7.236.173 'cat ~/inventaire-statique.txt'
```

Dans la console de la VM, j’ai vérifié le nom d’hôte `ubuntu-300151835`, la passerelle `10.7.237.1`, les permissions du fichier `authorized_keys` et les cinq sections du rapport. Le [test depuis server198](../../3.VMs/300151835/README.md) confirme la réponse du service SSH. La lecture du rapport à distance avec la clé du cours reste à confirmer.

<img width="753" height="178" alt="Compte ubuntu, route par défaut, permissions SSH et contrôle des cinq sections" src="https://github.com/user-attachments/assets/08e7c97a-67e3-419c-bafa-db162553c256" />

## Exécution locale sous VirtualBox

Le 13 décembre 2026, `bash -n inventaire.sh` a validé la syntaxe. Le script a créé `inventaire-300151835.txt` sur `ubuntu-300151835`. Le test `test -s` a confirmé que le rapport contenait des données et `grep -c '^=== '` a compté les **5 sections attendues**.

Le rapport indique un processeur logique, 1,9 Gio de mémoire et un disque de 25 Gio. La partition `sda3` de 23 Gio contient le volume logique de 11,5 Gio monté sur `/`. L’interface `enp0s3` utilise `10.0.2.15/24` en mode NAT.

[Transcription du rapport](inventaire-virtualbox-300151835.txt) · [Vérifications réseau et SSH](inventaire-virtualbox.md)

![Exécution du script et cinq sections du rapport sous VirtualBox](inventaire-virtualbox-300151835.png)

## Tests sous Linux hors VM

| Vérification | Résultat observé |
|---|---|
| `bash -n inventaire.sh` | Syntaxe valide (code 0) |
| Exécution sans accès à `/sys/dev/block` | Arrêt à la commande `lsblk` (code 1) |
| Même essai avec un rapport existant | Rapport initial conservé et fichier temporaire supprimé |

## Exécution et validation sur la VM 201

Le 13 décembre 2026 à 22 h 23 à Toronto, le script [inventaire.sh](inventaire.sh) a été exécuté depuis la console noVNC de **201 (Liza-VM)**. Le rapport utilise l’heure UTC du 14 décembre à 03 h 23. La VM utilisait une adresse DHCP et son service SSH était inactif.

### Vérifications

```bash
bash -n inventaire.sh && bash inventaire.sh
f=inventaire-300151835.txt
test -s "$f" && grep -c '^=== ' "$f" && cat "$f"
```

La vérification de syntaxe a réussi. Le script a créé un fichier non vide et `grep` a compté **5 sections**.

| Section | Résultat sur Proxmox |
| --- | --- |
| Système | ubuntu-300151835, Linux 6.8.0-155-generic x86_64 |
| Processeurs logiques | 2 |
| Mémoire | 3,8 Gio de RAM et 3,1 Gio de swap |
| Disques | sda de 40 Gio et sdb de 32 Gio. Le volume logique de 15 Gio sur sdb3 héberge la racine. |
| Réseau | ens18 active avec 10.7.237.39/23 |

[Transcription du rapport de la VM 201](inventaire-300151835.txt) · [Vérifications après démarrage](../../3.VMs/300151835/README.md)

<img width="730" height="578" alt="Exécution de l’inventaire sur la VM 201 et cinq sections du rapport" src="https://github.com/user-attachments/assets/27b49086-0a81-4696-8d2e-de60af71d1c7" />

## Second inventaire après configuration du réseau

Le 13 décembre à 23 h à Toronto (14 décembre à 04 h UTC), j’ai relancé le script dans la VM 201. Le nom de fichier passé en argument permet de conserver le premier relevé.

```bash
f=inventaire-statique.txt
test ! -e "$f" && bash inventaire.sh "$f" && cat "$f"
systemctl is-active ssh
```

| Vérification | Premier relevé | Second relevé |
| --- | --- | --- |
| Adresse IPv4 de `ens18` | `10.7.237.39/23` (DHCP) | `10.7.236.173/23` (statique) |
| État du service SSH vérifié séparément | Inactif | Actif |
| Racine `/` | Volume logique de 15 Gio sur `sdb3` | Même volume sur `sdb3` |

Le second relevé montre aussi un volume logique de 19 Gio sur `sda3` sans point de montage. Les deux disques de 40 et 32 Gio restent visibles. Le contrôle de SSH confirme que le service fonctionne dans Ubuntu. La connexion depuis un autre poste reste à tester.

<img width="795" height="714" alt="Inventaire de la VM 201 avec adresse statique et contrôle local du service SSH" src="https://github.com/user-attachments/assets/d257391f-d560-4f16-93d7-797a525046fc" />
