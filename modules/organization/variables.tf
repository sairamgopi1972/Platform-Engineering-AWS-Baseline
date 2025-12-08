variable "feature_set" {
  description = "Feature set for AWS Organizations (e.g., ALL)."
  type        = string
  default     = "ALL"
}

variable "organizational_units" {
  description = "List of organizational units to create under the root."
  type = list(object({
    name = string
  }))
  default = []
}

variable "accounts" {
  description = "Accounts to create and place in the organization."
  type = list(object({
    name                     = string
    email                    = string
    organizational_unit_name = optional(string)
    role_name                = optional(string)
    iam_user_access_to_billing = optional(bool, false)
  }))
  default = []
}
