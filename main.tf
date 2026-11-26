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
