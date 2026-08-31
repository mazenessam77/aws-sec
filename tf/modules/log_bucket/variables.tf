variable "bucket_name" {
  description = "Globally unique name for the bucket."
  type        = string
}

variable "kms_key_arn" {
  description = "Customer managed key used for default encryption. Null falls back to SSE-S3."
  type        = string
  default     = null
}

variable "expiration_days" {
  description = "Age at which log objects are deleted."
  type        = number
  default     = 365
}

variable "transition_to_ia_days" {
  description = "Age at which log objects move to infrequent access storage."
  type        = number
  default     = 90
}

variable "noncurrent_expiration_days" {
  description = "Age at which superseded object versions are deleted."
  type        = number
  default     = 30
}

variable "force_destroy" {
  description = "Allow Terraform to delete a bucket that still holds objects."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
