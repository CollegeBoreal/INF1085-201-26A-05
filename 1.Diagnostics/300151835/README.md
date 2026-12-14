# Diagnostics — Liza Benhammouche

**INF1085 · 300151835**

## Observations au laboratoire

### Démarrage du serveur HP ProLiant

Le BIOS P64 détecte deux Intel Xeon E5540 à 2,53 GHz, huit cœurs actifs et 16 Go de mémoire. Le code **1615** signale une alimentation débranchée ou défaillante dans la baie 1. Ce message justifie de vérifier l’alimentation avant de conclure à une panne du processeur.

<img width="530" alt="Écran du POST avec les deux Xeon et le code 1615" src="https://github.com/user-attachments/assets/0b55aa4b-7358-4a7a-9f5f-35f9207a992c" />

### Inspection du châssis

La vue d’ensemble montre les emplacements DIMM de part et d’autre des dissipateurs et la rangée de ventilateurs. Le module photographié séparément porte la mention « 512 MB ». Cette indication concerne le module seul.

| Châssis ouvert | Détail du module |
| --- | --- |
| <img width="360" alt="Carte mère et emplacements DIMM du serveur" src="https://github.com/user-attachments/assets/122ed96e-fe94-41f1-b929-0312da2d8049" /> | <img width="360" alt="Module marqué 512 MB" src="https://github.com/user-attachments/assets/9ec8f0db-9118-4729-9682-4d4cd2204fbf" /> |

### Diagnostic mémoire du BIOS

Sur cet écran, le BIOS affiche quatre modules de 16 384 Mo associés à PROC 1, soit **65 536 Mo configurés (64 Gio)**. Les emplacements de PROC 2 apparaissent vides. La capacité diffère des 16 Go affichés au démarrage sur la première photo. Le test est en cours et son résultat final reste à confirmer.

<img width="800" alt="Test mémoire en cours avec quatre modules de 16 384 Mo" src="https://github.com/user-attachments/assets/9b656053-0519-42cd-96d0-4adef47cfb62" />

## Relevé du serveur en fonctionnement

Sur `server198`, le résumé Proxmox affiche deux sockets équipés de processeurs Intel Xeon E5540 à 2,53 GHz, huit processeurs logiques visibles, 62,79 Gio de RAM et un démarrage en mode Legacy BIOS. Le serveur répond et héberge la VM 201.

Ce relevé décrit la configuration en service. Le test POST avec chaque processeur séparément reste à documenter.

<img width="1361" height="516" alt="Résumé Proxmox de server198, processeurs et mémoire" src="https://github.com/user-attachments/assets/8a0f50f0-2433-4a3a-be9e-64a09db58499" />

## Partitionnement des disques de server198

Dans **Proxmox → server198 → Disks**, les deux disques affichent **GPT → Yes**. Les tailles ci-dessous reprennent les unités décimales affichées par Proxmox.

| Disque | Capacité | Partitions observées |
| --- | ---: | --- |
| `/dev/sda` | 293,56 Go | `sda1` pour le démarrage BIOS (1,03 Mo), `sda2` pour EFI (1,07 Go) et `sda3` pour LVM (292,49 Go) |
| `/dev/nvme0n1` | 1,02 To | `nvme0n1p1` pour LVM (1,02 To) |

<img width="540" height="179" alt="Tables GPT et partitions des disques du nœud server198" src="https://github.com/user-attachments/assets/1a4f8941-3186-4241-b1d4-10387a5efcef" />

La capture montre le partitionnement après installation. La colonne **Usage** indique que LVM utilise deux partitions. Pour connaître le système de fichiers de chaque volume logique, on peut exécuter `lsblk -f` sur l’hôte. Le [rapport de stockage](../../5.Storage/300151835/README.md) présente séparément les partitions et les points de montage dans la VM 201.

## Test comparatif à réaliser au laboratoire

1. Relever les voyants et messages du HP ProLiant DL360 G6. Noter s’il passe le POST, le test automatique au démarrage.
2. Avec le professeur, couper l’alimentation avant toute manipulation. Vérifier une configuration de référence qui démarre avec un processeur et un module mémoire dans le premier socket.
3. Tester CPU2 seul dans ce même socket avec le même module mémoire. Si le POST réussit, examiner le deuxième socket et son circuit mémoire. Si le POST échoue avec CPU2 mais réussit avec le processeur de référence, CPU2 devient le suspect principal.

| Observation | Résultat |
| --- | --- |
| Code de diagnostic au démarrage | 1615 — alimentation de la baie 1 à vérifier |
| POST de référence | À relever |
| POST avec CPU2 | À relever |

## Conclusion du diagnostic à distance

Au moment du relevé, le serveur avait terminé son démarrage. Proxmox détectait les deux sockets et hébergeait la [VM 201](../../3.VMs/300151835/README.md). La cause de la panne initiale reste indéterminée. Pour isoler un défaut du processeur ou du socket, il faut comparer les résultats du POST dans les mêmes conditions.

## Interpréter le diagnostic

| Résultat du test comparatif | Conclusion |
| --- | --- |
| Les deux processeurs passent le POST dans le premier socket. | Tester le deuxième socket et la mémoire qui lui est associée. |
| Seul le processeur de référence passe le POST dans le premier socket. | CPU2 est la cause la plus probable. |
| Les deux processeurs échouent dans le premier socket. | Reprendre la configuration de référence et vérifier l’alimentation, la mémoire et la carte système avant de conclure. |

Un voyant CPU oriente le diagnostic vers le processeur ou son socket. Un code mémoire oriente d’abord le diagnostic vers le module DIMM, son emplacement ou le circuit mémoire.

## Décision selon l’état du socket

Si les deux processeurs réussissent le test isolé, inspecter le socket 2 avec le professeur. Pour quelques broches légèrement pliées, faire évaluer la possibilité de les réaligner. Si des broches sont cassées ou si le support est fissuré, comparer le coût du remplacement spécialisé du socket LGA1366 à celui d’une carte système compatible. Sur le DL360 G6, le [cours](../README.md) privilégie généralement le remplacement de la carte.
