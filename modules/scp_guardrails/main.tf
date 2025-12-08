terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

locals {
  targets = concat(
    [var.root_id],
    values(var.organizational_unit_ids)
  )
}

data "aws_iam_policy_document" "deny_unapproved_regions" {
  count = length(var.approved_regions) > 0 ? 1 : 0

  statement {
    sid    = "DenyNonApprovedRegions"
    effect = "Deny"
    actions = ["*"]
    resources = ["*"]
    condition {
      test     = "StringNotEquals"
      variable = "aws:RequestedRegion"
      values   = var.approved_regions
    }
  }
}

resource "aws_organizations_policy" "deny_unapproved_regions" {
  count = length(var.approved_regions) > 0 ? 1 : 0

  name        = "Deny-Unapproved-Regions"
  description = "Prevents usage outside the approved AWS regions."
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.deny_unapproved_regions[0].json
}

data "aws_iam_policy_document" "deny_root_access_keys" {
  count = var.allow_root_access_keys ? 0 : 1

  statement {
    sid    = "DenyRootAccessKeys"
    effect = "Deny"
    actions = [
      "iam:CreateAccessKey",
      "iam:UpdateAccessKey"
    ]
    resources = ["*"]
    condition {
      test     = "ArnLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:aws:iam::*:root"]
    }
  }
}

resource "aws_organizations_policy" "deny_root_access_keys" {
  count = var.allow_root_access_keys ? 0 : 1

  name        = "Deny-Root-Access-Keys"
  description = "Prevents creation or update of root access keys."
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.deny_root_access_keys[0].json
}

data "aws_iam_policy_document" "require_root_mfa" {
  count = var.require_mfa_for_root ? 1 : 0

  statement {
    sid    = "DenyRootWithoutMFA"
    effect = "Deny"
    actions = ["*"]
    resources = ["*"]
    condition {
      test     = "BoolIfExists"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["false"]
    }
    condition {
      test     = "ArnLike"
      variable = "aws:PrincipalArn"
      values   = ["arn:aws:iam::*:root"]
    }
  }
}

resource "aws_organizations_policy" "require_root_mfa" {
  count = var.require_mfa_for_root ? 1 : 0

  name        = "Require-Root-MFA"
  description = "Denies root API calls if MFA is not present."
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.require_root_mfa[0].json
}

data "aws_iam_policy_document" "deny_public_s3_acl" {
  count = var.disallow_public_s3_buckets ? 1 : 0

  statement {
    sid    = "DenyPublicS3Acl"
    effect = "Deny"
    actions = [
      "s3:PutBucketAcl"
    ]
    resources = ["*"]
    condition {
      test     = "StringLikeIfExists"
      variable = "s3:x-amz-acl"
      values   = [
        "public-read",
        "public-read-write",
        "authenticated-read"
      ]
    }
  }
}

resource "aws_organizations_policy" "deny_public_s3_acl" {
  count = var.disallow_public_s3_buckets ? 1 : 0

  name        = "Deny-Public-S3-Acl"
  description = "Blocks bucket ACL updates that make S3 buckets public."
  type        = "SERVICE_CONTROL_POLICY"
  content     = data.aws_iam_policy_document.deny_public_s3_acl[0].json
}

locals {
  policies = merge(
    length(aws_organizations_policy.deny_unapproved_regions) > 0 ? { "deny_unapproved_regions" = aws_organizations_policy.deny_unapproved_regions[0].id } : {},
    length(aws_organizations_policy.deny_root_access_keys) > 0 ? { "deny_root_access_keys" = aws_organizations_policy.deny_root_access_keys[0].id } : {},
    length(aws_organizations_policy.require_root_mfa) > 0 ? { "require_root_mfa" = aws_organizations_policy.require_root_mfa[0].id } : {},
    length(aws_organizations_policy.deny_public_s3_acl) > 0 ? { "deny_public_s3_acl" = aws_organizations_policy.deny_public_s3_acl[0].id } : {}
  )
}

resource "aws_organizations_policy_attachment" "root" {
  for_each = { for combo in setproduct(keys(local.policies), local.targets) : "${combo[0]}-${combo[1]}" => { policy_key = combo[0], target = combo[1] } }

  policy_id = local.policies[each.value.policy_key]
  target_id = each.value.target
}

output "policy_ids" {
  description = "Created SCP policy IDs keyed by friendly name."
  value       = local.policies
}
