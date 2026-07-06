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

variable "vnet_id" {
    description = "The ID of the virtual network where the private endpoint will be created."
    type        = string
}
variable "private_endpoints_subnet_id" {
    description = "The ID of the subnet where the private endpoint will be created."
    type        = string
}

variable "blob_private_dns_zone_id" {
    description = "The ID of the private DNS zone for blob storage."
    type        = string
}