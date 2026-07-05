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