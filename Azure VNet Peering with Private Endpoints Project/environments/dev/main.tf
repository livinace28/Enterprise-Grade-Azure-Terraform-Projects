
# --------------------------------------------------
# Resource Group
# --------------------------------------------------

module "resource_group" {
  source = "../../modules/resource-group"

  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

# --------------------------------------------------
# Virtual Networks
# --------------------------------------------------

module "vnet1" {
  source = "../../modules/virtual-network"

  vnet_name           = var.vnet1_name
  address_space       = var.vnet1_address_space
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  tags                = var.tags
}

module "vnet2" {
  source = "../../modules/virtual-network"

  vnet_name           = var.vnet2_name
  address_space       = var.vnet2_address_space
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  tags                = var.tags
}

# --------------------------------------------------
# Subnets
# --------------------------------------------------

module "vm_subnet" {
  source = "../../modules/subnet"

  subnet_name          = var.vm_subnet_name
  resource_group_name  = module.resource_group.resource_group_name
  virtual_network_name = module.vnet1.vnet_name
  address_prefixes     = var.vm_subnet_address_prefixes

  private_endpoint_network_policies = "Disabled"
}

module "app_integration_subnet" {
  source = "../../modules/subnet"

  subnet_name          = var.app_integration_subnet_name
  resource_group_name  = module.resource_group.resource_group_name
  virtual_network_name = module.vnet2.vnet_name
  address_prefixes     = var.app_integration_subnet_address_prefixes

  delegation = {
    name = "Microsoft.Web.serverFarms"

    service_delegation = {
      name = "Microsoft.Web/serverFarms"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action"
      ]
    }
  }
}

module "private_endpoint_subnet" {
  source = "../../modules/subnet"

  subnet_name          = var.private_endpoint_subnet_name
  resource_group_name  = module.resource_group.resource_group_name
  virtual_network_name = module.vnet2.vnet_name
  address_prefixes     = var.private_endpoint_subnet_address_prefixes

  private_endpoint_network_policies = "Disabled"
}

# --------------------------------------------------
# Network Security Group
# --------------------------------------------------

module "nsg" {
  source = "../../modules/network-security-group"

  nsg_name            = var.nsg_name
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  security_rules      = var.nsg_security_rules
  tags                = var.tags
}

resource "azurerm_subnet_network_security_group_association" "vm_subnet" {
  subnet_id                 = module.vm_subnet.subnet_id
  network_security_group_id = module.nsg.nsg_id
}

# --------------------------------------------------
# Linux Virtual Machines
# --------------------------------------------------

module "virtual_machines" {
  source   = "../../modules/virtual-machine"
  for_each = toset(var.vm_names)

  vm_name             = each.value
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  subnet_id           = module.vm_subnet.subnet_id

  vm_size              = var.vm_size
  admin_username       = var.admin_username
  admin_ssh_public_key = file(pathexpand(var.admin_ssh_public_key_path))
  os_disk_size_gb      = var.os_disk_size_gb

  tags = var.tags

  depends_on = [
    azurerm_subnet_network_security_group_association.vm_subnet
  ]
}

# --------------------------------------------------
# Bidirectional VNet Peering
# --------------------------------------------------

module "vnet_peering" {
  source = "../../modules/vnet-peering"

  vnet1_to_vnet2_peering_name = var.vnet1_to_vnet2_peering_name
  vnet2_to_vnet1_peering_name = var.vnet2_to_vnet1_peering_name

  vnet1_name = module.vnet1.vnet_name
  vnet2_name = module.vnet2.vnet_name

  vnet1_id = module.vnet1.vnet_id
  vnet2_id = module.vnet2.vnet_id

  vnet1_resource_group_name = module.resource_group.resource_group_name
  vnet2_resource_group_name = module.resource_group.resource_group_name

  allow_forwarded_traffic = var.allow_forwarded_traffic
}

# --------------------------------------------------
# Storage Account
# --------------------------------------------------

module "storage_account" {
  source = "../../modules/storage-account"

  storage_account_name     = var.storage_account_name
  resource_group_name      = module.resource_group.resource_group_name
  location                 = var.location
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_account_replication_type

  tags = var.tags
}

# --------------------------------------------------
# Private DNS - Blob Storage
# --------------------------------------------------

module "private_dns_storage" {
  source = "../../modules/private-dns"

  private_dns_zone_name = var.storage_private_dns_zone_name
  resource_group_name   = module.resource_group.resource_group_name

  virtual_network_links = {
    workload = {
      name               = "link-workload-vnet-storage"
      virtual_network_id = module.vnet1.vnet_id
    }

    application = {
      name               = "link-application-vnet-storage"
      virtual_network_id = module.vnet2.vnet_id
    }
  }

  tags = var.tags
}

# --------------------------------------------------
# Private DNS - Azure Web App
# --------------------------------------------------

module "private_dns_webapp" {
  source = "../../modules/private-dns"

  private_dns_zone_name = var.webapp_private_dns_zone_name
  resource_group_name   = module.resource_group.resource_group_name

  virtual_network_links = {
    workload = {
      name               = "link-workload-vnet-webapp"
      virtual_network_id = module.vnet1.vnet_id
    }

    application = {
      name               = "link-application-vnet-webapp"
      virtual_network_id = module.vnet2.vnet_id
    }
  }

  tags = var.tags
}

# --------------------------------------------------
# Linux App Service Plan
# --------------------------------------------------

module "app_service_plan" {
  source = "../../modules/app-service-plan"

  app_service_plan_name = var.app_service_plan_name
  resource_group_name   = module.resource_group.resource_group_name
  location              = var.location
  sku_name              = var.app_service_plan_sku
  worker_count          = var.app_service_worker_count

  tags = var.tags
}

# --------------------------------------------------
# Linux Web App
# --------------------------------------------------

module "web_app" {
  source = "../../modules/web-app"

  web_app_name        = var.web_app_name
  resource_group_name = module.resource_group.resource_group_name
  location            = var.location
  app_service_plan_id = module.app_service_plan.app_service_plan_id

  python_version = var.web_app_python_version
  always_on      = var.web_app_always_on
  app_settings   = var.web_app_settings

  tags = var.tags
}

# --------------------------------------------------
# Storage Account Private Endpoint
# --------------------------------------------------

module "storage_private_endpoint" {
  source = "../../modules/private-endpoint"

  private_endpoint_name = var.storage_private_endpoint_name
  location              = var.location
  resource_group_name   = module.resource_group.resource_group_name
  subnet_id             = module.private_endpoint_subnet.subnet_id

  private_connection_resource_id = module.storage_account.storage_account_id
  subresource_names              = ["blob"]

  private_dns_zone_ids = [
    module.private_dns_storage.private_dns_zone_id
  ]

  tags = var.tags
}

# --------------------------------------------------
# Web App Private Endpoint
# --------------------------------------------------

module "webapp_private_endpoint" {
  source = "../../modules/private-endpoint"

  private_endpoint_name = var.webapp_private_endpoint_name
  location              = var.location
  resource_group_name   = module.resource_group.resource_group_name
  subnet_id             = module.private_endpoint_subnet.subnet_id

  private_connection_resource_id = module.web_app.web_app_id
  subresource_names              = ["sites"]

  private_dns_zone_ids = [
    module.private_dns_webapp.private_dns_zone_id
  ]

  tags = var.tags
}

# --------------------------------------------------
# Web App VNet Integration
# --------------------------------------------------

module "vnet_integration" {
  source = "../../modules/vnet-integration"

  web_app_id = module.web_app.web_app_id
  subnet_id  = module.app_integration_subnet.subnet_id
}
