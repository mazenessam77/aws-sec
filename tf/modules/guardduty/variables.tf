variable "name" {
  description = "Name tag for the detector."
  type        = string
}

variable "finding_publishing_frequency" {
  description = "How often findings are published to EventBridge."
  type        = string
  default     = "FIFTEEN_MINUTES"
}

variable "optional_features" {
  description = "Chargeable detector features to enable, as a map of feature name to enabled flag."
  type        = map(bool)
  default     = {}
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
