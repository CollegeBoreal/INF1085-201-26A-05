#!/bin/bash
# =====================================================================
#  sauvegarde.sh : sauvegarde du site et de la configuration TechNord
#  Installé dans /usr/local/bin, lancé par cron chaque nuit à 2 h.
#  Garde les 7 dernières sauvegardes (une semaine).
# =====================================================================
set -euo pipefail

DESTINATION="/var/backups/technord"
JOURNAL="/var/log/technord/sauvegarde.log"
A_GARDER=7
DATE=$(date +%Y-%m-%d_%H%M%S)
ARCHIVE="$DESTINATION/technord_$DATE.tar.gz"

# Ce qu'on sauvegarde : le site, la config Nginx, le certificat,
# la sécurité (SSH, fail2ban) et les tâches cron.
A_SAUVEGARDER=(
    /var/www/technord
    /etc/nginx/sites-available/technord
    /etc/ssl/technord
    /etc/ssh/sshd_config.d/99-technord.conf
    /etc/fail2ban/jail.local
    /etc/cron.d/technord
)

journal() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') [sauvegarde] $*" | tee -a "$JOURNAL"
}

if [ "$(id -u)" -ne 0 ]; then
    echo "Ce script doit être lancé avec sudo." >&2
    exit 1
fi

mkdir -p "$DESTINATION" "$(dirname "$JOURNAL")"
chmod 700 "$DESTINATION"          # seul root lit les sauvegardes (clé privée TLS)

journal "Début de la sauvegarde -> $ARCHIVE"

# Archive compressée (les chemins sont stockés sans le / initial)
if tar -czf "$ARCHIVE" "${A_SAUVEGARDER[@]}" 2>/dev/null; then
    chmod 600 "$ARCHIVE"
    TAILLE=$(du -h "$ARCHIVE" | cut -f1)
    NB_FICHIERS=$(tar -tzf "$ARCHIVE" | grep -vc '/$')
    journal "OK : $NB_FICHIERS fichiers, $TAILLE"
else
    journal "ERREUR : la sauvegarde a échoué"
    rm -f "$ARCHIVE"
    exit 2
fi

# Rotation : ne garder que les $A_GARDER plus récentes
ls -1t "$DESTINATION"/technord_*.tar.gz | tail -n +$((A_GARDER + 1)) | while read -r ancienne; do
    rm -f "$ancienne"
    journal "Ancienne sauvegarde supprimée : $(basename "$ancienne")"
done

journal "Fin. Sauvegardes conservées : $(ls -1 "$DESTINATION"/technord_*.tar.gz | wc -l)"
