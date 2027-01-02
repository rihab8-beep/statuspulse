
# ============================================================
# STATUSPULSE - CLOUDWATCH ALARMS AND SNS NOTIFICATIONS
# ============================================================

# SNS topic for CloudWatch alarm notifications
resource "aws_sns_topic" "cloudwatch_alerts" {
  name = "${var.project_name}-cloudwatch-alerts"
}

# Email subscription
resource "aws_sns_topic_subscription" "cloudwatch_email" {
  topic_arn = aws_sns_topic.cloudwatch_alerts.arn
  protocol  = "email"
  endpoint  = var.notification_email
}

# ------------------------------------------------------------
# BACKEND CPU ALARM
# ------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "backend_cpu" {
  alarm_name          = "${var.project_name}-backend-cpu-high"
  alarm_description   = "Backend ECS CPU utilization is above 80%."
  comparison_operator = "GreaterThanThreshold"

  namespace   = "AWS/ECS"
  metric_name = "CPUUtilization"
  statistic   = "Average"
  period      = 300

  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_backend_service_name
  }

  treat_missing_data = "notBreaching"

  alarm_actions = [aws_sns_topic.cloudwatch_alerts.arn]
}

# ------------------------------------------------------------
# FRONTEND CPU ALARM
# ------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "frontend_cpu" {
  alarm_name          = "${var.project_name}-frontend-cpu-high"
  alarm_description   = "Frontend ECS CPU utilization is above 80%."
  comparison_operator = "GreaterThanThreshold"

  namespace   = "AWS/ECS"
  metric_name = "CPUUtilization"
  statistic   = "Average"
  period      = 300

  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80

  dimensions = {
    ClusterName = var.ecs_cluster_name
    ServiceName = var.ecs_frontend_service_name
  }

  treat_missing_data = "notBreaching"

  alarm_actions = [aws_sns_topic.cloudwatch_alerts.arn]
}
