variable "name" {
  description = "Name prefix applied to IAM resources."
  type        = string
}

variable "enable_ssm" {
  description = "Attach AmazonSSMManagedInstanceCore so instances are reachable through Session Manager."
  type        = bool
  default     = true
}

variable "secret_arns" {
  description = "Secrets Manager ARNs the application is allowed to read."
  type        = list(string)
  default     = []
}

variable "kms_key_arn" {
  description = "KMS key the application may decrypt with. Null to skip the grant."
  type        = string
  default     = null
}

variable "log_group_name" {
  description = "CloudWatch log group the application writes to."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
