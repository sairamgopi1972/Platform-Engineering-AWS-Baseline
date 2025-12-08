variable "management_region" {
  description = "AWS region for management operations (e.g., us-east-1)."
  type        = string
}

variable "management_account_id" {
  description = "AWS Account ID for the management/organization root account."
  type        = string
}

variable "organization_feature_set" {
  description = "AWS Organizations feature set."
  type        = string
  default     = "ALL"
}

variable "approved_regions" {
  description = "Regions allowed for workloads by SCP guardrails."
  type        = list(string)
  default     = ["us-east-1", "us-west-2"]
}

variable "allow_root_access_keys" {
  description = "If false, an SCP denies creation of root access keys."
  type        = bool
  default     = false
}

variable "require_mfa_for_root" {
  description = "If true, an SCP enforces MFA for root user API access."
  type        = bool
  default     = true
}

variable "disallow_public_s3_buckets" {
  description = "If true, an SCP denies S3 PutBucketPolicy actions that make buckets public."
  type        = bool
  default     = true
}

variable "member_deployment_role_name" {
  description = "Name of the IAM role in member accounts used for provisioning (e.g., OrganizationAccountAccessRole)."
  type        = string
  default     = "OrganizationAccountAccessRole"
}
