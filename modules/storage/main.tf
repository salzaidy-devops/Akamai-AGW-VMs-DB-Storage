

resource "azurerm_storage_account" "firmware" {
  name                     = "stswmlabfirmware01"
  resource_group_name = var.resource_group_name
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
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoints_subnet_id

  private_service_connection {
    name                           = "psc-stswmlabfirmware01-blob"
    private_connection_resource_id = azurerm_storage_account.firmware.id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name = "blob-dns-zone-group"

    private_dns_zone_ids = [
      var.blob_private_dns_zone_id
      # azurerm_private_dns_zone.blob.id
    ]
  }
}