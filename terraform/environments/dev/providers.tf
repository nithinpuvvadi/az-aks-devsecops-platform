terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16.0"
    }
    # Inside terraform { required_providers { ... } }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  backend "azurerm" {
    # Pass resource_group_name, storage_account_name, container_name, and key
    # via backend.hcl / -backend-config so environment-specific names stay out of code.
    use_azuread_auth = true
  }
}

provider "azurerm" {
  features {}
}
