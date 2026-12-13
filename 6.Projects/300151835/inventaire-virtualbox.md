# Inventaire local sous VirtualBox

**INF1085 · Liza Benhammouche · 300151835**

Ces mesures proviennent de la VM Ubuntu installée sur mon ordinateur. Les commandes ont été exécutées individuellement. La validation du [script d’inventaire](inventaire.sh) sur la VM 201 du collège reste à faire.

| Vérification | Commande | Résultat observé |
|---|---|---|
| Machine | `hostname` | ubuntu-300151835 |
| Utilisateur | `whoami` | liza |
| Système | `cat /etc/issue` | Ubuntu 24.04.4 LTS |
| Réseau NAT | `ip -br a` | enp0s3, 10.0.2.15/24 |
| Passerelle par défaut | `ip route` | 10.0.2.2 |
| Disque virtuel | `lsblk` | sda, 25 Gio |
| Racine | `df -h /` | /dev/mapper/ubuntu--vg-ubuntu--lv monté sur / |
| Activation SSH | `systemctl is-active ssh.socket` | active |
| Écoute TCP | `ss -ltn` | port 22 en écoute sur IPv4 et IPv6 |

Le disque virtuel contient plusieurs partitions. La racine utilise un volume logique LVM, ce qui explique la différence de capacité entre le disque entier et le système de fichiers monté sur `/`.

Le fichier `/home/liza/inventaire-local.txt` contient le relevé effectué dans Ubuntu. Une connexion SSH depuis un autre ordinateur reste à tester.
