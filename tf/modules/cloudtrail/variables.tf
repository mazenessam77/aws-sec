variable "name" {
  description = "Name of the trail."
  type        = string
}

variable "bucket_id" {
  description = "Name of the bucket the trail delivers to."
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the bucket the trail delivers to."
  type        = string
}

variable "baseline_policy_json" {
  description = "Bucket policy statements to keep alongside the CloudTrail grants."
  type        = string
}

variable "kms_key_arn" {
  description = "Customer managed key used to encrypt log files."
  type        = string
  default     = null
}

variable "is_multi_region_trail" {
  description = "Record events from every region rather than only this one."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
