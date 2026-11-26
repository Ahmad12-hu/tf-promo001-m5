variable "nom" {
  description = "Nom réel du conteneur Docker"
  type        = string
}

variable "image" {
  description = "Référence exacte de l'image, transmise par la racine"
  type        = string
}

variable "reseau" {
  description = "Nom du réseau déjà géré à la racine"
  type        = string
}

variable "port" {
  description = "Port externe de la boutique (inutile quand publier_port vaut false)"
  type        = number
  default     = null
}

variable "page" {
  description = "Contenu exact de la page HTML"
  type        = string
}

variable "cle" {
  description = "Clé factice CLE_CLIENT (donnée d'essai)"
  type        = string
  sensitive   = true
}

variable "redemarrage" {
  description = "Politique de redémarrage Docker"
  type        = string
}

variable "publier_port" {
  description = "Publier le port sur la machine (true par défaut : comportement historique de la mission 4)"
  type        = bool
  default     = true
}
