data "aws_partition" "current" {}
data "aws_region" "current" {}

resource "aws_securityhub_account" "this" {
  enable_default_standards  = false
  control_finding_generator = "SECURITY_CONTROL"
  auto_enable_controls      = true
}

resource "aws_securityhub_standards_subscription" "this" {
  for_each = var.standards

  standards_arn = "arn:${data.aws_partition.current.partition}:securityhub:${data.aws_region.current.region}::standards/${each.value}"

  depends_on = [aws_securityhub_account.this]
}

# GuardDuty and Config publish into Security Hub through these integrations.
resource "aws_securityhub_product_subscription" "this" {
  for_each = var.product_integrations

  product_arn = "arn:${data.aws_partition.current.partition}:securityhub:${data.aws_region.current.region}::product/aws/${each.value}"

  depends_on = [aws_securityhub_account.this]
}
