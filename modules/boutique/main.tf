resource "docker_container" "web" {
  name    = var.nom
  image   = var.image
  restart = var.redemarrage

  env = ["CLE_CLIENT=${var.cle}"]

  networks_advanced {
    name = var.reseau
  }

  # Le bloc ports n'existe que si publier_port vaut true
  dynamic "ports" {
    for_each = var.publier_port ? [1] : []
    content {
      internal = 80
      external = var.port
    }
  }

  upload {
    file    = "/usr/share/nginx/html/index.html"
    content = var.page
  }
}
