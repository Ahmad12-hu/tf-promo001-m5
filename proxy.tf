locals {
  delai_resolveur = 5
}

# Reverse proxy : seul conteneur qui publie un port sur la machine
resource "docker_container" "proxy" {
  name    = "${var.prefixe}-proxy"
  image   = docker_image.nginx.image_id
  restart = var.redemarrage

  networks_advanced {
    name = docker_network.frontal.name
  }

  ports {
    internal = 80
    external = var.port_public
    ip       = var.adresse_ecoute
  }

  # La configuration est produite par Terraform et déposée par le provider
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      delai_resolveur = local.delai_resolveur
      hote_livredor   = module.livredor.nom_app
      port_livredor   = 3000
      hote_statut     = module.statut.nom
      port_statut     = 80
    })
  }
}
