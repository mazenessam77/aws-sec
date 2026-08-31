variable "name" {
  description = "Name of the web ACL."
  type        = string
}

variable "managed_rule_groups" {
  description = "AWS managed rule groups to apply, keyed by a short label."
  type = map(object({
    name     = string
    priority = number
  }))
  default = {}
}

variable "rate_limit" {
  description = "Requests allowed from one address over five minutes before blocking."
  type        = number
  default     = 2000
}

variable "rate_limit_priority" {
  description = "Evaluation order of the rate limiting rule."
  type        = number
  default     = 100
}

variable "enable_logging" {
  description = "Send request logs to CloudWatch Logs."
  type        = bool
  default     = true
}

variable "log_retention_in_days" {
  description = "How long WAF request logs are kept."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
