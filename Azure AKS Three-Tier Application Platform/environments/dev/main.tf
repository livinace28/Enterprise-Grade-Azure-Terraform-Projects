
module "resource_group" {
  source = "../../modules/resource-group"

  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location
  tags     = var.tags
}

module "networking" {
  source = "../../modules/networking"

  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  vnet_name          = "vnet-${var.project_name}-${var.environment}"
  vnet_address_space = ["10.20.0.0/16"]

  aks_subnet_name             = "snet-aks-${var.environment}"
  aks_subnet_address_prefixes = ["10.20.0.0/22"]

  private_endpoint_subnet_name             = "snet-private-endpoints-${var.environment}"
  private_endpoint_subnet_address_prefixes = ["10.20.5.0/24"]

  tags = var.tags
}


module "container_registry" {
  source = "../../modules/container-registry"

  name                = "acraksplatformdev"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  sku  = "Standard"
  tags = var.tags
}


module "aks" {
  source = "../../modules/aks"

  cluster_name        = "${var.project_name}-${var.environment}"
  dns_prefix          = "aks-platform-dev"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  aks_subnet_id = module.networking.aks_subnet_id
  acr_id        = module.container_registry.acr_id

  node_vm_size   = "Standard_D2s_v3"
  node_count     = 2
  min_node_count = 1
  max_node_count = 3

  pod_cidr       = "10.244.0.0/16"
  service_cidr   = "10.0.0.0/16"
  dns_service_ip = "10.0.0.10"

  control_plane_identity_id = module.managed_identity.identity_id

  depends_on = [
    module.managed_identity
  ]

  tags = var.tags
}


module "sql_database" {
  source = "../../modules/sql-database"

  server_name         = "sql-aks-platform-dev"
  database_name       = "sqldb-platform-dev"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  administrator_login    = var.sql_admin_login
  administrator_password = var.sql_admin_password

  sku_name    = "S0"
  max_size_gb = 10

  tags = var.tags
}


module "private_dns" {
  source = "../../modules/private-dns"

  zone_name           = "privatelink.database.windows.net"
  resource_group_name = module.resource_group.resource_group_name
  virtual_network_id  = module.networking.vnet_id
  link_name           = "link-aks-platform-dev"

  registration_enabled = false

  tags = var.tags
}


module "sql_private_endpoint" {
  source = "../../modules/private-endpoint"

  name                = "pe-sql-aks-platform-dev"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  subnet_id           = module.networking.private_endpoint_subnet_id

  private_connection_resource_id = module.sql_database.sql_server_id

  subresource_names = ["sqlServer"]

  private_dns_zone_ids = [
    module.private_dns.private_dns_zone_id
  ]

  tags = var.tags
}


module "managed_identity" {
  source = "../../modules/managed-identity"

  identity_name       = "id-aks-platform-dev"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  role_definition_name = "Network Contributor"
  scope                = module.networking.aks_subnet_id

  tags = var.tags
}


data "azurerm_client_config" "current" {}

module "key_vault" {
  source = "../../modules/key-vault"

  name                = "kvaksplatformdev"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  tenant_id           = data.azurerm_client_config.current.tenant_id

  tags = var.tags
}

module "product_web_identity" {
  source = "../../modules/managed-identity"

  identity_name       = "id-product-web-dev"
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location

  role_definition_name = "Key Vault Crypto User"
  scope                = module.key_vault.key_vault_id

  tags = var.tags
}

resource "azurerm_federated_identity_credential" "product_web" {
  name = "fic-product-web-dev"

  user_assigned_identity_id = module.product_web_identity.identity_id

  issuer = module.aks.oidc_issuer_url

  subject = "system:serviceaccount:product-api:product-web"

  audience = [
    "api://AzureADTokenExchange"
  ]
}
