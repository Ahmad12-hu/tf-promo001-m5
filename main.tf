# Réseau frontal : proxy, page de statut, livre d'or
resource "docker_network" "frontal" {
  name = "${var.prefixe}-frontal"
}

# Réseau de données : livre d'or et PostgreSQL
resource "docker_network" "donnees" {
  name = "${var.prefixe}-donnees"
}

# Module livre d'or : PostgreSQL + volume + application
module "livredor" {
  source = "./modules/livredor"

  nom_app           = "${var.prefixe}-livredor"
  nom_db            = "${var.prefixe}-db"
  nom_volume        = "${var.prefixe}-pgdata"
  image_app         = var.image_livredor
  image_db          = var.image_postgres
  reseau_frontal    = docker_network.frontal.name
  reseau_donnees    = docker_network.donnees.name
  nom_base          = var.nom_base
  utilisateur_base  = var.utilisateur_base
  mot_de_passe_base = var.mot_de_passe_base
}

# Image nginx partagée (page de statut, puis proxy)
resource "docker_image" "nginx" {
  name         = var.image_nginx
  keep_locally = true
}

# Page de statut : réutilisation du module boutique, sans port publié
module "statut" {
  source = "./modules/boutique"

  nom          = "${var.prefixe}-statut"
  image        = docker_image.nginx.image_id
  reseau       = docker_network.frontal.name
  publier_port = false
  cle          = var.cle_factice
  redemarrage  = var.redemarrage

  page = <<-HTML
    <!doctype html>
    <html lang="fr">
    <head><meta charset="utf-8"><title>Statut</title></head>
    <body>
      <h1>Mission 5 Terraform</h1>
      <p>Pseudo : amadou</p>
      <p>Environnement : ${var.environnement}</p>
    </body>
    </html>
  HTML
}
