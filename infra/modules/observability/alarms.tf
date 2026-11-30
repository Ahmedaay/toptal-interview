resource "aws_sns_topic" "alarms" {
  name = "${var.name}-alarms"
}

resource "aws_sns_topic_subscription" "email" {
  count = var.alarm_email == "" ? 0 : 1

  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

locals {
  alb_dimensions = { LoadBalancer = var.alb_arn_suffix }
  tg_dimensions  = { LoadBalancer = var.alb_arn_suffix, TargetGroup = var.target_group_arn_suffix }
  ecs_dimensions = { ClusterName = var.cluster_name, ServiceName = var.service_name }
  db_dimensions  = { DBInstanceIdentifier = var.db_instance_id }

  alarms = {
    api-5xx = {
      namespace  = "AWS/ApplicationELB", metric = "HTTPCode_Target_5XX_Count", dimensions = local.tg_dimensions
      statistic  = "Sum", extended = null, threshold = 10
      comparison = "GreaterThanOrEqualToThreshold", periods = 1
    }
    alb-5xx = {
      namespace  = "AWS/ApplicationELB", metric = "HTTPCode_ELB_5XX_Count", dimensions = local.alb_dimensions
      statistic  = "Sum", extended = null, threshold = 10
      comparison = "GreaterThanOrEqualToThreshold", periods = 1
    }
    api-latency-p95 = {
      namespace  = "AWS/ApplicationELB", metric = "TargetResponseTime", dimensions = local.tg_dimensions
      statistic  = null, extended = "p95", threshold = 1
      comparison = "GreaterThanThreshold", periods = 3
    }
    unhealthy-tasks = {
      namespace  = "AWS/ApplicationELB", metric = "UnHealthyHostCount", dimensions = local.tg_dimensions
      statistic  = "Maximum", extended = null, threshold = 0
      comparison = "GreaterThanThreshold", periods = 3
    }
    ecs-cpu = {
      namespace  = "AWS/ECS", metric = "CPUUtilization", dimensions = local.ecs_dimensions
      statistic  = "Average", extended = null, threshold = 85
      comparison = "GreaterThanThreshold", periods = 5
    }
    ecs-memory = {
      namespace  = "AWS/ECS", metric = "MemoryUtilization", dimensions = local.ecs_dimensions
      statistic  = "Average", extended = null, threshold = 85
      comparison = "GreaterThanThreshold", periods = 5
    }
    db-cpu = {
      namespace  = "AWS/RDS", metric = "CPUUtilization", dimensions = local.db_dimensions
      statistic  = "Average", extended = null, threshold = 80
      comparison = "GreaterThanThreshold", periods = 5
    }
    db-connections = {
      namespace  = "AWS/RDS", metric = "DatabaseConnections", dimensions = local.db_dimensions
      statistic  = "Maximum", extended = null, threshold = 60
      comparison = "GreaterThanThreshold", periods = 3
    }
    db-free-storage = {
      namespace  = "AWS/RDS", metric = "FreeStorageSpace", dimensions = local.db_dimensions
      statistic  = "Minimum", extended = null, threshold = 2147483648
      comparison = "LessThanThreshold", periods = 3
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each = local.alarms

  alarm_name          = "${var.name}-${each.key}"
  namespace           = each.value.namespace
  metric_name         = each.value.metric
  dimensions          = each.value.dimensions
  statistic           = each.value.statistic
  extended_statistic  = each.value.extended
  comparison_operator = each.value.comparison
  threshold           = each.value.threshold
  period              = 60
  evaluation_periods  = each.value.periods
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
}
