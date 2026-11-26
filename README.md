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

## Cycle de vie, arrêt, sauvegarde et reprise

### Ce que j'ai exécuté
- `terraform plan -destroy` : le plan veut détruire 10 objets (4 conteneurs, 2 réseaux,
  3 images, le volume). Terraform s'arrête avec l'erreur « Instance cannot be destroyed »
  à cause de `prevent_destroy` sur `module.livredor.docker_volume.pgdata`. Code de sortie 1.
  Après l'essai, les 4 conteneurs et le volume étaient intacts. Je n'ai pas lancé `destroy`
  et je n'ai pas retiré la protection.
- Remplacement du seul conteneur applicatif (`-replace`) : PostgreSQL, le volume et le
  message témoin sont conservés.

### Ce que je propose seulement (non testé)
1. Sauvegarder avant toute opération risquée :
   `docker exec m5-amadou-db pg_dump -U livredor livredor > sauvegarde.sql`
   puis copier le fichier hors de cette machine. Le fichier contient des données : ne pas le mettre dans Git.
2. Arrêter : `docker stop m5-amadou-proxy m5-amadou-livredor m5-amadou-db` (dans cet ordre).
   Terraform verra ensuite un écart avec son state, car ses conteneurs doivent tourner.
3. Remettre en route : `docker start m5-amadou-db m5-amadou-livredor m5-amadou-proxy`,
   puis `terraform plan -detailed-exitcode` (code 0 attendu) et un test des deux routes.
4. Vérifier une restauration sur une pile de test séparée (autre préfixe, autre port),
   jamais sur la pile en service.

### Limites
- `prevent_destroy` protège contre une erreur Terraform, pas contre une perte de disque.
- Un volume persistant n'est pas une sauvegarde.
- Aucune sauvegarde n'a encore été restaurée : la reprise n'est donc pas vérifiée.
