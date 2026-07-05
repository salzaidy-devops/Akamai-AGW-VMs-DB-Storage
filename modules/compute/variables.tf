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

variable "linux_vm_pattern" {
  type = map(object({
    name           = string
    size           = string
    admin_username = string
    ssh_public_key = string

    subnet_id                 = string
    private_ip_address        = string
    public_ip_enabled         = optional(bool, true)
    public_ip_allocation      = optional(string, "Static")

    image = object({
      publisher = string
      offer     = string
      sku       = string
      version   = string
    })

    os_disk = object({
      caching              = string
      storage_account_type = string
      disk_size_gb         = optional(number, 30)
    })

    custom_data = optional(string, null)
    tags        = optional(map(string), {})
  }))
}