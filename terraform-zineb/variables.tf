variable "aws_region" {
  description = "Région AWS"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Nom du projet"
  type        = string
  default     = "statuspulse"
}

variable "github_repository" {
  description = "Repository GitHub autorisé"
  type        = string
}

variable "github_branch" {
  description = "Branche autorisée pour le déploiement"
  type        = string
  default     = "main"
}

variable "rds_secret_arn" {
  description = "ARN du secret RDS créé par Safae"
  type        = string
  default     = ""
}

variable "ecr_repository_arn" {
  description = "ARN du repository ECR créé par Rihab"
  type        = string
  default     = ""
}

variable "ecs_service_arn" {
  description = "ARN du service ECS créé par Rihab"
  type        = string
  default     = ""
}

variable "notification_email" {
  description = "Adresse email pour les alertes AWS Budgets"
  type        = string
}

variable "budget_limit" {
  description = "Budget AWS mensuel en USD"
  type        = number
  default     = 10
}


# ============================================================
# CLOUDWATCH MONITORING VARIABLES
# ============================================================

variable "ecs_cluster_name" {
  description = "Nom du cluster ECS StatusPulse"
  type        = string
  default     = "statuspulse-cluster"
}

variable "ecs_backend_service_name" {
  description = "Nom du service ECS Backend"
  type        = string
  default     = "statuspulse-backend-service"
}

variable "ecs_frontend_service_name" {
  description = "Nom du service ECS Frontend"
  type        = string
  default     = "statuspulse-frontend-service"
}

variable "cloudwatch_dashboard_name" {
  description = "Nom du dashboard CloudWatch StatusPulse"
  type        = string
  default     = "StatusPulse-Monitoring"
}
