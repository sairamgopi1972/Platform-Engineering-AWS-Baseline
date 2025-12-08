variable "root_id" {
  description = "Organization root ID to which policies are attached."
  type        = string
}

variable "organizational_unit_ids" {
  description = "Map of OU name to OU ID for policy attachments."
  type        = map(string)
  default     = {}
}

variable "approved_regions" {
  description = "Regions allowed for workloads by SCP guardrails. Empty list disables the policy."
  type        = list(string)
  default     = []
}

variable "allow_root_access_keys" {
  description = "If false, deny creation/update of root access keys."
  type        = bool
  default     = false
}

variable "require_mfa_for_root" {
  description = "If true, deny API calls by root when MFA is not present."
  type        = bool
  default     = true
}

variable "disallow_public_s3_buckets" {
  description = "If true, deny S3 bucket ACLs that make buckets public."
  type        = bool
  default     = true
}
