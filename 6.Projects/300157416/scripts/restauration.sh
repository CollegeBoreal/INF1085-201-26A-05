#!/bin/bash
# =====================================================================
#  restauration.sh : remet le site TechNord à partir d'une sauvegarde
#  Usage : sudo restauration.sh [archive.tar.gz]
#          (sans argument : la sauvegarde la plus récente)
#  Ne restaure que le site (/var/www/technord), puis recharge Nginx.
# =====================================================================
set -euo pipefail

DESTINATION="/var/backups/technord"
JOURNAL="/var/log/technord/sauvegarde.log"

if [ "$(id -u)" -ne 0 ]; then
    echo "Ce script doit être lancé avec sudo." >&2
    exit 1
fi

ARCHIVE="${1:-$(ls -1t "$DESTINATION"/technord_*.tar.gz 2>/dev/null | head -1)}"
if [ -z "$ARCHIVE" ] || [ ! -f "$ARCHIVE" ]; then
    echo "Aucune sauvegarde trouvée dans $DESTINATION" >&2
    exit 2
fi

echo "$(date '+%Y-%m-%d %H:%M:%S') [restauration] Restauration du site depuis $(basename "$ARCHIVE")" | tee -a "$JOURNAL"

# Extraction du site seulement, à sa place d'origine (-C /)
tar -xzf "$ARCHIVE" -C / var/www/technord

# Remettre les bons droits (groupe webdev, bit setgid sur les dossiers)
chown -R root:webdev /var/www/technord
find /var/www/technord -type d -exec chmod 2775 {} +
find /var/www/technord -type f -exec chmod 664 {} +

nginx -t -q && systemctl reload nginx
echo "$(date '+%Y-%m-%d %H:%M:%S') [restauration] Terminé : $(find /var/www/technord -type f | wc -l) fichiers en place" | tee -a "$JOURNAL"
