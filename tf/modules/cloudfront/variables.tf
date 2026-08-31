variable "name" {
  description = "Name used as the distribution comment and in tags."
  type        = string
}

variable "origin_domain_name" {
  description = "DNS name of the load balancer serving the API."
  type        = string
}

variable "spa_bucket_domain_name" {
  description = "Regional domain name of the bucket holding the compiled client."
  type        = string
}

variable "spa_error_codes" {
  description = "Origin error codes rewritten to the SPA entry point so client side routing works."
  type        = list(number)
  default     = [403, 404]
}

variable "origin_protocol" {
  description = "How CloudFront connects to the origin: http-only or https-only."
  type        = string
  default     = "http-only"

  validation {
    condition     = contains(["http-only", "https-only"], var.origin_protocol)
    error_message = "origin_protocol must be http-only or https-only."
  }
}

variable "origin_read_timeout" {
  description = "Seconds CloudFront waits for a response from the origin."
  type        = number
  default     = 30
}

variable "enable_origin_verify" {
  description = "Add the origin verify header to every origin request."
  type        = bool
  default     = false
}

variable "origin_verify_header" {
  description = "Header added to origin requests so the load balancer can recognise them."
  type        = string
  default     = "X-Origin-Verify"
}

variable "origin_verify_secret" {
  description = "Value carried by the origin verify header. Null omits the header."
  type        = string
  default     = null
  sensitive   = true
}

variable "api_path_pattern" {
  description = "Path pattern served without caching."
  type        = string
  default     = "/api/*"
}

variable "aliases" {
  description = "Alternate domain names served by the distribution. Requires certificate_arn."
  type        = list(string)
  default     = []
}

variable "certificate_arn" {
  description = "ACM certificate in us-east-1 for the aliases. Null uses the CloudFront certificate."
  type        = string
  default     = null
}

variable "minimum_protocol_version" {
  description = "Minimum TLS version accepted from viewers when a certificate is supplied."
  type        = string
  default     = "TLSv1.2_2021"
}

variable "web_acl_arn" {
  description = "ARN of the WAF web ACL to associate. Null leaves the distribution unprotected."
  type        = string
  default     = null
}

variable "price_class" {
  description = "Edge locations the distribution uses."
  type        = string
  default     = "PriceClass_100"
}

variable "geo_restriction_type" {
  description = "none, whitelist or blacklist."
  type        = string
  default     = "none"
}

variable "geo_restriction_locations" {
  description = "Country codes the restriction applies to."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}
