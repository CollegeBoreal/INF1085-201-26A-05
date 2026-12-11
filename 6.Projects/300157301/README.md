# VIGIE-LINUX
### Projet de surveillance et d'information système sous Linux
    ABDENOUR MEHANI 300157301
## 1. Présentation du projet

Vigie-Linux est un projet réalisé dans le cadre du cours **INF1085 – Administration Linux** au Collège Boréal.

Il consiste à développer des scripts Bash permettant de consulter les informations importantes d'une machine Linux et de surveiller l'utilisation de son espace disque.

L'objectif est de faciliter le suivi de l'état du système et de conserver des traces des vérifications effectuées.

## 2. Objectifs du projet

- Découvrir et utiliser les commandes d'administration Linux.
- Automatiser certaines vérifications à l'aide de scripts Bash.
- Surveiller l'utilisation de l'espace disque.
- Enregistrer les résultats dans des fichiers journaux.
- Organiser les fichiers d'un projet Linux.

## 3. Fonctionnalités

Le projet comprend deux scripts principaux :

**Script 1 : Informations système (`infos-systeme.sh`)**

Ce script permet d'afficher :
- Le nom de la machine.
- La date et l'heure.
- Les informations du système.
- L'utilisation de la mémoire RAM.
- L'espace disque disponible.
- Le nom de l'utilisateur connecté.

**Script 2 : Surveillance du disque (`surveillance-disque.sh`)**

Ce script permet de :
- Vérifier le pourcentage d'utilisation du disque.
- Comparer cette utilisation à un seuil fixé à 80 %.
- Afficher un message d'état ou une alerte.
- Enregistrer le résultat dans un fichier journal.

## 4. Organisation du projet

```text
vigie-linux/
├── README.md
├── docs/
├── images/
├── logs/
│   ├── rapport-systeme.txt
│   └── alertes-disque.log
└── scripts/
    ├── infos-systeme.sh
    └── surveillance-disque.sh
```

- `scripts/` : contient les scripts Bash.
- `logs/` : contient les rapports et les journaux.
- `docs/` : destiné à la documentation complémentaire.
- `images/` : contient les captures d'écran du projet.

## 5. Environnement utilisé

- Système d'exploitation : Ubuntu 24.04.5 LTS.
- Langage de script : Bash.
- Gestion des fichiers : commandes Linux.
- Outils : Git et Python 3.
- Environnement : machine virtuelle Linux.

## 6. Exécution du projet

Pour afficher les informations système :

```bash
./scripts/infos-systeme.sh
```

Pour lancer la surveillance du disque :

```bash
./scripts/surveillance-disque.sh
```

Les résultats des vérifications sont enregistrés dans le dossier `logs/`.

## 7. Résultats obtenus

Les deux scripts ont été exécutés sur la machine virtuelle Ubuntu.

Le script d'informations système affiche correctement les renseignements sur la machine, la mémoire RAM et l'espace disque.

Le script de surveillance vérifie l'utilisation du disque et compare le résultat au seuil de 80 %. Lors des tests effectués, l'utilisation était inférieure à ce seuil et le message indiquait que l'espace disque était suffisant.

Les résultats sont conservés dans les fichiers journaux afin de pouvoir consulter les vérifications réalisées.

## 8. Captures d'écran

Les captures suivantes présentent les différentes étapes et les résultats du projet.

### Capture 1

![Capture 1](images/capture-01.png)

### Capture 2

![Capture 2](images/capture-02.png)

### Capture 3

![Capture 3](images/capture-03.png)

### Capture 4

![Capture 4](images/capture-04.png)

### Capture 5

![Capture 5](images/capture-05.png)

---

**Projet : Vigie-Linux**  
**Cours : INF1085 – Administration Linux**  
**Collège Boréal**