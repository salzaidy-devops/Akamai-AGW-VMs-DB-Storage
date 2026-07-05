resource "azurerm_public_ip" "this" {
  for_each = {
    for key, vm in var.linux_vm_pattern : key => vm
    if vm.public_ip_enabled
  }

  name                = "pip-${each.value.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = each.value.public_ip_allocation
  sku                 = "Standard"
}

resource "azurerm_network_interface" "this" {
  for_each = var.linux_vm_pattern

  name                = "nic-${each.value.name}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = each.value.subnet_id
    private_ip_address_allocation = "Static"
    private_ip_address            = each.value.private_ip_address
    public_ip_address_id          = each.value.public_ip_enabled ? azurerm_public_ip.this[each.key].id : null
  }
}

resource "azurerm_linux_virtual_machine" "this" {
  for_each = var.linux_vm_pattern

  name                = each.value.name
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = each.value.size
  admin_username      = each.value.admin_username

  network_interface_ids = [
    azurerm_network_interface.this[each.key].id
  ]

  disable_password_authentication = true

  admin_ssh_key {
    username   = each.value.admin_username
    public_key = each.value.ssh_public_key
  }

  source_image_reference {
    publisher = each.value.image.publisher
    offer     = each.value.image.offer
    sku       = each.value.image.sku
    version   = each.value.image.version
  }

  os_disk {
    caching              = each.value.os_disk.caching
    storage_account_type = each.value.os_disk.storage_account_type
    disk_size_gb         = each.value.os_disk.disk_size_gb
  }

  identity {
    type = "SystemAssigned"
  }

#   custom_data = each.value.custom_data == "nginx" ? base64encode(templatefile("${path.module}/cloud-init-nginx.yaml", {})) : each.value.custom_data == "api" ? base64encode(templatefile("${path.module}/cloud-init-api.yaml", {})) : null

  tags = each.value.tags
}