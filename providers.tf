# Configure the Azure provider
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  // Optionally, you can configure the backend to store the Terraform state in HCP Terraform Cloud or another remote backend. 
  # For example, to use Terraform Cloud:
  # cloud {
  #   organization = "salzaidy"
  #   workspaces {
  #     name = "azure_jenkins_infra"
  #   }
  # }


}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id = var.subscription_id
  tenant_id       = var.tenant_id
  client_id       = var.client_id
  client_secret   = var.client_secret
}