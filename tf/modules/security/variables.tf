variable "name" {
  description = "Name prefix applied to security groups."
  type        = string
}

variable "vpc_id" {
  description = "VPC the security groups belong to."
  type        = string
}

variable "app_port" {
  description = "Port the Express server listens on and the load balancer connects to."
  type        = number
  default     = 8080
}

variable "db_port" {
  description = "Port the MySQL instance listens on."
  type        = number
  default     = 3306
}

variable "ingress_cidr_blocks" {
  description = "CIDR blocks allowed to reach the load balancer. Ignored when restrict_to_cloudfront is set."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "restrict_to_cloudfront" {
  description = "Accept load balancer traffic only from CloudFront edge locations instead of from ingress_cidr_blocks."
  type        = bool
  default     = true
}

variable "enable_https" {
  description = "Open port 443 on the load balancer security group."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
