terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.management_region
}

locals {
  # Example OU layout and accounts; adjust to match your org.
  organizational_units = [
    {
      name = "sandbox"
    },
    {
      name = "workloads"
    }
  ]

  accounts = [
    {
      name                     = "sandbox"
      email                    = "sandbox@example.com"
      organizational_unit_name = "sandbox"
    },
    {
      name                     = "platform-shared"
      email                    = "platform-shared@example.com"
      organizational_unit_name = "workloads"
    }
  ]
}

module "organization" {
  source = "./modules/organization"

  feature_set          = var.organization_feature_set
  organizational_units = local.organizational_units
  accounts             = local.accounts
}

module "scp_guardrails" {
  source = "./modules/scp_guardrails"

  root_id                   = module.organization.root_id
  organizational_unit_ids   = module.organization.organizational_unit_ids
  approved_regions          = var.approved_regions
  allow_root_access_keys    = var.allow_root_access_keys
  require_mfa_for_root      = var.require_mfa_for_root
  disallow_public_s3_buckets = var.disallow_public_s3_buckets
}

# Example: apply a baseline to a single account.
# To target member accounts, configure an AWS provider with an assume_role
# into that account (e.g., OrganizationAccountAccessRole) and pass it via
# the providers meta-argument.
# module "account_baseline_sandbox" {
#   source = "./modules/account_baseline"
#   providers = {
#     aws = aws  # replace with an alias that assumes into the member account
#   }
#   vpc_cidr             = "10.10.0.0/16"
#   azs                  = ["us-east-1a", "us-east-1b"]
#   public_subnet_cidrs  = ["10.10.0.0/24", "10.10.1.0/24"]
#   private_subnet_cidrs = ["10.10.10.0/24", "10.10.11.0/24"]
#   log_bucket_name      = "platform-sandbox-logs"
#   trail_name           = "sandbox-org-trail"
#   management_account_id = var.management_account_id
#   deployment_role_name  = var.member_deployment_role_name
# }
