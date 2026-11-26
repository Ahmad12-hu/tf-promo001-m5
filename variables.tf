variable "prefixe" {
  description = "Préfixe de tous les objets de la mission"
  type        = string
  default     = "m5-amadou"
}

variable "environnement" {
  description = "Nom de l'environnement, affiché sur la page de statut"
  type        = string
  default     = "laboratoire"
}

variable "port_public" {
  description = "Port publié sur la machine par le proxy nginx"
  type        = number
  default     = 8085
}

variable "docker_host" {
  description = "Adresse du moteur Docker"
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "image_livredor" {
  description = "Image locale du livre d'or"
  type        = string
  default     = "livredor-m5:1.0"
}

variable "image_postgres" {
  description = "Image de PostgreSQL"
  type        = string
  default     = "postgres:16-alpine"
}

variable "nom_base" {
  description = "Nom de la base de données"
  type        = string
  default     = "livredor"
}

variable "utilisateur_base" {
  description = "Utilisateur de la base de données"
  type        = string
  default     = "livredor"
}

variable "mot_de_passe_base" {
  description = "Mot de passe de la base (sensible, jamais dans Git)"
  type        = string
  sensitive   = true
}

variable "image_nginx" {
  description = "Image nginx (page de statut et proxy)"
  type        = string
  default     = "nginx:1.27-alpine"
}

variable "cle_factice" {
  description = "Clé factice d'essai pour le module boutique (pas un vrai secret)"
  type        = string
  sensitive   = true
  default     = "cle-factice-m5"
}

variable "redemarrage" {
  description = "Politique de redémarrage des conteneurs"
  type        = string
  default     = "unless-stopped"
}

variable "adresse_ecoute" {
  description = "Adresse sur laquelle le proxy publie son port (127.0.0.1 = ta machine seulement)"
  type        = string
  default     = "127.0.0.1"
}
