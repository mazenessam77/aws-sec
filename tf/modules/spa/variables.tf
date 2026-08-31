variable "bucket_name" {
  description = "Globally unique name for the bucket holding the compiled client."
  type        = string
}

variable "kms_key_arn" {
  description = "Customer managed key for object encryption. Null uses SSE-S3, which suits assets that are public once served."
  type        = string
  default     = null
}

variable "noncurrent_expiration_days" {
  description = "How long superseded build artifacts are kept for rollback."
  type        = number
  default     = 30
}

variable "force_destroy" {
  description = "Allow Terraform to delete a bucket that still holds objects."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
