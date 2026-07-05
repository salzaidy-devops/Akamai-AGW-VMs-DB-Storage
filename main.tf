
resource "azurerm_resource_group" "vm_rg" {
  name     = "${local.context.project}-vm-rg-v2"
  location = var.location
  tags     = local.context
}

#=========================================================
# Network Resources
#=========================================================

module "network" {
  source = "./modules/network"

  context             = local.context
  resource_group_name = azurerm_resource_group.vm_rg.name
  location            = var.location

  # network module variables = root module variables
  vnet_pattern = var.vnet_pattern

}

#=========================================================
# Compute Resources
#=========================================================

module "compute" {
  source  = "./modules/compute"
  context = local.context

  location            = var.location
  resource_group_name = azurerm_resource_group.vm_rg.name

  linux_vm_pattern = {
    for key, vm in var.linux_vm_pattern : key => merge(vm, {
      subnet_id = module.network.vm_subnet_id
    })
  }
}

#=========================================================
# PostgreSQL Resources
#=========================================================

resource "azurerm_postgresql_flexible_server" "this" {
  name                = "psql-swm-lab-eastus2-private"
  resource_group_name = azurerm_resource_group.vm_rg.name
  location            = var.location

  version    = "16"
  sku_name   = "B_Standard_B1ms"
  storage_mb = 32768

  administrator_login    = "swmadmin"
  administrator_password = "YourStrongPasswordHere!"


  delegated_subnet_id = module.network.postgresql_subnet_id
  private_dns_zone_id = module.network.postgresql_private_dns_zone_id

  backup_retention_days = 7

  public_network_access_enabled = false


  lifecycle {
    ignore_changes = [
      zone
    ]
  }
  depends_on = [
    module.network
  ]

}

resource "azurerm_postgresql_flexible_server_database" "swmdb" {
  name      = "swmdb"
  server_id = azurerm_postgresql_flexible_server.this.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}


#=========================================================
# Storage blob Resources
#=========================================================

resource "azurerm_storage_account" "firmware" {
  name                     = "stswmlabfirmware01"
  resource_group_name      = azurerm_resource_group.vm_rg.name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  allow_nested_items_to_be_public = false
  public_network_access_enabled   = false
}

resource "azurerm_storage_container" "firmware" {
  name                  = "firmware"
  storage_account_id    = azurerm_storage_account.firmware.id
  container_access_type = "private"
}


resource "azurerm_private_endpoint" "blob" {
  name                = "pe-stswmlabfirmware01-blob"
  location            = var.location
  resource_group_name = azurerm_resource_group.vm_rg.name
  subnet_id           = module.network.private_endpoints_subnet_id

  private_service_connection {
    name                           = "psc-stswmlabfirmware01-blob"
    private_connection_resource_id = azurerm_storage_account.firmware.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "blob-dns-zone-group"

    private_dns_zone_ids = [
      module.network.blob_private_dns_zone_id
      # azurerm_private_dns_zone.blob.id
    ]
  }
}

# resource "azurerm_role_assignment" "swm_blob_contributor" {
#   scope                = azurerm_storage_account.firmware.id
#   role_definition_name = "Storage Blob Data Contributor"
#   principal_id         = module.compute.principal_ids["swm"]
# }

/*

module "app_gateway" {
  source = "./modules/app_gateway"

  context             = local.context
  resource_group_name = azurerm_resource_group.vm_rg.name
  location            = var.location

  app_gateway_subnet_id = module.network.app_gateway_subnet_id

  backend_private_ip_addresses = module.compute.virtual_machine_private_ip_addresses_list

  app_gateway_pattern = var.app_gateway_pattern
}

*/