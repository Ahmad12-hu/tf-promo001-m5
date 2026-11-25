# Mission 5 : Passation Terraform

Pile Docker : navigateur → nginx → livre d'or → PostgreSQL → volume.
Page `/statut` servie par le module boutique.

## Contrat de noms

| Objet | Nom |
|---|---|
| Préfixe | m5-amadou |
| Conteneur proxy | m5-amadou-proxy |
| Conteneur livre d'or | m5-amadou-livredor |
| Conteneur PostgreSQL | m5-amadou-db |
| Conteneur page de statut | m5-amadou-statut |
| Réseau frontal | m5-amadou-frontal |
| Réseau de données | m5-amadou-donnees |
| Volume PostgreSQL | m5-amadou-pgdata |
| Port public (proxy seulement) | 8085 sur 127.0.0.1 |
| Version PostgreSQL | postgres:16-alpine |
| Image du livre d'or | livredor-m5:1.0 (construite en local) |

## Qui est sur quel réseau

- Proxy : frontal
- Page de statut : frontal
- Livre d'or : frontal ET données
- PostgreSQL : données seulement

Seul le proxy publie un port sur la machine.

## Prédictions (datées du 25 novembre 2026, avant le premier plan)

1. Ce que Terraform doit créer : 2 réseaux, 1 volume, 4 conteneurs et les images utilisées, soit une dizaine d objets.
2. Si seul le port public change : seul le conteneur proxy est touché, et je pense qu il sera recréé.
3. Si le conteneur du livre d or est remplacé : les messages survivent, car ils sont dans PostgreSQL et dans le volume, pas dans le conteneur de l application.
