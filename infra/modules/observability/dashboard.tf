locals {
  tg  = ["TargetGroup", var.target_group_arn_suffix, "LoadBalancer", var.alb_arn_suffix]
  ecs = ["ClusterName", var.cluster_name, "ServiceName", var.service_name]
  db  = ["DBInstanceIdentifier", var.db_instance_id]
  cdn = ["DistributionId", var.distribution_id, "Region", "Global"]

  widgets = [
    { title = "API requests", stat = "Sum", metrics = [
      concat(["AWS/ApplicationELB", "RequestCount"], local.tg),
    ] },
    { title = "API latency (seconds)", stat = "p95", metrics = [
      for p in ["p50", "p95", "p99"] : concat(["AWS/ApplicationELB", "TargetResponseTime"], local.tg, [{ stat = p, label = p }])
    ] },
    { title = "API responses", stat = "Sum", metrics = [
      for code in ["2XX", "4XX", "5XX"] : concat(["AWS/ApplicationELB", "HTTPCode_Target_${code}_Count"], local.tg, [{ label = code }])
    ] },
    { title = "Healthy and unhealthy tasks", stat = "Maximum", metrics = [
      for m in ["HealthyHostCount", "UnHealthyHostCount"] : concat(["AWS/ApplicationELB", m], local.tg)
    ] },
    { title = "API CPU and memory (%)", stat = "Average", metrics = [
      for m in ["CPUUtilization", "MemoryUtilization"] : concat(["AWS/ECS", m], local.ecs)
    ] },
    { title = "Running and desired tasks", stat = "Average", metrics = [
      for m in ["RunningTaskCount", "DesiredTaskCount"] : concat(["ECS/ContainerInsights", m], local.ecs)
    ] },
    { title = "Database CPU (%)", stat = "Average", metrics = [
      concat(["AWS/RDS", "CPUUtilization"], local.db),
    ] },
    { title = "Database connections", stat = "Maximum", metrics = [
      concat(["AWS/RDS", "DatabaseConnections"], local.db),
    ] },
    { title = "Database latency (seconds)", stat = "Average", metrics = [
      for m in ["ReadLatency", "WriteLatency"] : concat(["AWS/RDS", m], local.db)
    ] },
    { title = "Database IOPS", stat = "Average", metrics = [
      for m in ["ReadIOPS", "WriteIOPS"] : concat(["AWS/RDS", m], local.db)
    ] },
    { title = "Database free storage (bytes)", stat = "Minimum", metrics = [
      concat(["AWS/RDS", "FreeStorageSpace"], local.db),
    ] },
    { title = "CloudFront requests", stat = "Sum", metrics = [
      concat(["AWS/CloudFront", "Requests"], local.cdn),
    ] },
    { title = "CloudFront error rate (%)", stat = "Average", metrics = [
      for m in ["4xxErrorRate", "5xxErrorRate"] : concat(["AWS/CloudFront", m], local.cdn)
    ] },
  ]
}

resource "aws_cloudwatch_dashboard" "this" {
  dashboard_name = var.name

  dashboard_body = jsonencode({
    widgets = [
      for i, w in local.widgets : {
        type   = "metric"
        x      = (i % 3) * 8
        y      = floor(i / 3) * 6
        width  = 8
        height = 6
        properties = {
          title   = w.title
          region  = var.region
          view    = "timeSeries"
          stat    = w.stat
          period  = 60
          metrics = w.metrics
        }
      }
    ]
  })
}

output "dashboard_name" {
  value = aws_cloudwatch_dashboard.this.dashboard_name
}

output "alarm_topic_arn" {
  value = aws_sns_topic.alarms.arn
}
