variable "name" {
  description = "Name prefix, also used for the key alias."
  type        = string
}

variable "description" {
  description = "Description shown on the KMS key."
  type        = string
  default     = "Customer managed key"
}

variable "deletion_window_in_days" {
  description = "Waiting period before a scheduled key deletion completes."
  type        = number
  default     = 30
}

variable "enable_key_rotation" {
  description = "Rotate the key material annually."
  type        = bool
  default     = true
}

variable "service_principals" {
  description = "AWS service principals granted encrypt and decrypt access, for example rds.amazonaws.com."
  type        = list(string)
  default     = []
}

variable "iam_principal_arns" {
  description = "IAM principals granted use of the key and permission to create grants for AWS resources, such as the autoscaling service-linked role."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
