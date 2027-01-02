
# ============================================================
# STATUSPULSE - CLOUDWATCH LOG GROUP
# ============================================================

resource "aws_cloudwatch_log_group" "statuspulse" {
  name              = "/ecs/statuspulse"
  retention_in_days = 30

  tags = {
    Name        = "/ecs/statuspulse"
    Project     = "StatusPulse"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
