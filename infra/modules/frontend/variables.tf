variable "name" {
  type = string
}

variable "api_origin_domain" {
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

variable "price_class" {
  type    = string
  default = "PriceClass_100"
}

variable "logs_bucket_domain" {
  type    = string
  default = null
}
