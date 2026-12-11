# 🖥️ Diagnostic matériel — HP ProLiant DL360 G6

| 👤 Identification | Informations |
|---|---|
| Étudiant | Ahmed-Islam Belkacemi |
| Matricule | 300147065 |
| Programme | Techniques des systèmes informatiques |
| Cours | INF1085 — Linux |
| Laboratoire | 1. Diagnostics |

---

## 🎯 Objectifs du laboratoire

- Identifier les composants matériels du serveur.
- Comprendre le fonctionnement des processeurs et des sockets LGA1366.
- Vérifier la mémoire RAM et le démarrage POST.
- Examiner la configuration du BIOS.
- Configurer et vérifier le stockage RAID.

---

## 🔧 Partie 1 — Identification des composants

### 💽 1. Disques durs

Identification des disques utilisés pour le stockage du serveur.

<img src="./images/01-disques.jpeg" width="450">

### 🧠 2. Mémoire RAM

Identification des barrettes de mémoire et de leurs emplacements.

<img src="./images/02-barrettes-ram.webp" width="450">

### ⚙️ 3. Système de refroidissement du processeur

Manipulation du dissipateur thermique permettant le refroidissement du processeur.

<img src="./images/03-dissipateur-cpu.jpeg" width="450">

### 🔌 4. Carte mère

Observation des composants internes et des emplacements des processeurs et de la mémoire.

<img src="./images/04-carte-mere.jpeg" width="450">

---

## 🧪 Partie 2 — Diagnostic matériel

### 🔍 Diagnostic du socket LGA1366

Les broches du socket LGA1366 se trouvent sur la carte mère.

| Problème | Solution envisageable |
|---|---|
| Broches légèrement pliées | Réalignement par une personne qualifiée |
| Broches cassées | Remplacement professionnel du socket |
| Carte mère endommagée | Remplacement de la carte système |
| Processeur suspect | Test individuel dans un socket fonctionnel |
| Erreur mémoire | Vérification des DIMM et de leurs emplacements |

Pour isoler une panne liée au deuxième processeur, une méthode consiste à tester CPU2 seul dans Socket 1 avec une barrette mémoire compatible.

Cette méthode constitue une procédure de diagnostic proposée et non un résultat de test individuel confirmé.

### 🟢 5. Vérification du démarrage POST

Observation du démarrage du serveur avec une configuration de 8 Go de mémoire.

<img src="./images/05-post-8go.jpeg" width="500">

### ⚙️ 6. Vérification dans le BIOS

Accès aux informations matérielles du serveur.

<img src="./images/06-bios-8go.jpeg" width="500">

### 🧠 7. Diagnostic de la mémoire

Observation du diagnostic mémoire effectué pendant le démarrage.

<img src="./images/07-diagnostic-memoire.jpeg" width="500">

### ✅ 8. Configuration avec 64 Go de RAM

Une autre configuration observée dans le BIOS présente 64 Go de mémoire installée.

<img src="./images/08-bios-64go.jpeg" width="500">

---

## 💾 Partie 3 — Configuration du stockage RAID

### 🛠️ 9. Utilitaire de configuration RAID

Accès au menu de configuration du contrôleur HP Smart Array.

<img src="./images/09-menu-raid.jpeg" width="500">

### ⚠️ 10. Avertissement de suppression

L'utilitaire affiche un avertissement concernant la suppression d'un volume logique.

Cette opération peut entraîner la perte des données présentes sur le volume.

<img src="./images/10-avertissement-raid.jpeg" width="500">

### 💾 11. Sauvegarde de la configuration

Vérification de la sauvegarde des paramètres du contrôleur RAID.

<img src="./images/11-configuration-sauvegardee.jpeg" width="500">

### ✅ 12. Vérification du RAID 5

Le contrôleur affiche un volume logique RAID 5 d'environ 273,4 Go avec un état OK.

<img src="./images/12-raid5-etat-ok.jpeg" width="500">

Le RAID 5 répartit les données et la parité entre plusieurs disques. Il permet de tolérer la défaillance d'un disque.

---

## 📊 Résultats observés

| Composant | Résultat |
|---|---|
| 🖥️ Serveur | HP ProLiant DL360 G6 |
| ⚙️ Processeurs | Intel Xeon E5540 à 2,53 GHz |
| 🔌 Socket | LGA1366 |
| 🧠 Mémoire | Configurations observées de 8 et 64 Go |
| 💾 Stockage | Disques SAS |
| 🗄️ Contrôleur | HP Smart Array |
| 📀 Niveau RAID | RAID 5 |
| 📦 Volume logique | 273,4 Go |
| ✅ État du RAID | OK |

---

## 🏁 Conclusion

Ce laboratoire réalisé en groupe a permis de découvrir les composants internes d'un serveur HP ProLiant DL360 G6 et de comprendre les principales méthodes de diagnostic matériel.

Les observations du POST, du BIOS et de la mémoire permettent de mieux comprendre les problèmes de démarrage.

La vérification du volume RAID 5 confirme également le fonctionnement du stockage dans la configuration observée.

---

## 📚 Références

- [Consignes du laboratoire](../README.md)
- [Socket LGA1366](https://fr.wikipedia.org/wiki/LGA_1366)

---

**Ahmed-Islam Belkacemi — 300147065**
