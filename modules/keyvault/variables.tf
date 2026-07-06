variable "context" {}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "tenant_id" {
  type = string
}

variable "key_vault_name" {
  type = string
}

variable "vm_principal_ids" {
  type = map(string)
}

# variable "private_endpoints_subnet_id" {
#   type = string
# }

# variable "vnet_id" {
#   type = string
# }

# variable "keyvault_pattern" {
#   type = any
# }