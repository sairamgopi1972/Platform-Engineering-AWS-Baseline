output "organizational_unit_ids" {
  description = "Map of OU name to OU ID."
  value       = module.organization.organizational_unit_ids
}

output "account_ids" {
  description = "Map of account name to account ID."
  value       = module.organization.account_ids
}

output "root_id" {
  description = "Organization root ID."
  value       = module.organization.root_id
}
