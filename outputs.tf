output "url_livredor" {
  description = "URL du livre d'or (via le proxy)"
  value       = "http://${var.adresse_ecoute}:${var.port_public}/"
}

output "url_statut" {
  description = "URL de la page de statut (via le proxy)"
  value       = "http://${var.adresse_ecoute}:${var.port_public}/statut/"
}

output "conteneurs" {
  description = "Noms des quatre conteneurs"
  value = {
    proxy    = docker_container.proxy.name
    livredor = module.livredor.nom_app
    db       = module.livredor.nom_db
    statut   = module.statut.nom
  }
}

output "identifiants" {
  description = "Identifiants Docker des conteneurs"
  value = {
    proxy    = docker_container.proxy.id
    livredor = module.livredor.id_app
    db       = module.livredor.id_db
    statut   = module.statut.identifiant
  }
}

output "volume" {
  description = "Nom du volume PostgreSQL"
  value       = module.livredor.nom_volume
}
