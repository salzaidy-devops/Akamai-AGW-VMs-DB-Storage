data "azurerm_client_config" "current" {}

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

module "postgresql" {
  source  = "./modules/postgresql"
  context = local.context

  location                       = var.location
  resource_group_name            = azurerm_resource_group.vm_rg.name
  postgresql_subnet_id           = module.network.postgresql_subnet_id
  postgresql_private_dns_zone_id = module.network.postgresql_private_dns_zone_id

  # postgresql module variables = root module variables
  # postgresql_pattern = var.postgresql_pattern
  depends_on = [
    module.network
  ]


}

#=========================================================
# Storage blob Resources
#=========================================================

module "storage" {
  source  = "./modules/storage"
  context = local.context

  location                    = var.location
  resource_group_name         = azurerm_resource_group.vm_rg.name
  vnet_id                     = module.network.vnet_id
  private_endpoints_subnet_id = module.network.private_endpoints_subnet_id
  blob_private_dns_zone_id    = module.network.blob_private_dns_zone_id

  # storage module variables = root module variables
  # storage_pattern = var.storage_pattern

}

#=========================================================
# Key Vault Resources
#=========================================================

module "keyvault" {

  source = "./modules/keyvault"

  context = local.context

  location            = var.location
  resource_group_name = azurerm_resource_group.vm_rg.name

  tenant_id      = data.azurerm_client_config.current.tenant_id
  key_vault_name = local.names.key_vault

  vm_principal_ids = module.compute.principal_ids

  # vnet_id                     = module.network.vnet_id
  # private_endpoints_subnet_id = module.network.private_endpoints_subnet_id

  # keyvault_pattern = var.keyvault_pattern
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