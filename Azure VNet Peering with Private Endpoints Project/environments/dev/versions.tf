
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.8.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "newxxxxx"
    storage_account_name = "demostrxxxxx"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
    use_cli              = true
  }
}
