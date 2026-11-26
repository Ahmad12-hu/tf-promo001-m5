variable "nom_app" {
  description = "Nom du conteneur du livre d'or"
  type        = string
}

variable "nom_db" {
  description = "Nom du conteneur PostgreSQL (aussi son nom réseau)"
  type        = string
}

variable "nom_volume" {
  description = "Nom du volume Docker qui garde les données PostgreSQL"
  type        = string
}

variable "image_app" {
  description = "Image locale du livre d'or"
  type        = string
}

variable "image_db" {
  description = "Image de PostgreSQL"
  type        = string
}

variable "reseau_frontal" {
  description = "Nom du réseau frontal"
  type        = string
}

variable "reseau_donnees" {
  description = "Nom du réseau de données"
  type        = string
}

variable "nom_base" {
  description = "Nom de la base de données"
  type        = string
}

variable "utilisateur_base" {
  description = "Utilisateur de la base de données"
  type        = string
}

variable "mot_de_passe_base" {
  description = "Mot de passe de la base"
  type        = string
  sensitive   = true
}
