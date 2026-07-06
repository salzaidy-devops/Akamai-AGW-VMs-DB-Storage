variable "context" {
  type = map(string)
}

variable "resource_group_name" {
  description = "Name of the resource group where the virtual network will be created."
  type        = string
}

variable "location" {
  description = "Azure region where the virtual network will be created."
  type        = string
}

variable "postgresql_subnet_id" {
  description = "The ID of the subnet where the PostgreSQL server will be deployed."
  type        = string
}
variable "postgresql_private_dns_zone_id" {
  description = "The ID of the private DNS zone for PostgreSQL."
  type        = string
}