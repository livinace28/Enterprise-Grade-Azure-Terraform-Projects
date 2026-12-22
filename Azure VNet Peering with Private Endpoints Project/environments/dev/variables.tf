

# --------------------------------------------------
# Azure Subscription and General Configuration
# --------------------------------------------------

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for all resources"
  type        = string
  default     = "Central India"
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)

  default = {
    environment = "dev"
    project     = "vnet-peering"
    managed_by  = "terraform"
  }
}


# --------------------------------------------------
# Resource Group
# --------------------------------------------------

variable "resource_group_name" {
  description = "Name of the project resource group"
  type        = string
  default     = "rg-vnet-peering-dev"
}


# --------------------------------------------------
# Virtual Networks
# --------------------------------------------------

variable "vnet1_name" {
  description = "Workload virtual network name"
  type        = string
  default     = "vnet-workload-dev"
}

variable "vnet1_address_space" {
  description = "Workload VNet address space"
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "vnet2_name" {
  description = "Application virtual network name"
  type        = string
  default     = "vnet-application-dev"
}

variable "vnet2_address_space" {
  description = "Application VNet address space"
  type        = list(string)
  default     = ["10.20.0.0/16"]
}


# --------------------------------------------------
# Subnets
# --------------------------------------------------

variable "vm_subnet_name" {
  description = "Subnet for Linux virtual machines"
  type        = string
  default     = "snet-vm-dev"
}

variable "vm_subnet_address_prefixes" {
  description = "VM subnet address prefixes"
  type        = list(string)
  default     = ["10.10.1.0/24"]
}

variable "app_integration_subnet_name" {
  description = "Dedicated subnet for App Service VNet Integration"
  type        = string
  default     = "snet-app-integration-dev"
}

variable "app_integration_subnet_address_prefixes" {
  description = "App Service Integration subnet address prefixes"
  type        = list(string)
  default     = ["10.20.1.0/26"]
}

variable "private_endpoint_subnet_name" {
  description = "Subnet for Private Endpoints"
  type        = string
  default     = "snet-private-endpoint-dev"
}

variable "private_endpoint_subnet_address_prefixes" {
  description = "Private Endpoint subnet address prefixes"
  type        = list(string)
  default     = ["10.20.2.0/24"]
}


# --------------------------------------------------
# Network Security Group
# --------------------------------------------------

variable "nsg_name" {
  description = "Network Security Group name"
  type        = string
  default     = "nsg-vm-dev"
}

variable "nsg_security_rules" {
  description = "Custom NSG security rules"
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
  }))

  default = []
}


# --------------------------------------------------
# Linux Virtual Machines
# --------------------------------------------------

variable "vm_names" {
  description = "Names of Linux virtual machines"
  type        = list(string)

  default = [
    "vm-workload-dev-01",
    "vm-workload-dev-02"
  ]

  validation {
    condition     = length(var.vm_names) == 2 && length(distinct(var.vm_names)) == 2
    error_message = "Exactly two uniquely named virtual machines must be provided."
  }
}

variable "vm_size" {
  description = "Azure VM size"
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Linux VM administrator username"
  type        = string
  default     = "azureadmin"
}

variable "admin_ssh_public_key_path" {
  description = "Local path to the SSH public key"
  type        = string
  default     = "~/.ssh/azure_vm.pub"
}

variable "os_disk_size_gb" {
  description = "Linux VM OS disk size"
  type        = number
  default     = 30
}


# --------------------------------------------------
# VNet Peering
# --------------------------------------------------

variable "vnet1_to_vnet2_peering_name" {
  description = "Peering name from workload VNet to application VNet"
  type        = string
  default     = "peer-workload-to-application"
}

variable "vnet2_to_vnet1_peering_name" {
  description = "Peering name from application VNet to workload VNet"
  type        = string
  default     = "peer-application-to-workload"
}

variable "allow_forwarded_traffic" {
  description = "Allow forwarded traffic through VNet peering"
  type        = bool
  default     = false
}


# --------------------------------------------------
# Storage Account
# --------------------------------------------------

variable "storage_account_name" {
  description = "Globally unique Azure Storage Account name"
  type        = string

  validation {
    condition = (
      length(var.storage_account_name) >= 3 &&
      length(var.storage_account_name) <= 24 &&
      can(regex("^[a-z0-9]+$", var.storage_account_name))
    )

    error_message = "Storage Account name must contain 3-24 lowercase letters or numbers."
  }
}

variable "storage_account_tier" {
  description = "Storage Account performance tier"
  type        = string
  default     = "Standard"
}

variable "storage_account_replication_type" {
  description = "Storage Account replication type"
  type        = string
  default     = "LRS"
}


# --------------------------------------------------
# Private Endpoints
# --------------------------------------------------

variable "storage_private_endpoint_name" {
  description = "Storage Blob Private Endpoint name"
  type        = string
  default     = "pe-storage-blob-dev"
}

variable "webapp_private_endpoint_name" {
  description = "Web App Private Endpoint name"
  type        = string
  default     = "pe-webapp-sites-dev"
}


# --------------------------------------------------
# Private DNS
# --------------------------------------------------

variable "storage_private_dns_zone_name" {
  description = "Private DNS zone for Storage Blob"
  type        = string
  default     = "privatelink.blob.core.windows.net"
}

variable "webapp_private_dns_zone_name" {
  description = "Private DNS zone for Azure Web App"
  type        = string
  default     = "privatelink.azurewebsites.net"
}


# --------------------------------------------------
# App Service Plan
# --------------------------------------------------

variable "app_service_plan_name" {
  description = "Linux App Service Plan name"
  type        = string
  default     = "asp-vnet-peering-dev"
}

variable "app_service_plan_sku" {
  description = "App Service Plan SKU"
  type        = string
  default     = "S1"
}

variable "app_service_worker_count" {
  description = "Number of App Service workers"
  type        = number
  default     = 1
}


# --------------------------------------------------
# Linux Web App
# --------------------------------------------------

variable "web_app_name" {
  description = "Globally unique Azure Web App name"
  type        = string
}

variable "web_app_python_version" {
  description = "Python runtime version"
  type        = string
  default     = "3.12"
}

variable "web_app_always_on" {
  description = "Keep Web App loaded"
  type        = bool
  default     = true
}

variable "web_app_settings" {
  description = "Web App application settings"
  type        = map(string)
  default     = {}
}
