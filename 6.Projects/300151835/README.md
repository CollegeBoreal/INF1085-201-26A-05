# Projects — Liza Benhammouche

**INF1085 · 300151835**

## Projet — Inventaire d’une VM Linux

Le script `inventaire.sh` enregistre le système, le nombre de processeurs logiques, la mémoire, les disques et les interfaces réseau. Il peut être exécuté avec un compte utilisateur ordinaire sur une VM Debian ou Ubuntu.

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

L’inventaire est prévu pour la VM **201 (Liza-VM)** du groupe 2. Le cours indique `ubuntu@10.7.236.173` comme cible SSH. La connexion reste à vérifier. Le script utilise les commandes standard `uname`, `hostname`, `nproc`, `free`, `lsblk` et `ip`. Le script écrit d’abord dans un fichier temporaire, puis publie le rapport complet quand toutes les commandes ont réussi. Le nom du rapport peut être passé en argument.

Dans PowerShell, depuis le dossier contenant [inventaire.sh](inventaire.sh), transférer le script puis ouvrir la session SSH.

```powershell
scp .\inventaire.sh ubuntu@10.7.236.173:inventaire.sh
ssh ubuntu@10.7.236.173
```

Dans Ubuntu, vérifier le nom de la machine avec `hostname`, puis lancer les contrôles suivants. Chaque étape dépend du succès de la précédente.

```bash
bash -n inventaire.sh &&
bash inventaire.sh inventaire-300151835.txt &&
test -s inventaire-300151835.txt &&
test "$(grep -c '^=== ' inventaire-300151835.txt)" -eq 5 &&
cat inventaire-300151835.txt
```

La commande `grep -c` doit renvoyer `5`. `cat` affiche le rapport à joindre au devoir. Le rapport attendu contient les sections **Système**, **Processeurs logiques**, **Mémoire**, **Disques** et **Réseau**. L’exécution sur la VM et la capture de ses résultats restent à valider.

## Preuves à joindre pour la VM 201

Joindre le rapport `inventaire-300151835.txt` et une capture du terminal montrant le nom de la machine et les cinq sections.
