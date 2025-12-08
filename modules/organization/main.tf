terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

resource "aws_organizations_organization" "this" {
  feature_set = var.feature_set
}

locals {
  root_id = aws_organizations_organization.this.roots[0].id
}

resource "aws_organizations_organizational_unit" "ou" {
  for_each = { for ou in var.organizational_units : ou.name => ou }

  name      = each.value.name
  parent_id = local.root_id
}

resource "aws_organizations_account" "account" {
  for_each = { for account in var.accounts : account.name => account }

  name      = each.value.name
  email     = each.value.email
  role_name = coalesce(lookup(each.value, "role_name", null), "OrganizationAccountAccessRole")

  iam_user_access_to_billing = each.value.iam_user_access_to_billing ? "ALLOW" : "DENY"

  parent_id = lookup(each.value, "organizational_unit_name", null) != null ?
    aws_organizations_organizational_unit.ou[each.value.organizational_unit_name].id :
    local.root_id
}

output "root_id" {
  description = "The organization root ID."
  value       = local.root_id
}

output "organizational_unit_ids" {
  description = "Map of OU name to OU ID."
  value       = { for k, v in aws_organizations_organizational_unit.ou : k => v.id }
}

output "account_ids" {
  description = "Map of account name to account ID."
  value       = { for k, v in aws_organizations_account.account : k => v.id }
}
