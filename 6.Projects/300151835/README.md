# Projects — Liza Benhammouche

**INF1085 · 300151835**

## Projet — Inventaire d’une VM Linux

Le script `inventaire.sh` enregistre le système, le nombre de processeurs logiques, la mémoire, les disques et les interfaces réseau. Il peut être exécuté avec un compte utilisateur ordinaire sur une VM Debian ou Ubuntu.


## Exécution et validation

L’inventaire est prévu pour la VM **201 (Liza-VM)** du groupe 2. Le cours indique `ubuntu@10.7.236.173` comme cible SSH. La connexion reste à vérifier. Il utilise les commandes standard `uname`, `hostname`, `nproc`, `free`, `lsblk` et `ip`. Le script écrit d’abord dans un fichier temporaire, puis publie le rapport complet quand toutes les commandes ont réussi. Le nom du rapport peut être passé en argument.

Depuis le dossier qui contient `inventaire.sh`, dans Ubuntu sur la VM 201, exécuter les commandes ci-dessous.

```bash
bash -n inventaire.sh
bash inventaire.sh inventaire-300151835.txt
test -s inventaire-300151835.txt
grep -c '^=== ' inventaire-300151835.txt
cat inventaire-300151835.txt
```

La commande `grep -c` doit afficher `5`. `cat` affiche le rapport à joindre au devoir. Le rapport attendu contient les sections **Système**, **Processeurs logiques**, **Mémoire**, **Disques** et **Réseau**. L’exécution sur la VM et la capture de ses résultats restent à valider.

## Captures

Après le laboratoire, ajouter les preuves dans `images/` et adapter le nom dans ce lien exemple.

`![Résultat du laboratoire](images/verification.png)`
