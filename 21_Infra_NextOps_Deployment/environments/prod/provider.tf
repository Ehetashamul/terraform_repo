terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-devopsinsiders"
    storage_account_name = "distore758432"
    container_name       = "prod-tfstate"
    key                  = "terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}
