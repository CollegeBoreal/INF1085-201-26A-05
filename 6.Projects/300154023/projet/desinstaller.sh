#!/usr/bin/env bash
# ==================================================================
#  desinstaller.sh  —  Sentinelle 175
#  Retire le tableau de bord, les scripts et les timers, et remet le
#  site Nginx par défaut. Par prudence, on conserve :
#    - le pare-feu UFW (désactiver à la main : sudo ufw disable)
#    - les sauvegardes dans /var/backups/sentinelle
#    - les paquets installés (nginx, ufw, fail2ban, jq)
#
#  Utilisation :   sudo bash desinstaller.sh
# ==================================================================
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Ce script doit être lancé avec sudo :  sudo bash desinstaller.sh" >&2
    exit 1
fi

systemctl disable --now sentinelle-collecte.timer sentinelle-sauvegarde.timer 2>/dev/null || true
rm -f /etc/systemd/system/sentinelle-collecte.{service,timer} \
      /etc/systemd/system/sentinelle-sauvegarde.{service,timer}
systemctl daemon-reload

rm -f /usr/local/bin/sentinelle-collecte /usr/local/bin/sentinelle-sauvegarde
rm -rf /var/www/sentinelle /var/lib/sentinelle

rm -f /etc/nginx/sites-enabled/sentinelle /etc/nginx/sites-available/sentinelle \
      /etc/nginx/snippets/sentinelle-entetes.conf
if [[ -e /etc/nginx/sites-available/default ]]; then
    ln -sfn /etc/nginx/sites-available/default /etc/nginx/sites-enabled/default
fi
nginx -t -q && systemctl reload nginx

rm -f /etc/fail2ban/jail.d/sentinelle.local /etc/fail2ban/fail2ban.d/sentinelle.local
systemctl restart fail2ban || true

echo "Sentinelle 175 désinstallée (UFW et sauvegardes conservés)."
