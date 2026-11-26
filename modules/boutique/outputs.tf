output "nom" {
  description = "Nom du conteneur"
  value       = docker_container.web.name
}

output "identifiant" {
  description = "Identifiant du conteneur"
  value       = docker_container.web.id
}

output "adresse" {
  description = "URL de la boutique, ou un message si aucun port n'est publié"
  value       = var.publier_port ? "http://localhost:${var.port}" : "aucun port publié"
}
