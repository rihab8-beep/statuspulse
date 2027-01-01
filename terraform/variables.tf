variable "project_name" {
  description = "Nom du projet"
  type        = string
  default     = "statuspulse"
}

variable "environment" {
  description = "Environnement de déploiement"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "Région AWS"
  type        = string
  default     = "eu-west-3"
}

variable "vpc_cidr" {
  description = "Plage CIDR du VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Plages CIDR des sous-réseaux publics"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Plages CIDR des sous-réseaux privés"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "db_name" {
  description = "Nom de la base PostgreSQL"
  type        = string
  default     = "statuspulse"
}

variable "db_username" {
  description = "Utilisateur PostgreSQL"
  type        = string
  default     = "statuspulse_admin"
}