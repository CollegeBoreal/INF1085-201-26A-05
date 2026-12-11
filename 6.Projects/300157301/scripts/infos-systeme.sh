#!/bin/bash

echo "================================"
echo "       VIGIE-LINUX"
echo "     INFORMATIONS SYSTEME"
echo "================================"

echo ""
echo "Nom de la machine : $(hostname)"
echo "Date et heure : $(date)"
echo ""

echo "---- SYSTEME ----"
uname -a

echo ""
echo "---- MEMOIRE RAM ----"
free -h

echo ""
echo "---- ESPACE DISQUE ----"
df -h /

echo ""
echo "---- UTILISATEUR ----"
whoami

echo ""
echo "================================"
echo "       FIN DU RAPPORT"
echo "================================"
