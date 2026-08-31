data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "key" {
  statement {
    sid    = "AccountAdmin"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = length(var.service_principals) > 0 ? [1] : []

    content {
      sid    = "ServiceUsage"
      effect = "Allow"

      principals {
        type        = "Service"
        identifiers = var.service_principals
      }

      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:CreateGrant",
        "kms:DescribeKey",
      ]

      resources = ["*"]
    }
  }

  # Autoscaling launches instances with encrypted root volumes through a grant,
  # so the role doing the launching needs both use of the key and permission to
  # create that grant. Without this a launch fails as InvalidKMSKey.InvalidState.
  dynamic "statement" {
    for_each = length(var.iam_principal_arns) > 0 ? [1] : []

    content {
      sid    = "PrincipalUsage"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.iam_principal_arns
      }

      actions = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncrypt*",
        "kms:GenerateDataKey*",
        "kms:DescribeKey",
      ]

      resources = ["*"]
    }
  }

  dynamic "statement" {
    for_each = length(var.iam_principal_arns) > 0 ? [1] : []

    content {
      sid    = "PrincipalGrantForAWSResources"
      effect = "Allow"

      principals {
        type        = "AWS"
        identifiers = var.iam_principal_arns
      }

      # The condition holds these to grants made on the principal's behalf by an
      # AWS service, so the role cannot mint arbitrary grants on this key.
      actions = [
        "kms:CreateGrant",
        "kms:ListGrants",
        "kms:RevokeGrant",
      ]

      resources = ["*"]

      condition {
        test     = "Bool"
        variable = "kms:GrantIsForAWSResource"
        values   = ["true"]
      }
    }
  }
}

resource "aws_kms_key" "this" {
  description             = var.description
  deletion_window_in_days = var.deletion_window_in_days
  enable_key_rotation     = var.enable_key_rotation
  policy                  = data.aws_iam_policy_document.key.json

  tags = merge(var.tags, { Name = "${var.name}-key" })
}

resource "aws_kms_alias" "this" {
  name          = "alias/${var.name}"
  target_key_id = aws_kms_key.this.key_id
}
