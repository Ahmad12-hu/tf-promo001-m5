output "nom_app" {
  description = "Nom du conteneur du livre d'or (utilisé par nginx)"
  value       = docker_container.app.name
}

output "id_app" {
  description = "Identifiant du conteneur du livre d'or"
  value       = docker_container.app.id
}

output "nom_db" {
  description = "Nom du conteneur PostgreSQL"
  value       = docker_container.db.name
}

output "id_db" {
  description = "Identifiant du conteneur PostgreSQL"
  value       = docker_container.db.id
}

output "nom_volume" {
  description = "Nom du volume PostgreSQL"
  value       = docker_volume.pgdata.name
}
