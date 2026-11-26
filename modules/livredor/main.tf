# --- Images ---
resource "docker_image" "db" {
  name         = var.image_db
  keep_locally = true
}

resource "docker_image" "app" {
  name         = var.image_app
  keep_locally = true
}

# --- Volume : les données vivent ici, pas dans le conteneur ---
resource "docker_volume" "pgdata" {
  name = var.nom_volume

  # Protection : Terraform refuse de supprimer ce volume.
  # Limite : si on retire tout ce bloc du code, la protection disparaît avec lui.
  # Ce n'est PAS une sauvegarde.
  lifecycle {
    prevent_destroy = true
  }
}

# --- PostgreSQL : réseau de données seulement, aucun port publié ---
resource "docker_container" "db" {
  name    = var.nom_db
  image   = docker_image.db.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_DB=${var.nom_base}",
    "POSTGRES_USER=${var.utilisateur_base}",
    "POSTGRES_PASSWORD=${var.mot_de_passe_base}",
  ]

  networks_advanced {
    name    = var.reseau_donnees
    aliases = [var.nom_db]
  }

  volumes {
    volume_name    = docker_volume.pgdata.name
    container_path = "/var/lib/postgresql/data"
  }
}

# --- Livre d'or : sur les deux réseaux, aucun port publié ---
resource "docker_container" "app" {
  name    = var.nom_app
  image   = docker_image.app.image_id
  restart = "unless-stopped"

  env = [
    "DATABASE_URL=postgres://${var.utilisateur_base}:${var.mot_de_passe_base}@${docker_container.db.name}:5432/${var.nom_base}",
  ]

  networks_advanced {
    name = var.reseau_frontal
  }

  networks_advanced {
    name = var.reseau_donnees
  }
}
