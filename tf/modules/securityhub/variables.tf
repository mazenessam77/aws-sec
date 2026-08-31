variable "standards" {
  description = "Security standards to subscribe to, as a map of key to the standards path after the region prefix."
  type        = map(string)
  default     = {}
}

variable "product_integrations" {
  description = "AWS product integrations to subscribe to, as a map of key to product name."
  type        = map(string)
  default     = {}
}
