
terraform {
  backend "azurerm" {
    resource_group_name  = "newxxx"
    storage_account_name = "demostoragexxx999"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"

    use_cli = true
  }
}
