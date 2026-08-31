resource "aws_guardduty_detector" "this" {
  enable                       = true
  finding_publishing_frequency = var.finding_publishing_frequency

  tags = merge(var.tags, { Name = var.name })
}

# Each of these is billed separately, so they are opt-in rather than default.
resource "aws_guardduty_detector_feature" "optional" {
  for_each = var.optional_features

  detector_id = aws_guardduty_detector.this.id
  name        = each.key
  status      = each.value ? "ENABLED" : "DISABLED"
}
