
output "vnet" {
  description = "Full virtual network object."
  value       = azurerm_virtual_network.this
}

output "vnet_id" {
  description = "ID of the virtual network."
  value = azurerm_virtual_network.this.id
}

output "app_gateway_subnet_id" {
  description = "ID of the Application Gateway subnet."
  value       = azurerm_subnet.app_gateway.id
}

output "vm_subnet_id" {
  description = "ID of the Virtual Machines subnet."
  value       = azurerm_subnet.virtual_machines.id
}

output "private_endpoints_subnet_id" {
  description = "ID of the Private Endpoints subnet."
  value       = azurerm_subnet.private_endpoints.id
}

output "postgresql_subnet_id" {
  description = "ID of the PostgreSQL subnet."
  value       = azurerm_subnet.postgresql.id
}

output "postgresql_private_dns_zone_id" {
  description = "ID of the PostgreSQL private DNS zone."
  value       = azurerm_private_dns_zone.postgresql.id
}


output "blob_private_dns_zone_id" {
  description = "ID of the Blob private DNS zone."
  value = azurerm_private_dns_zone.blob.id
}

# output "subnet_ids" {
#   value = {
#     app_gateway      = azurerm_subnet.app_gateway.id
#     virtual_machines = azurerm_subnet.virtual_machines.id
#     private_endpoints = azurerm_subnet.private_endpoints.id
#     postgresql       = azurerm_subnet.postgresql.id
#   }
# }