variable "name" {
  description = "Name prefix applied to compute resources."
  type        = string
}

variable "region" {
  description = "Region the instances run in, passed through to boot scripts."
  type        = string
}

variable "subnet_ids" {
  description = "Subnets the autoscaling group places instances in."
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group attached to the instances."
  type        = string
}

variable "instance_profile_name" {
  description = "IAM instance profile attached to the instances."
  type        = string
}

variable "target_group_arn" {
  description = "Target group the autoscaling group registers instances with."
  type        = string
}

variable "ami_id" {
  description = "AMI to launch. Null resolves the latest Amazon Linux 2023 image."
  type        = string
  default     = null
}

variable "instance_type" {
  description = "Instance type for the application tier."
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "EC2 key pair for SSH. Null relies on Session Manager instead."
  type        = string
  default     = null
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GiB."
  type        = number
  default     = 20
}

variable "app_port" {
  description = "Port the Express server listens on and the load balancer targets."
  type        = number
  default     = 8080
}

variable "app_repository_url" {
  description = "Git repository cloned onto the instance at boot."
  type        = string
}

variable "db_secret_arn" {
  description = "Secrets Manager ARN holding the database connection details."
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key used for EBS and log encryption."
  type        = string
  default     = null
}

variable "log_group_name" {
  description = "CloudWatch log group for application logs."
  type        = string
}

variable "log_retention_in_days" {
  description = "How long application logs are kept."
  type        = number
  default     = 30
}

variable "min_size" {
  description = "Minimum number of instances."
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of instances."
  type        = number
  default     = 3
}

variable "desired_capacity" {
  description = "Starting number of instances."
  type        = number
  default     = 2
}

variable "cpu_target_utilization" {
  description = "Average CPU percentage the scaling policy holds."
  type        = number
  default     = 60
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
