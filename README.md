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
- La sauvegarde a été restaurée dans une base de test, sur la même machine et avec le même moteur : pas de test sur une machine vierge.

### Exécuté en plus
- Sauvegarde : `pg_dump` (97 lignes, message témoin présent), fichier gardé hors du dépôt.
- Restauration : dans une base temporaire `test_restauration` (message retrouvé), base de
  production inchangée, base temporaire supprimée, puis plan à code de sortie 0.

## Prérequis pour repartir d'un dossier neuf

- Linux avec Docker (conteneurs Linux), Terraform 1.5 ou plus, Git, curl.
- Mon utilisateur doit être dans le groupe `docker`.
- L'image du livre d'or doit exister sur le moteur Docker utilisé. Elle n'est pas téléchargée :
  1. `git clone https://github.com/MeganeFarelle/livredor-promo001.git livredor-src`
  2. `cp image/Dockerfile image/.dockerignore livredor-src/`
  3. `cd livredor-src && docker build -t livredor-m5:1.0 .`
- Le mot de passe de la base va dans `secrets.auto.tfvars` (ignoré par Git) :
  `echo "mot_de_passe_base = \"$(openssl rand -hex 12)\"" > secrets.auto.tfvars`
- Les réglages propres à une copie (préfixe, port) vont dans `local.auto.tfvars` (ignoré par Git),
  sur le modèle de `exemple.tfvars.example`.

## Démarrer

    terraform init
    terraform validate
    terraform plan
    terraform apply

Routes : `http://127.0.0.1:<port>/` (livre d'or) et `http://127.0.0.1:<port>/statut/` (statut).

## Incident : deux moteurs Docker (tentative échouée de la copie propre)

- Symptôme : la route de la pile 1 répondait `504`, `docker ps` ne montrait plus ses conteneurs,
  et l'`apply` de la copie propre s'est arrêté à 7 ressources sur 10 (image `livredor-m5:1.0` introuvable).
- Cause : le paquet snap `docker` a été installé en plus du paquet apt `docker.io`. Le snap a
  remplacé le socket `/run/docker.sock` : ma commande `docker` et Terraform parlaient à un second
  moteur, vide, alors que la pile 1 tournait toujours sur le moteur apt.
- Vérifications : deux processus `dockerd`, socket daté de l'installation du snap, volume
  `m5-amadou-pgdata` visible seulement dans `/var/lib/docker` (moteur apt).
- Correction : `snap stop --disable docker` (sans désinstaller), puis redémarrage de `docker.socket`
  et `docker`. Aucune donnée supprimée.
- Preuve après correction : 4 conteneurs `Up`, route 200, message conservé, plan avec code de sortie 0.
- Prévention : n'avoir qu'un seul moteur Docker (`docker context ls` et `ps aux | grep dockerd`).
- La copie `tf-promo001-m5-copie` est conservée telle quelle comme tentative échouée.
