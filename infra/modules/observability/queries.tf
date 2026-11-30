locals {
  queries = {
    errors-by-path = {
      log_group = var.api_log_group
      query     = <<-EOT
        fields @timestamp, path, status
        | filter message = "request" and status >= 500
        | stats count(*) as errors by path, status
        | sort errors desc
      EOT
    }
    slowest-requests = {
      log_group = var.api_log_group
      query     = <<-EOT
        fields @timestamp, method, path, status, duration_ms
        | filter message = "request"
        | sort duration_ms desc
        | limit 50
      EOT
    }
    latency-by-path = {
      log_group = var.api_log_group
      query     = <<-EOT
        filter message = "request"
        | stats count(*) as requests, pct(duration_ms, 50) as p50, pct(duration_ms, 95) as p95 by method, path
        | sort p95 desc
      EOT
    }
    recent-errors = {
      log_group = var.api_log_group
      query     = <<-EOT
        fields @timestamp, message, path, error, stack
        | filter level = "error"
        | sort @timestamp desc
        | limit 100
      EOT
    }
    slow-sql = {
      log_group = var.db_log_group
      query     = <<-EOT
        fields @timestamp, @message
        | filter @message like /duration:/
        | sort @timestamp desc
        | limit 50
      EOT
    }
  }
}

resource "aws_cloudwatch_query_definition" "this" {
  for_each = local.queries

  name            = "${var.name}/${each.key}"
  log_group_names = [each.value.log_group]
  query_string    = each.value.query
}
