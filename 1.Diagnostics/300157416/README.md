# 🔌 Diagnostics : le serveur ne démarre pas

> **Étudiant :** 300157416 (lounisyounes) · Groupe 4
> **Serveur étudié :** `server56` (10.7.236.200), HP ProLiant du rack 2 

## 📑 Table des matières
- [🎯 Objectif](#-objectif)
- [🧠 Rappel : pourquoi un serveur ne démarre pas](#-rappel--pourquoi-un-serveur-ne-démarre-pas)
- [🔍 Méthode de diagnostic : éliminer les causes une par une](#-méthode-de-diagnostic--éliminer-les-causes-une-par-une)
- [🩺 Symptômes et causes probables](#-symptômes-et-causes-probables)
- [💰 Réparer ou remplacer ?](#-réparer-ou-remplacer-)
- [✅ Vérification après réparation : le serveur de mon groupe](#-vérification-après-réparation--le-serveur-de-mon-groupe)
- [📋 Bilan de santé](#-bilan-de-santé)
- [📚 Ce que j'ai appris](#-ce-que-jai-appris)

## 🎯 Objectif

1. Comprendre comment diagnostiquer un serveur HP ProLiant qui **ne passe pas le POST** (*Power-On Self-Test*) après une intervention sur un processeur.
2. Savoir **vérifier depuis Linux** qu'un serveur réparé détecte bien tout son matériel : les 2 processeurs, toute la mémoire, les disques et le réseau.

## 🧠 Rappel : pourquoi un serveur ne démarre pas

Un ProLiant de la génération G6/G7 a **deux sockets LGA1366** (Intel Xeon série 5500/5600). Chaque processeur a **son propre contrôleur mémoire** et ses propres emplacements de barrettes (DIMM).

```text
            ┌──────────── Carte système ────────────┐
            │  Socket 1 (CPU1)        Socket 2 (CPU2)│
            │   ├─ canal 0 : DIMM      ├─ canal 0    │
            │   ├─ canal 1 : DIMM      ├─ canal 1    │
            │   └─ canal 2 : DIMM      └─ canal 2    │
            └────────────────────────────────────────┘
```

Conséquences pratiques :
- Le **socket LGA1366** a ses **broches sur la carte mère**. Une seule broche pliée peut couper un canal mémoire, ou empêcher le processeur de démarrer.
- Si le **CPU2** ne fonctionne pas, les **barrettes de CPU2** ne sont pas vues non plus.
- Le serveur refuse de démarrer sans processeur dans le **socket 1**, et sans au moins une barrette dans un emplacement de **CPU1**.

## 🔍 Méthode de diagnostic : éliminer les causes une par une

Le principe : **ne changer qu'une seule chose à la fois**, pour savoir exactement ce qui a réglé ou causé le problème.

```mermaid
flowchart TD
    A["Le serveur ne démarre pas<br/>après l'installation du CPU2"] --> B{"Démarre avec CPU1 seul<br/>+ 1 DIMM sur CPU1 ?"}
    B -- Non --> B1["Problème de base :<br/>alimentation, CPU1,<br/>socket 1 ou carte système"]
    B -- Oui --> C["Retirer CPU2,<br/>le mettre SEUL dans le socket 1<br/>+ 1 DIMM dans le 1er emplacement de CPU1"]
    C --> D{"POST ?"}
    D -- Non --> D1["❌ CPU2 défectueux<br/>→ remplacer le processeur"]
    D -- Oui --> E["✅ CPU2 est bon<br/>→ le problème vient du socket 2<br/>ou de ses emplacements mémoire"]
    E --> F["Inspecter le socket 2 à la loupe<br/>avec un bon éclairage"]
    F --> G{"Broches ?"}
    G -- "1 ou 2 légèrement pliées" --> H["Cas 1 : redresser<br/>(aiguille fine, pince de précision)"]
    G -- "cassées, arrachées,<br/>plastique abîmé" --> I["Cas 2 et 3 : socket<br/>ou carte système à remplacer"]
    E --> J["Vérifier aussi les DIMM de CPU2 :<br/>bons emplacements ? barrettes identiques ?"]
```

Le test **« CPU2 seul dans le socket 1 »** est le plus rentable : en une seule manipulation, il dit si le problème vient **du processeur** ou **du socket**, ce qui élimine environ la moitié des causes possibles.

## 🩺 Symptômes et causes probables

| Symptôme observé | Cause probable | Première action |
|-|-|-|
| Écran noir, ventilateurs à 100 % | Socket 2 ou CPU2 | Test « CPU2 seul dans le socket 1 » |
| Voyant rouge « CPU » sur le panneau avant (Systems Insight Display) | CPU2 défectueux ou mal installé | Réinstaller le CPU, vérifier la pâte thermique et le dissipateur |
| Bips au démarrage, erreur mémoire | DIMM dans un mauvais emplacement, ou barrette défectueuse | Revoir l'ordre de remplissage des DIMM indiqué sur le capot |
| Démarre puis s'éteint aussitôt | Alimentation ou court-circuit au niveau du socket | Tester avec une seule alimentation, retirer CPU2 |
| Démarre, mais Linux ne voit qu'un processeur | Broches du socket 2, ou paramètre de démarrage (`acpi=off`) | `lscpu` → `Socket(s)`, et vérifier `/proc/cmdline` |

> 💡 Pendant le démarrage, le journal **IML** (*Integrated Management Log*) et l'iLO gardent la trace des erreurs matérielles. C'est la première chose à consulter quand l'écran reste noir.

## 💰 Réparer ou remplacer ?

| Cas | Situation | Coût | Mon avis |
|-|-|-|-|
| 1️⃣ | Quelques broches légèrement pliées | 0 $ | ✅ À tenter en premier, avec beaucoup de patience et un bon éclairage |
| 2️⃣ | Socket endommagé (broches cassées, plastique abîmé) | Station de reflow BGA, socket neuf, expérience | ❌ Coûte plus cher que le serveur lui-même |
| 3️⃣ | Remplacer la carte système | Carte usagée, peu chère | ✅ La meilleure solution pour un serveur de plus de 10 ans |

Pour un serveur de laboratoire de cette génération, je choisirais dans l'ordre : **redresser les broches** si elles sont seulement pliées, sinon **changer la carte système**. Je ne remplacerais jamais le socket.

## ✅ Vérification après réparation : le serveur de mon groupe

Quand un serveur réparé redémarre, il faut **prouver** que tout le matériel est revenu. J'ai fait cette vérification sur le serveur de mon groupe (`server56`), qui fonctionne sous Proxmox, avec mon compte personnel `B300157416` et sans les droits root. Toutes les commandes lisent seulement des informations : elles ne modifient rien.

### 1. Identification et processeurs

```bash
cat /sys/class/dmi/id/sys_vendor /sys/class/dmi/id/product_name
cat /sys/class/dmi/id/bios_version /sys/class/dmi/id/bios_date
uptime -p
lscpu | grep -E "^CPU\(s\)|Model name|Socket|Core\(s\)|Thread|NUMA node[0-9]"
```

![Identification et processeurs](images/01-identification-cpu.png)

| Information | Valeur | Ce que ça prouve |
|-|-|-|
| Modèle | **HP ProLiant DL360 G7** | Le serveur de notre emplacement est un G7, même famille de socket LGA1366 que le G6 |
| BIOS | P68 du 07/02/2013 | Version de la ROM système |
| `Socket(s)` | **2** | ✅ Les **deux** processeurs sont détectés |
| Modèle | 2 × Xeon E5540 à 2,53 GHz, 4 cœurs, 2 threads par cœur | 2 × 4 × 2 = **16 CPU logiques** |
| `NUMA node1` | CPU 1, 3, 5, … 15 | ✅ Le **socket 2** fonctionne et a sa propre mémoire |
| Allumé depuis | 5 semaines | Le serveur est stable |

### 2. Mémoire : les deux contrôleurs et toutes les barrettes

Le pilote **EDAC** (*Error Detection And Correction*) du noyau suit chaque contrôleur mémoire et compte les erreurs **ECC** :

```bash
cd /sys/devices/system/edac/mc
for m in mc0 mc1; do
  echo "$m : $(cat $m/size_mb) Mo, corrigées=$(cat $m/ce_count), non corrigées=$(cat $m/ue_count)"
done
for x in mc*/dimm*; do echo "$(cat $x/dimm_label) $(cat $x/size) Mo $(cat $x/dimm_mem_type)"; done
```

![Mémoire et EDAC](images/02-memoire-edac.png)

- `mc0` (CPU1) et `mc1` (CPU2) sont tous les deux présents, avec **32 Go chacun** : la mémoire du socket 2 est bien vue.
- **8 barrettes de 8 Go** DDR3 *Registered* (ECC), soit **64 Go** au total. `free -h` affiche 62 Gi, car une partie est réservée au matériel.
- **0 erreur corrigée et 0 erreur non corrigée** après 5 semaines de fonctionnement : les barrettes et les sockets sont sains.
- Remarque : sur chaque processeur, le **canal 0 a 2 barrettes**, alors que les canaux 1 et 2 n'en ont qu'une. Ça fonctionne, mais une répartition **identique sur les 3 canaux** est recommandée pour les meilleures performances mémoire.

### 3. Températures, disques et cartes

```bash
bash temperatures.sh      # lit /sys/class/hwmon/hwmon3 et hwmon4 (coretemp)
lsblk -d -o NAME,SIZE,MODEL,ROTA,TRAN
lspci | grep -iE "raid|nvme|ethernet|vga"
```

![Températures, disques et PCI](images/03-temperatures-disques-pci.png)

| Élément | Résultat | Interprétation |
|-|-|-|
| Température des cœurs, CPU1 et CPU2 | 40 à 49 °C (critique : 97 °C) | ✅ Les dissipateurs et la pâte thermique sont bien posés sur les deux processeurs |
| `sda` 273,4 Go, `LOGICAL VOLUME`, SAS | Volume RAID du contrôleur **Smart Array** | ✅ Disques système vus à travers le contrôleur RAID |
| `nvme0n1` 953,9 Go SK hynix PC811 | SSD NVMe vu sur le bus PCIe (06:00.0) | ✅ Le disque ajouté pour le devoir 5.Storage est détecté |
| 4 × Broadcom BCM5709 | 4 ports réseau gigabit intégrés | ✅ Réseau complet |
| ATI ES1000 | Carte graphique intégrée | Raison du paramètre `nomodeset` (voir le devoir 2.Proxmox) |

## 📋 Bilan de santé

| Vérification | État |
|-|-|
| 2 processeurs détectés | ✅ |
| Mémoire des 2 sockets (2 × 32 Go) | ✅ |
| Erreurs mémoire ECC | ✅ aucune |
| Températures | ✅ normales |
| RAID + NVMe | ✅ |
| Réseau (4 ports) | ✅ |

👉 Si le CPU2 ou le socket 2 avait encore un problème, on le verrait tout de suite dans ces commandes : `Socket(s): 1`, absence de `NUMA node1` et de `mc1`, seulement 32 Go de mémoire, ou des erreurs dans `ce_count`/`ue_count`.

## 📚 Ce que j'ai appris
- Un diagnostic matériel efficace se fait **par élimination**, en ne changeant qu'**un seul élément à la fois**.
- Sur une plateforme à deux sockets, chaque processeur possède **sa propre mémoire**. Un socket défectueux fait donc aussi « disparaître » des barrettes.
- Avant de réparer, il faut **comparer le coût** de la réparation à la **valeur** du matériel.
- Linux permet de **vérifier un serveur sans l'ouvrir** et sans root : `lscpu`, `/sys/class/dmi`, **EDAC**, `hwmon`, `lsblk`, `lspci`.
