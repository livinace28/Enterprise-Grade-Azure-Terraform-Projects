terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.54"
    }
  }

  backend "azurerm" {
    resource_group_name  = "newxxxx"
    storage_account_name = "dexxxxx"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
    use_cli              = true
  }
}
