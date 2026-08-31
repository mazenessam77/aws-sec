# CloudFront scoped web ACLs exist only in us-east-1, so the caller passes the
# us-east-1 provider in for this module.
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.40"
    }
  }
}
