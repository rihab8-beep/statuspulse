
# ============================================================
# STATUSPULSE - TERRAFORM OUTPUTS
# ============================================================

output "github_actions_role_arn" {
  description = "IAM role ARN used by GitHub Actions"
  value       = aws_iam_role.github_actions_role.arn
}

output "ecs_execution_role_arn" {
  description = "IAM role ARN used by ECS Task Execution"
  value       = aws_iam_role.ecs_execution_role.arn
}

output "ecs_task_role_arn" {
  description = "IAM role ARN used by the StatusPulse application"
  value       = aws_iam_role.ecs_task_role.arn
}

output "cloudwatch_log_group_name" {
  description = "CloudWatch log group name"
  value       = aws_cloudwatch_log_group.statuspulse.name
}

output "cloudwatch_log_group_arn" {
  description = "CloudWatch log group ARN"
  value       = aws_cloudwatch_log_group.statuspulse.arn
}
