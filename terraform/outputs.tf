output "vpc_id" {
  description = "ID du VPC StatusPulse"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs des sous-réseaux publics"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "IDs des sous-réseaux privés"
  value       = aws_subnet.private[*].id
}

output "alb_security_group_id" {
  description = "Security Group de l'ALB"
  value       = aws_security_group.alb.id
}

output "api_security_group_id" {
  description = "Security Group de l'API ECS"
  value       = aws_security_group.api.id
}

output "database_security_group_id" {
  description = "Security Group de RDS"
  value       = aws_security_group.database.id
}