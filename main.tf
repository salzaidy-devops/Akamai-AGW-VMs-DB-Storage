
resource "azurerm_resource_group" "vm_rg" {
  name     = "${local.context.project}-vm-rg-v2"
  location = var.location
  tags     = local.context
}


module "network" {
  source = "./modules/network"

  context             = local.context
  resource_group_name = azurerm_resource_group.vm_rg.name
  location            = var.location

  # network module variables = root module variables
  vnet_pattern = var.vnet_pattern

}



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


resource "azurerm_postgresql_flexible_server" "this" {
  name                = "psql-swm-lab-eastus2-private"
  resource_group_name = azurerm_resource_group.vm_rg.name
  location            = var.location

  version                = "16"
  sku_name   = "B_Standard_B1ms"
  storage_mb = 32768

  administrator_login    = "swmadmin"
  administrator_password = "YourStrongPasswordHere!"


  delegated_subnet_id = module.network.postgresql_subnet_id
  private_dns_zone_id = module.network.postgresql_private_dns_zone_id

  backup_retention_days = 7

    public_network_access_enabled = false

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