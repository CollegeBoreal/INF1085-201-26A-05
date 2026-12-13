#!/usr/bin/env bash
# ==================================================================
#  install.sh  —  Sentinelle 175
#  Déploie le portail d'état et de sécurité sur Ubuntu Server 24.04 :
#  Nginx + tableau de bord, collecteur et sauvegarde (timers systemd),
#  pare-feu UFW, Fail2ban. Peut être relancé sans risque (idempotent).
#
#  Utilisation :   sudo bash install.sh
# ==================================================================
set -euo pipefail

ICI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WEB=/var/www/sentinelle

etape()  { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
ok()     { printf '    \033[32m[OK]\033[0m %s\n' "$*"; }
erreur() { printf '    \033[31m[ERREUR]\033[0m %s\n' "$*" >&2; }

if [[ $EUID -ne 0 ]]; then
    erreur "Ce script doit être lancé avec sudo :  sudo bash install.sh"
    exit 1
fi
if ! grep -qE '^ID=ubuntu' /etc/os-release; then
    erreur "Système non pris en charge (Ubuntu Server attendu)."
    exit 1
fi

# ------------------------------------------------------------------
etape "1/7  Installation des paquets"
# ------------------------------------------------------------------
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a
JOURNAL=/var/log/sentinelle-install.log
if ! { apt-get update -q && apt-get install -y -q nginx ufw fail2ban python3-systemd jq curl; } >"$JOURNAL" 2>&1; then
    erreur "échec d'apt : voir $JOURNAL"
    tail -n 15 "$JOURNAL" >&2
    exit 1
fi
ok "nginx, ufw, fail2ban, jq, curl installés (détails : $JOURNAL)"

# ------------------------------------------------------------------
etape "2/7  Copie des scripts et du site web"
# ------------------------------------------------------------------
install -m 755 "$ICI/bin/sentinelle-collecte"   /usr/local/bin/sentinelle-collecte
install -m 755 "$ICI/bin/sentinelle-sauvegarde" /usr/local/bin/sentinelle-sauvegarde
install -d -m 755 "$WEB" /var/lib/sentinelle
install -d -m 700 /var/backups/sentinelle
install -m 644 "$ICI"/web/index.html "$ICI"/web/style.css "$ICI"/web/app.js "$ICI"/web/favicon.svg "$WEB"/
ok "scripts dans /usr/local/bin, site dans $WEB"

# ------------------------------------------------------------------
etape "3/7  Configuration de Nginx"
# ------------------------------------------------------------------
install -m 644 "$ICI/config/sentinelle-entetes.conf" /etc/nginx/snippets/sentinelle-entetes.conf
install -m 644 "$ICI/config/nginx-sentinelle.conf"   /etc/nginx/sites-available/sentinelle
ln -sfn /etc/nginx/sites-available/sentinelle /etc/nginx/sites-enabled/sentinelle
rm -f /etc/nginx/sites-enabled/default
nginx -t -q
systemctl enable --now nginx >/dev/null 2>&1
systemctl reload nginx
ok "site « sentinelle » actif sur le port 80 (site « default » désactivé)"

# ------------------------------------------------------------------
etape "4/7  Pare-feu UFW"
# ------------------------------------------------------------------
# L'ordre est important : autoriser SSH AVANT d'activer le pare-feu,
# sinon la session SSH en cours serait coupée.
ufw allow 22/tcp comment 'SSH administration' >/dev/null
ufw allow 80/tcp comment 'HTTP Sentinelle'     >/dev/null
ufw default deny incoming  >/dev/null
ufw default allow outgoing >/dev/null
ufw --force enable >/dev/null
ok "entrant refusé par défaut, seuls 22/tcp (SSH) et 80/tcp (HTTP) ouverts"

# ------------------------------------------------------------------
etape "5/7  Fail2ban (protection SSH)"
# ------------------------------------------------------------------
install -m 644 "$ICI/config/fail2ban-sentinelle.local" /etc/fail2ban/jail.d/sentinelle.local
# Valeur explicite pour éviter l'avertissement « allowipv6 not defined » sur Ubuntu 24.04
printf '[Definition]\nallowipv6 = auto\n' > /etc/fail2ban/fail2ban.d/sentinelle.local
fail2ban-client -t >/dev/null
systemctl enable fail2ban >/dev/null 2>&1
systemctl restart fail2ban
ok "prison sshd : 5 échecs en 10 min => bannissement 15 min"

# ------------------------------------------------------------------
etape "6/7  Timers systemd (relevé chaque minute, sauvegarde chaque nuit)"
# ------------------------------------------------------------------
install -m 644 "$ICI"/systemd/sentinelle-*.service "$ICI"/systemd/sentinelle-*.timer /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now sentinelle-collecte.timer sentinelle-sauvegarde.timer >/dev/null 2>&1
systemctl start sentinelle-sauvegarde.service     # première sauvegarde immédiate
# fail2ban vient de redémarrer : on attend que la prison sshd réponde
for _ in $(seq 1 15); do
    fail2ban-client status sshd >/dev/null 2>&1 && break
    sleep 1
done
systemctl start sentinelle-collecte.service       # premier relevé immédiat
ok "timers actifs, première sauvegarde et premier relevé faits"

# ------------------------------------------------------------------
etape "7/7  Vérifications"
# ------------------------------------------------------------------
echecs=0
verifier() {   # verifier "description" commande...
    local description=$1; shift
    if "$@" >/dev/null 2>&1; then ok "$description"; else erreur "$description"; echecs=$((echecs + 1)); fi
}
verifier "nginx actif"                         systemctl is-active --quiet nginx
verifier "fail2ban actif (prison sshd)"        fail2ban-client status sshd
verifier "pare-feu UFW actif"                  bash -c "ufw status | grep -q '^Status: active'"
verifier "timer de relevé actif"               systemctl is-active --quiet sentinelle-collecte.timer
verifier "timer de sauvegarde actif"           systemctl is-active --quiet sentinelle-sauvegarde.timer
verifier "page d'accueil servie (HTTP 200)"    curl -fsS -o /dev/null http://127.0.0.1/
verifier "status.json valide"                  bash -c "curl -fsS http://127.0.0.1/status.json | jq -e '.systeme.nom'"
verifier "en-tête de sécurité CSP présent"     bash -c "curl -fsSI http://127.0.0.1/ | grep -qi '^content-security-policy'"
verifier "au moins une sauvegarde"             bash -c "ls /var/backups/sentinelle/sentinelle-*.tar.gz"

ip=$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "src") print $(i + 1)}')
echo
if (( echecs == 0 )); then
    printf '\033[1;32mSentinelle 175 est en ligne :  http://%s/\033[0m\n' "${ip:-<IP-de-la-VM>}"
else
    printf '\033[1;31m%d vérification(s) en échec : voir les messages ci-dessus.\033[0m\n' "$echecs"
    exit 1
fi
