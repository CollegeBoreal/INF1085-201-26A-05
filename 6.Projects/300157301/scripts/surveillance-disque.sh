#!/bin/bash

SEUIL=80
FICHIER_LOG="logs/alertes-disque.log"

UTILISATION=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')

echo "===== SURVEILLANCE DU DISQUE ====="
echo "Date : $(date)"
echo "Utilisation actuelle : ${UTILISATION}%"
echo "Seuil d'alerte : ${SEUIL}%"

if [ "$UTILISATION" -ge "$SEUIL" ]; then
    MESSAGE="ALERTE : espace disque presque plein !"
else
    MESSAGE="OK : espace disque suffisant."
fi

echo "$MESSAGE"
echo "$(date) - ${UTILISATION}% - $MESSAGE" >> "$FICHIER_LOG"

echo "=================================="
