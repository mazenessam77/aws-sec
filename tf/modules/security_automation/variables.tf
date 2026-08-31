variable "name" {
  description = "Name prefix for the function, role and rules."
  type        = string
}

variable "event_patterns" {
  description = "EventBridge rules to create, keyed by a short label. Each pattern is an encoded JSON event pattern."
  type = map(object({
    description = string
    pattern     = string
  }))
  default = {}
}

variable "runtime" {
  description = "Lambda runtime."
  type        = string
  default     = "python3.12"
}

variable "timeout" {
  description = "Seconds the function may run."
  type        = number
  default     = 30
}

variable "memory_size" {
  description = "Memory allocated to the function in MB."
  type        = number
  default     = 128
}

variable "log_level" {
  description = "Log level passed to the function."
  type        = string
  default     = "INFO"
}

variable "log_retention_in_days" {
  description = "How long function logs are kept."
  type        = number
  default     = 30
}

variable "kms_key_arn" {
  description = "Customer managed key used to encrypt the log group."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
