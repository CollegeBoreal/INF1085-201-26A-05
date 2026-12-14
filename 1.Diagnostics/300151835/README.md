# Diagnostics — Liza Benhammouche

**INF1085 · 300151835**

## Relevé du serveur en fonctionnement

Sur `server198`, le résumé Proxmox affiche deux sockets équipés de processeurs Intel Xeon E5540 à 2,53 GHz, huit processeurs logiques visibles, 62,79 Gio de RAM et un démarrage en mode Legacy BIOS. Le serveur répond et héberge la VM 201.

Ce relevé décrit la configuration en service. Les voyants et le test POST avec chaque processeur séparément restent à relever sur le serveur physique.

<img width="1361" height="516" alt="Résumé Proxmox de server198, processeurs et mémoire" src="https://github.com/user-attachments/assets/8a0f50f0-2433-4a3a-be9e-64a09db58499" />

## Test comparatif à réaliser au laboratoire

1. Relever les voyants et messages du HP ProLiant DL360 G6. Noter s’il passe le POST, le test automatique au démarrage.
2. Avec le professeur, couper l’alimentation avant toute manipulation. Vérifier une configuration de référence qui démarre avec un processeur et un module mémoire dans le premier socket.
3. Tester CPU2 seul dans ce même socket avec le même module mémoire. Si le POST réussit, examiner le deuxième socket et son circuit mémoire. Si le POST échoue avec CPU2 mais réussit avec le processeur de référence, CPU2 devient le suspect principal.

| Observation | Résultat |
| --- | --- |
| Voyants ou code de diagnostic | À relever |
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
