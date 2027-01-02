
# ============================================================
# STATUSPULSE - CLOUDWATCH DASHBOARD
# ============================================================

resource "aws_cloudwatch_dashboard" "statuspulse" {
  dashboard_name = var.cloudwatch_dashboard_name

  dashboard_body = jsonencode({
    widgets = [
      # ------------------------------------------------------
      # BACKEND CPU
      # ------------------------------------------------------
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "StatusPulse - Backend CPU Utilization"
          region = var.aws_region
          period = 300
          stat   = "Average"
          view   = "timeSeries"
          metrics = [
            [
              "AWS/ECS",
              "CPUUtilization",
              "ClusterName",
              var.ecs_cluster_name,
              "ServiceName",
              var.ecs_backend_service_name
            ]
          ]
          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }
        }
      },

      # ------------------------------------------------------
      # FRONTEND CPU
      # ------------------------------------------------------
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "StatusPulse - Frontend CPU Utilization"
          region = var.aws_region
          period = 300
          stat   = "Average"
          view   = "timeSeries"
          metrics = [
            [
              "AWS/ECS",
              "CPUUtilization",
              "ClusterName",
              var.ecs_cluster_name,
              "ServiceName",
              var.ecs_frontend_service_name
            ]
          ]
          yAxis = {
            left = {
              min = 0
              max = 100
            }
          }
        }
      },

      # ------------------------------------------------------
      # ALB MONITORING - TO BE CONFIGURED AFTER ALB CREATION
      # ------------------------------------------------------
      {
        type   = "text"
        x      = 0
        y      = 6
        width  = 24
        height = 3

        properties = {
          markdown = "## ALB Monitoring - Pending\n\nHTTP 5xx errors and Target Response Time widgets will be added after the Application Load Balancer is created by Rihab."
        }
      }
    ]
  })
}
