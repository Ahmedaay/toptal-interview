variable "name" {
  type = string
}

variable "region" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "app_subnet_ids" {
  type = list(string)
}

variable "image" {
  type = string
}

variable "app_version" {
  type = string
}

variable "container_port" {
  type    = number
  default = 3000
}

variable "cpu" {
  type    = number
  default = 256
}

variable "memory" {
  type    = number
  default = 512
}

variable "min_count" {
  type    = number
  default = 2
}

variable "max_count" {
  type    = number
  default = 6
}

variable "cpu_target_percent" {
  type    = number
  default = 60
}

variable "requests_per_task_target" {
  type    = number
  default = 500
}

variable "db_host" {
  type = string
}

variable "db_port" {
  type = number
}

variable "db_name" {
  type = string
}

variable "db_secret_arn" {
  type = string
}

variable "jwt_secret_arn" {
  type = string
}

variable "origin_header_name" {
  type    = string
  default = "X-Origin-Verify"
}

variable "origin_header_value" {
  type      = string
  sensitive = true
}

variable "alb_logs_bucket" {
  type    = string
  default = null
}

variable "log_retention_days" {
  type    = number
  default = 30
}
