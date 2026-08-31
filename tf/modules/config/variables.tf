variable "name" {
  description = "Name prefix for the recorder, delivery channel and role."
  type        = string
}

variable "bucket_id" {
  description = "Name of the bucket configuration history is delivered to."
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the bucket configuration history is delivered to."
  type        = string
}

variable "baseline_policy_json" {
  description = "Bucket policy statements to keep alongside the Config grants."
  type        = string
}

variable "kms_key_arn" {
  description = "Customer managed key used to encrypt delivered snapshots."
  type        = string
  default     = null
}

variable "include_global_resource_types" {
  description = "Record global resources such as IAM. Enable in exactly one region."
  type        = bool
  default     = true
}

variable "snapshot_delivery_frequency" {
  description = "How often a configuration snapshot is delivered."
  type        = string
  default     = "TwentyFour_Hours"
}

variable "managed_rules" {
  description = "Managed Config rules to create, as a map of rule name to source identifier."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
