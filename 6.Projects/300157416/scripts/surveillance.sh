#!/bin/bash
# =====================================================================
#  surveillance.sh : surveillance et réparation automatique TechNord
#  Installé dans /usr/local/bin, lancé par cron toutes les 5 minutes.
#  - vérifie Nginx, le site HTTPS, SSH, UFW, fail2ban, le disque, la RAM
#  - redémarre Nginx s'il est tombé (auto-réparation)
#  - écrit un journal et publie la page /statut.html du site
# =====================================================================
set -uo pipefail

JOURNAL="/var/log/technord/surveillance.log"
PAGE="/var/www/technord/statut.html"
SEUIL_DISQUE=80     # alerte si le disque / dépasse 80 %
SEUIL_RAM=90        # alerte si la RAM dépasse 90 %
PROBLEMES=0
LIGNES=""

journal() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') [surveillance] $*" | tee -a "$JOURNAL"
}

# Ajoute une ligne au tableau HTML et au journal
resultat() {   # $1 = OK|ALERTE  $2 = élément  $3 = détail
    local classe="ok"
    if [ "$1" != "OK" ]; then classe="ko"; PROBLEMES=$((PROBLEMES + 1)); fi
    LIGNES+="<tr><td>$2</td><td class=\"$classe\">$1</td><td>$3</td></tr>"$'\n'
    journal "$1 - $2 : $3"
}

if [ "$(id -u)" -ne 0 ]; then
    echo "Ce script doit être lancé avec sudo." >&2
    exit 1
fi
mkdir -p "$(dirname "$JOURNAL")"

# 1) Nginx : actif ? sinon on tente de le redémarrer
if systemctl is-active --quiet nginx; then
    resultat OK "Service nginx" "actif"
else
    journal "Nginx est arrêté : tentative de redémarrage..."
    systemctl restart nginx
    sleep 2
    if systemctl is-active --quiet nginx; then
        resultat ALERTE "Service nginx" "était arrêté, redémarré automatiquement"
    else
        resultat ALERTE "Service nginx" "arrêté, le redémarrage a échoué"
    fi
fi

# 2) Le site répond-il en HTTPS ?
CODE=$(curl -sk -o /dev/null -w '%{http_code}' --max-time 5 https://localhost/ || echo 000)
if [ "$CODE" = "200" ]; then
    resultat OK "Site HTTPS" "code HTTP $CODE"
else
    resultat ALERTE "Site HTTPS" "code HTTP $CODE"
fi

# 3) Autres services
for svc in ssh fail2ban; do
    if systemctl is-active --quiet "$svc"; then
        resultat OK "Service $svc" "actif"
    else
        resultat ALERTE "Service $svc" "inactif"
    fi
done

# 4) Pare-feu
if ufw status | grep -q "Status: active"; then
    resultat OK "Pare-feu UFW" "actif"
else
    resultat ALERTE "Pare-feu UFW" "inactif"
fi

# 5) Disque
DISQUE=$(df --output=pcent / | tail -1 | tr -dc '0-9')
if [ "$DISQUE" -lt "$SEUIL_DISQUE" ]; then
    resultat OK "Disque /" "${DISQUE} % utilisé (seuil ${SEUIL_DISQUE} %)"
else
    resultat ALERTE "Disque /" "${DISQUE} % utilisé (seuil ${SEUIL_DISQUE} %)"
fi

# 6) Mémoire
RAM=$(free | awk '/^Mem:/ {printf "%d", ($2 - $7) * 100 / $2}')
if [ "$RAM" -lt "$SEUIL_RAM" ]; then
    resultat OK "Mémoire" "${RAM} % utilisée (seuil ${SEUIL_RAM} %)"
else
    resultat ALERTE "Mémoire" "${RAM} % utilisée (seuil ${SEUIL_RAM} %)"
fi

# 7) Dernière sauvegarde (moins de 26 h)
DERNIERE=$(ls -1t /var/backups/technord/technord_*.tar.gz 2>/dev/null | head -1)
if [ -n "$DERNIERE" ] && [ -n "$(find "$DERNIERE" -mmin -1560)" ]; then
    resultat OK "Sauvegarde" "$(basename "$DERNIERE")"
else
    resultat ALERTE "Sauvegarde" "aucune sauvegarde de moins de 26 h"
fi

# 8) Adresses bannies par fail2ban (information)
BANNIS=$(fail2ban-client status sshd 2>/dev/null | awk -F'\t' '/Currently banned/ {print $2}')
resultat OK "fail2ban (sshd)" "${BANNIS:-0} adresse(s) bannie(s) en ce moment"

if [ "$PROBLEMES" -eq 0 ]; then
    BILAN="<p class=\"ok\">✅ Tout fonctionne normalement.</p>"
else
    BILAN="<p class=\"ko\">⚠️ $PROBLEMES problème(s) détecté(s).</p>"
fi

# Page d'état publiée sur le site (écriture atomique)
cat > "$PAGE.tmp" <<HTML
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta http-equiv="refresh" content="60">
  <title>TechNord Services - État du serveur</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header>
    <h1>Tech<span>Nord</span> Services</h1>
    <nav>
      <a href="index.html">Accueil</a>
      <a href="equipe.html">Équipe</a>
      <a href="statut.html" class="actif">État du serveur</a>
    </nav>
  </header>
  <main>
    <h2>État du serveur $(hostname)</h2>
    $BILAN
    <table>
      <tr><th>Élément</th><th>État</th><th>Détail</th></tr>
$LIGNES    </table>
    <p class="petit">Page générée automatiquement par <code>surveillance.sh</code> (cron, toutes les 5 minutes)
       le $(date '+%Y-%m-%d à %H:%M:%S'). Allumé depuis : $(uptime -p | sed 's/^up //').</p>
  </main>
  <footer>TechNord Services (entreprise fictive) · Projet INF1085 · Serveur VM-300157416</footer>
</body>
</html>
HTML
chown root:webdev "$PAGE.tmp" 2>/dev/null || true
chmod 664 "$PAGE.tmp"
mv -f "$PAGE.tmp" "$PAGE"

journal "Bilan : $PROBLEMES problème(s)"
exit "$PROBLEMES"
