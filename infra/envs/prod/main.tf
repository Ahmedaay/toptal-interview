locals {
  name = "${var.project}-${var.environment}"
}

module "network" {
  source = "../../modules/network"

  name               = local.name
  single_nat_gateway = var.single_nat_gateway
}

module "ecr" {
  source = "../../modules/ecr"

  name = "${var.project}/api"
}

resource "aws_ssm_parameter" "api_image_tag" {
  name           = "/${var.project}/${var.environment}/api-image-tag"
  type           = "String"
  insecure_value = "bootstrap"

  lifecycle {
    ignore_changes = [insecure_value]
  }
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

  name                       = local.name
  vpc_id                     = module.network.vpc_id
  subnet_ids                 = module.network.db_subnet_ids
  allowed_security_group_ids = [module.app.app_security_group_id]
  instance_class             = var.db_instance_class
  multi_az                   = var.db_multi_az
}

module "app" {
  source = "../../modules/app"

  name                = local.name
  region              = var.region
  vpc_id              = module.network.vpc_id
  public_subnet_ids   = module.network.public_subnet_ids
  app_subnet_ids      = module.network.app_subnet_ids
  image               = "${module.ecr.repository_url}:${aws_ssm_parameter.api_image_tag.insecure_value}"
  app_version         = aws_ssm_parameter.api_image_tag.insecure_value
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
}

module "frontend" {
  source = "../../modules/frontend"

  name                = local.name
  api_origin_domain   = module.app.alb_dns_name
  origin_header_value = random_password.origin.result
}
