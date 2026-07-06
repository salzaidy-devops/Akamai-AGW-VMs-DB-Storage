variable "tenant_id" {
  type = string
}

variable "subscription_id" {
  type = string
}

variable "client_id" {
  type = string
}

variable "client_secret" {
  type      = string
  sensitive = true
}

variable "location" {
  type = string
}

# HERE: Add more variables as needed for network

# ##################################################################
#
#
# ------------------ FOR VIRTUAL NETWORK VARIABLES ------------------
#
#
# ##################################################################

variable "vnet_pattern" {

  description = "VNet, subnets, and base NSG rules for the lab"

  type = object({

    name          = string
    address_space = list(string)


    subnets = object({
      app_gateway = object({
        name           = string
        address_prefix = string
        nsg_name       = string

        nsg_rules = optional(map(object({
          name                       = string
          priority                   = number
          direction                  = string
          access                     = string
          protocol                   = string
          source_port_range          = string
          destination_port_range     = string
          source_address_prefix      = string
          destination_address_prefix = string
        })), {})

      })


      virtual_machines = object({
        name           = string
        address_prefix = string
        nsg_name       = string

        nsg_rules = optional(map(object({
          name                       = string
          priority                   = number
          direction                  = string
          access                     = string
          protocol                   = string
          source_port_range          = string
          destination_port_range     = string
          source_address_prefix      = string
          destination_address_prefix = string
        })), {})

      })


      private_endpoints = object({
        name           = string
        address_prefix = string
        nsg_name       = string

        nsg_rules = optional(map(object({
          name                       = string
          priority                   = number
          direction                  = string
          access                     = string
          protocol                   = string
          source_port_range          = string
          destination_port_range     = string
          source_address_prefix      = string
          destination_address_prefix = string
        })), {})

      })

      postgresql = object({
        name           = string
        address_prefix = string
        nsg_name       = string

        nsg_rules = optional(map(object({
          name                       = string
          priority                   = number
          direction                  = string
          access                     = string
          protocol                   = string
          source_port_range          = string
          destination_port_range     = string
          source_address_prefix      = string
          destination_address_prefix = string
        })), {})

      })

    })
  })
}





# ##################################################################
#
#
# ------------------ FOR VIRTUAL MACHINE VARIABLES ------------------
#
#
# ##################################################################

variable "linux_vm_pattern" {
  description = "Linux VM configuration"

  type = map(object({
    name           = string
    size           = string
    admin_username = string
    ssh_public_key = string

    subnet_id            = string
    private_ip_address   = string
    public_ip_enabled    = optional(bool, true)
    public_ip_allocation = optional(string, "Static")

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

# ##################################################################
#
# ------------------ FOR KEY VAULT VARIABLES ------------------
#
# ##################################################################

variable "keyvault_pattern" {
  description = "Key Vault configuration"
  type        = any
}


# ##################################################################
#
#
# ------------------ FOR APPLICATION GATEWAY VARIABLES ------------------
#
#
# ##################################################################

# variable "app_gateway_pattern" {
#   description = "Application Gateway configuration passed into the app_gateway module."

# }

