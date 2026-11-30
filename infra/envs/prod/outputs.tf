output "app_url" {
  value = "https://${module.frontend.domain_name}"
}

output "web_bucket" {
  value = module.frontend.bucket_name
}

output "cloudfront_distribution_id" {
  value = module.frontend.distribution_id
}

output "ecs_cluster" {
  value = module.app.cluster_name
}

output "ecs_service" {
  value = module.app.service_name
}

output "api_log_group" {
  value = module.app.log_group_name
}

output "db_instance_id" {
  value = module.database.instance_id
}

output "dashboard_name" {
  value = module.observability.dashboard_name
}

output "logs_bucket" {
  value = module.logs.bucket_name
}
