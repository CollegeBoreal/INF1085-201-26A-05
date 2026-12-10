
# 5.Storage — Migration vers le NVMe

**Étudiante :** Malika Haddadi  
**Matricule :** 300156967  
**Machine virtuelle :** VM 108 (Malika)  
**Serveur :** server56

## Objectif

Migrer le disque de la machine virtuelle Ubuntu Server depuis le stockage `local-lvm` vers le stockage `nvme-storage` dans Proxmox.

## Configuration du stockage

| Élément | Valeur |
|---|---|
| Machine virtuelle | VM 108 |
| Disque virtuel | scsi0 |
| Capacité | 32 Gio |
| Stockage initial | local-lvm |
| Stockage de destination | nvme-storage |
| Date de migration | 7 décembre 2026 |
| Durée totale | 53 secondes |
| Résultat | TASK OK |

## 1. Début de la migration

Le disque virtuel de 32 Gio a été transféré depuis `local-lvm` vers `nvme-storage` à l'aide de l'opération Move disk de Proxmox.

![Début de la migration](images/Storage-01-debut-migration.png)

Le journal confirme le stockage source, le stockage de destination et la progression du transfert.

## 2. Historique de la migration

![Historique de la migration](images/Storage-02-historique-migration.png)

L'historique des tâches confirme que la migration du disque de la VM 108 s'est terminée avec le statut OK.

## 3. Fin de la migration

![Fin de la migration - TASK OK](images/Storage-03-migration-task-ok.png)

Le transfert a atteint 100 %. Les messages `Completed successfully` et `TASK OK` confirment la réussite de l'opération.

Le disque source a été conservé comme disque inutilisé `unused0` au moment de la migration.

## 4. Vérification après migration

Le disque actif `scsi0` apparaît désormais sur le stockage `nvme-storage` avec une capacité de 32 Gio.

Ubuntu Server démarre correctement et reconnaît les ressources attribuées à la machine virtuelle.

## Conclusion

La migration du disque de la VM 108 vers le stockage NVMe a été réalisée avec succès. Les journaux de Proxmox confirment le transfert intégral des données et la réussite de l'opération.

La capture matérielle avant migration n'étant pas disponible, le journal de migration permet de confirmer le stockage source initial.
