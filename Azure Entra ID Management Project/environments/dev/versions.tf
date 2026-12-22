
terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.10.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "newxxxxxxx"
    storage_account_name = "demostrxxxxxxx"
    container_name       = "tfstate"
    key                  = "entra-id-dev.tfstate"

    use_cli          = true
    use_azuread_auth = true
  }
}

