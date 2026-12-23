terraform {
  required_version = ">= 1.9"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.42"
    }
  }
}

provider "azurerm" {
  # Shared keys are disabled on the lake, so the provider must use Entra ID too.
  storage_use_azuread = true

  features {}
}
