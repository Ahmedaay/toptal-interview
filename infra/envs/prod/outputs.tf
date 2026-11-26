output "app_url" {
  value = "https://${module.frontend.domain_name}"
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "image_tag_parameter" {
  value = aws_ssm_parameter.api_image_tag.name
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
