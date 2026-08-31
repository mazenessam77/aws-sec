variable "name" {
  description = "Name prefix applied to load balancer resources."
  type        = string
}

variable "vpc_id" {
  description = "VPC the target group lives in."
  type        = string
}

variable "subnet_ids" {
  description = "Public subnets the load balancer is placed in."
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group attached to the load balancer."
  type        = string
}

variable "app_port" {
  description = "Port the Express server listens on and the target group forwards to."
  type        = number
  default     = 8080
}

variable "health_check_path" {
  description = "Path the target group polls for health."
  type        = string
  default     = "/"
}

variable "certificate_arn" {
  description = "ACM certificate ARN. When set, HTTP redirects to HTTPS and a TLS listener is created."
  type        = string
  default     = null
}

variable "ssl_policy" {
  description = "Predefined TLS policy for the HTTPS listener."
  type        = string
  default     = "ELBSecurityPolicy-TLS13-1-2-2021-06"
}

variable "enable_origin_verify" {
  description = "Forward only requests carrying the origin verify header, and answer everything else with 403."
  type        = bool
  default     = false
}

variable "origin_verify_header" {
  description = "Header CloudFront adds to origin requests so the listener can recognise them."
  type        = string
  default     = "X-Origin-Verify"
}

variable "origin_verify_secret" {
  description = "Value the origin verify header must carry. Null forwards every request instead."
  type        = string
  default     = null
  sensitive   = true
}

variable "enable_deletion_protection" {
  description = "Block accidental deletion of the load balancer."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
