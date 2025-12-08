variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
  default     = "platform"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "azs" {
  description = "List of availability zones to use (must align with subnet CIDRs)."
  type        = list(string)
  validation {
    condition     = length(var.azs) >= 2
    error_message = "Provide at least two AZs."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets (length must match azs)."
  type        = list(string)
  validation {
    condition     = length(var.public_subnet_cidrs) == length(var.azs)
    error_message = "public_subnet_cidrs length must match azs length."
  }
  validation {
    condition     = length(var.public_subnet_cidrs) > 0
    error_message = "Provide at least one public subnet CIDR."
  }
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets (length must match azs)."
  type        = list(string)
  validation {
    condition     = length(var.private_subnet_cidrs) == length(var.azs)
    error_message = "private_subnet_cidrs length must match azs length."
  }
  validation {
    condition     = length(var.private_subnet_cidrs) > 0
    error_message = "Provide at least one private subnet CIDR."
  }
}

variable "log_bucket_name" {
  description = "Name for the centralized log bucket."
  type        = string
}

variable "trail_name" {
  description = "Name for the organization CloudTrail."
  type        = string
}

variable "is_organization_trail" {
  description = "Set to true only when running from the management account to create an organization-wide trail."
  type        = bool
  default     = false
}

variable "management_account_id" {
  description = "Management account ID allowed to assume the deployment role."
  type        = string
}

variable "deployment_role_name" {
  description = "IAM role name to create for cross-account deployments."
  type        = string
  default     = "PlatformDeploymentRole"
}

variable "tags" {
  description = "Common tags applied to resources."
  type        = map(string)
  default     = {}
}
