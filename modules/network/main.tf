
#=========================================================
# Virtual Network
#=========================================================

resource "azurerm_virtual_network" "this" {
  name                = var.vnet_pattern.name
  location            = var.location
  resource_group_name = var.resource_group_name

  address_space = var.vnet_pattern.address_space
}

#=========================================================
# Application Gateway Subnet
#=========================================================

resource "azurerm_subnet" "app_gateway" {
  name                 = var.vnet_pattern.subnets.app_gateway.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name

  address_prefixes = [
    var.vnet_pattern.subnets.app_gateway.address_prefix
  ]
}

#=========================================================
# Virtual Machines Subnet
#=========================================================

resource "azurerm_subnet" "virtual_machines" {
  name                 = var.vnet_pattern.subnets.virtual_machines.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name

  address_prefixes = [
    var.vnet_pattern.subnets.virtual_machines.address_prefix
  ]
}

#=========================================================
# Private Services Subnet
#=========================================================

resource "azurerm_subnet" "private_endpoints" {
  name                 = var.vnet_pattern.subnets.private_endpoints.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name

  address_prefixes = [
    var.vnet_pattern.subnets.private_endpoints.address_prefix
  ]
}

#=========================================================
# PostgreSQL Subnet
#=========================================================

resource "azurerm_subnet" "postgresql" {
  name                 = var.vnet_pattern.subnets.postgresql.name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this.name

  address_prefixes = [
    var.vnet_pattern.subnets.postgresql.address_prefix
  ]

  delegation {
    name = "postgresql-delegation"

    service_delegation {
      name = "Microsoft.DBforPostgreSQL/flexibleServers"

      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
        "Microsoft.Network/virtualNetworks/subnets/prepareNetworkPolicies/action"
      ]
    }
  }
}


#=========================================================
# Private DNS zone for PostgreSQL
#=========================================================

resource "azurerm_private_dns_zone" "postgresql" {
  name                = "private.postgres.database.azure.com"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "postgresql" {
  name                  = "pdns-postgres-vnet-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.postgresql.name
  virtual_network_id    = azurerm_virtual_network.this.id
}


#=========================================================
# Private DNS zone for Private Endpoints (Blob Storage)
#=========================================================

resource "azurerm_private_dns_zone" "blob" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob" {
  name                  = "pdns-blob-vnet-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.blob.name
  virtual_network_id    = azurerm_virtual_network.this.id
}


#=========================================================
# NSGs
#=========================================================

resource "azurerm_network_security_group" "app_gateway" {
  name                = var.vnet_pattern.subnets.app_gateway.nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_network_security_group" "virtual_machines" {
  name                = var.vnet_pattern.subnets.virtual_machines.nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azurerm_network_security_group" "private_endpoints" {
  name                = var.vnet_pattern.subnets.private_endpoints.nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name
}

#=========================================================
# Subnets Rules
#=========================================================

resource "azurerm_network_security_rule" "app_gateway" {
  for_each = var.vnet_pattern.subnets.app_gateway.nsg_rules

  name                        = each.value.name
  priority                    = each.value.priority
  direction                   = each.value.direction
  access                      = each.value.access
  protocol                    = each.value.protocol
  source_port_range           = each.value.source_port_range
  destination_port_range      = each.value.destination_port_range
  source_address_prefix       = each.value.source_address_prefix
  destination_address_prefix  = each.value.destination_address_prefix

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_gateway.name
}

resource "azurerm_network_security_rule" "virtual_machines" {
  for_each = var.vnet_pattern.subnets.virtual_machines.nsg_rules

  name                        = each.value.name
  priority                    = each.value.priority
  direction                   = each.value.direction
  access                      = each.value.access
  protocol                    = each.value.protocol
  source_port_range           = each.value.source_port_range
  destination_port_range      = each.value.destination_port_range
  source_address_prefix       = each.value.source_address_prefix
  destination_address_prefix  = each.value.destination_address_prefix

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.virtual_machines.name
}

resource "azurerm_network_security_rule" "private_endpoints" {
  for_each = var.vnet_pattern.subnets.private_endpoints.nsg_rules

  name                        = each.value.name
  priority                    = each.value.priority
  direction                   = each.value.direction
  access                      = each.value.access
  protocol                    = each.value.protocol
  source_port_range           = each.value.source_port_range
  destination_port_range      = each.value.destination_port_range
  source_address_prefix       = each.value.source_address_prefix
  destination_address_prefix  = each.value.destination_address_prefix

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.private_endpoints.name
}

#=========================================================
# NSG Associations
#=========================================================

resource "azurerm_subnet_network_security_group_association" "app_gateway" {
  subnet_id                 = azurerm_subnet.app_gateway.id
  network_security_group_id = azurerm_network_security_group.app_gateway.id
}

resource "azurerm_subnet_network_security_group_association" "virtual_machines" {
  subnet_id                 = azurerm_subnet.virtual_machines.id
  network_security_group_id = azurerm_network_security_group.virtual_machines.id
}

resource "azurerm_subnet_network_security_group_association" "private_endpoints" {
  subnet_id                 = azurerm_subnet.private_endpoints.id
  network_security_group_id = azurerm_network_security_group.private_endpoints.id
}