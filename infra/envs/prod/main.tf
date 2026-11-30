locals {
  name = "${var.project}-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name               = local.name
  single_nat_gateway = var.single_nat_gateway
}

data "aws_ecr_repository" "api" {
  name = "${var.project}/api"
}

data "aws_ssm_parameter" "api_image_tag" {
  name = "/${var.project}/${var.environment}/api-image-tag"
}

resource "random_password" "jwt" {
  length  = 64
  special = false
}

resource "aws_secretsmanager_secret" "jwt" {
  name                    = "${local.name}/jwt-secret"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret_version" "jwt" {
  secret_id     = aws_secretsmanager_secret.jwt.id
  secret_string = random_password.jwt.result
}

resource "random_password" "origin" {
  length  = 48
  special = false
}

module "database" {
  source = "../../modules/database"

  name                  = local.name
  vpc_id                = module.network.vpc_id
  subnet_ids            = module.network.db_subnet_ids
  app_security_group_id = module.app.app_security_group_id
  instance_class        = var.db_instance_class
  multi_az              = var.db_multi_az
  backup_retention_days = var.db_backup_retention_days
}

module "logs" {
  source = "../../modules/logs"

  name = local.name
}

module "app" {
  source = "../../modules/app"

  name                = local.name
  region              = var.region
  vpc_id              = module.network.vpc_id
  public_subnet_ids   = module.network.public_subnet_ids
  app_subnet_ids      = module.network.app_subnet_ids
  image               = "${data.aws_ecr_repository.api.repository_url}:${data.aws_ssm_parameter.api_image_tag.insecure_value}"
  app_version         = data.aws_ssm_parameter.api_image_tag.insecure_value
  cpu                 = var.api_cpu
  memory              = var.api_memory
  min_count           = var.api_min_count
  max_count           = var.api_max_count
  db_host             = module.database.address
  db_port             = module.database.port
  db_name             = module.database.db_name
  db_secret_arn       = module.database.master_secret_arn
  jwt_secret_arn      = aws_secretsmanager_secret.jwt.arn
  origin_header_value = random_password.origin.result
  alb_logs_bucket     = module.logs.bucket_name
}

module "frontend" {
  source = "../../modules/frontend"

  name                = local.name
  api_origin_domain   = module.app.alb_dns_name
  origin_header_value = random_password.origin.result
  logs_bucket_domain  = module.logs.bucket_domain_name
}

module "observability" {
  source = "../../modules/observability"

  name                    = local.name
  region                  = var.region
  alarm_email             = var.alarm_email
  api_log_group           = module.app.log_group_name
  db_log_group            = module.database.log_group_name
  cluster_name            = module.app.cluster_name
  service_name            = module.app.service_name
  alb_arn_suffix          = module.app.alb_arn_suffix
  target_group_arn_suffix = module.app.target_group_arn_suffix
  db_instance_id          = module.database.instance_id
  distribution_id         = module.frontend.distribution_id
}
