variable "environment" {
  type    = string
  default = "prod"
}

module "ecr" {
  source = "../modules/ecr"

  name = "${var.project}/api"
}

resource "aws_ssm_parameter" "api_image_tag" {
  name           = "/${var.project}/${var.environment}/api-image-tag"
  type           = "String"
  insecure_value = "none"

  lifecycle {
    ignore_changes = [insecure_value]
  }
}

output "ecr_repository_url" {
  value = module.ecr.repository_url
}

output "image_tag_parameter" {
  value = aws_ssm_parameter.api_image_tag.name
}
