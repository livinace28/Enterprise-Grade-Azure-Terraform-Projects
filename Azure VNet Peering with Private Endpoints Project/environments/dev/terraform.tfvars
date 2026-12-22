
# --------------------------------------------------
# Azure Subscription
# --------------------------------------------------

subscription_id = "xxxxxxxx111111111"

# --------------------------------------------------
# General Configuration
# --------------------------------------------------

location = "Central India"

tags = {
  environment = "dev"
  project     = "vnet-peering"
  managed_by  = "terraform"
  owner       = "learning"
}


# --------------------------------------------------
# Resource Group
# --------------------------------------------------

resource_group_name = "rg-vnet-peering-dev"


# --------------------------------------------------
# Virtual Networks
# --------------------------------------------------

vnet1_name = "vnet-workload-dev"

vnet1_address_space = [
  "10.10.0.0/16"
]

vnet2_name = "vnet-application-dev"

vnet2_address_space = [
  "10.20.0.0/16"
]


# --------------------------------------------------
# Subnets
# --------------------------------------------------

vm_subnet_name = "snet-vm-dev"

vm_subnet_address_prefixes = [
  "10.10.1.0/24"
]

app_integration_subnet_name = "snet-app-integration-dev"

app_integration_subnet_address_prefixes = [
  "10.20.1.0/26"
]

private_endpoint_subnet_name = "snet-private-endpoint-dev"

private_endpoint_subnet_address_prefixes = [
  "10.20.2.0/24"
]


# --------------------------------------------------
# Network Security Group
# --------------------------------------------------

nsg_name = "nsg-vm-dev"

nsg_security_rules = []


# --------------------------------------------------
# Linux Virtual Machines
# --------------------------------------------------

vm_names = [
  "vm-workload-dev-01",
  "vm-workload-dev-02"
]

vm_size = "Standard_B2s"

admin_username = "azureadmin"

admin_ssh_public_key_path = "~/.ssh/azure_vm.pub"

os_disk_size_gb = 30


# --------------------------------------------------
# VNet Peering
# --------------------------------------------------

vnet1_to_vnet2_peering_name = "peer-workload-to-application"

vnet2_to_vnet1_peering_name = "peer-application-to-workload"

allow_forwarded_traffic = false


# --------------------------------------------------
# Storage Account
# --------------------------------------------------

# Replace with a globally unique name.
storage_account_name = "xxxxxxxxstr1116"

storage_account_tier             = "Standard"
storage_account_replication_type = "LRS"


# --------------------------------------------------
# Private Endpoints
# --------------------------------------------------

storage_private_endpoint_name = "pe-storage-blob-dev"

webapp_private_endpoint_name = "pe-webapp-sites-dev"


# --------------------------------------------------
# Private DNS
# --------------------------------------------------

storage_private_dns_zone_name = "privatelink.blob.core.windows.net"

webapp_private_dns_zone_name = "privatelink.azurewebsites.net"


# --------------------------------------------------
# App Service Plan
# --------------------------------------------------

app_service_plan_name    = "asp-vnet-peering-dev"
app_service_plan_sku     = "S1"
app_service_worker_count = 1


# --------------------------------------------------
# Web App
# --------------------------------------------------

# Replace with a globally unique Web App name.
web_app_name = "mywebappxxxx111"

web_app_python_version = "3.12"

web_app_always_on = true

web_app_settings = {
  ENVIRONMENT = "development"
  PROJECT     = "vnet-peering"
}
