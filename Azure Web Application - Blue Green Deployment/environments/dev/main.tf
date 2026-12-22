module "resource_group" {
  source = "../../modules/resource_group"

  resource_group_name = var.resource_group_name
  location            = var.location

  tags = {
    project     = "webapp-bluegreen"
    environment = "dev"
    managed_by  = "terraform"
  }
}

module "networking" {
  source = "../../modules/networking"

  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location

  vnet_name          = var.vnet_name
  vnet_address_space = var.vnet_address_space

  web_subnet_name             = "snet-web"
  web_subnet_address_prefixes = ["10.20.1.0/24"]

  integration_subnet_name             = "snet-appservice-integration"
  integration_subnet_address_prefixes = ["10.20.2.0/27"]
}

module "storage_account" {
  source = "../../modules/storage_account"

  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location

  storage_account_name = var.storage_account_name
  container_name       = "app-files"

  tags = {
    project     = "webapp-bluegreen"
    environment = "dev"
    managed_by  = "terraform"
  }
}

data "azurerm_client_config" "current" {}

module "storage_iam" {
  source = "../../modules/iam"

  scope                = module.storage_account.storage_account_id
  principal_id         = data.azurerm_client_config.current.object_id
  role_definition_name = "Storage Blob Data Contributor"
}

module "app_service_plan" {
  source = "../../modules/app_service_plan"

  name                = var.app_service_plan_name
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location

  sku_name = "S1"

  tags = {
    project     = "webapp-bluegreen"
    environment = "dev"
    managed_by  = "terraform"
  }
}

module "web_app" {
  source = "../../modules/web_app"

  name                = var.web_app_name
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location
  service_plan_id     = module.app_service_plan.app_service_plan_id

  integration_subnet_id = module.networking.integration_subnet_id

  tags = {
    project     = "webapp-bluegreen"
    environment = "dev"
    managed_by  = "terraform"
  }
}


module "web_app_slot" {
  source = "../../modules/web_app_slot"

  name           = "stage"
  app_service_id = module.web_app.web_app_id

  integration_subnet_id = module.networking.integration_subnet_id

  tags = {
    project     = "webapp-bluegreen"
    environment = "stage"
    managed_by  = "terraform"
  }
}


module "web_app_storage_iam" {
  source = "../../modules/iam"

  scope                = module.storage_account.storage_account_id
  principal_id         = module.web_app.web_app_identity_principal_id
  role_definition_name = "Storage Blob Data Contributor"
}

module "web_app_slot_storage_iam" {
  source = "../../modules/iam"

  scope                = module.storage_account.storage_account_id
  principal_id         = module.web_app_slot.slot_identity_principal_id
  role_definition_name = "Storage Blob Data Contributor"
}
