


resource "azurerm_postgresql_flexible_server" "this" {
  name                = "psql-swm-lab-eastus2-private"
  resource_group_name = var.resource_group_name
  location            = var.location

  version    = "16"
  sku_name   = "B_Standard_B1ms"
  storage_mb = 32768

  administrator_login    = "swmadmin"
  administrator_password = "YourStrongPasswordHere!"


  delegated_subnet_id = var.postgresql_subnet_id
  private_dns_zone_id = var.postgresql_private_dns_zone_id

  backup_retention_days = 7

  public_network_access_enabled = false


  lifecycle {
    ignore_changes = [
      zone
    ]
  }

}

resource "azurerm_postgresql_flexible_server_database" "swmdb" {
  name      = "swmdb"
  server_id = azurerm_postgresql_flexible_server.this.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}