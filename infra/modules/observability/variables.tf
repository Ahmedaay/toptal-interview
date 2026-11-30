variable "name" {
  type = string
}

variable "region" {
  type = string
}

variable "alarm_email" {
  type    = string
  default = ""
}

variable "api_log_group" {
  type = string
}

variable "db_log_group" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "service_name" {
  type = string
}

variable "alb_arn_suffix" {
  type = string
}

variable "target_group_arn_suffix" {
  type = string
}

variable "db_instance_id" {
  type = string
}

variable "distribution_id" {
  type = string
}
