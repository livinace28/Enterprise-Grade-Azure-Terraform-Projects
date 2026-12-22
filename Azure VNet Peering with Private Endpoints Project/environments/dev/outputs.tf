

# --------------------------------------------------
# Resource Group
# --------------------------------------------------

output "resource_group_name" {
  description = "Name of the resource group."
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "ID of the resource group."
  value       = module.resource_group.resource_group_id
}

# --------------------------------------------------
# Virtual Networks
# --------------------------------------------------

output "vnet1_name" {
  description = "Name of workload VNet."
  value       = module.vnet1.vnet_name
}

output "vnet1_id" {
  description = "ID of workload VNet."
  value       = module.vnet1.vnet_id
}

output "vnet2_name" {
  description = "Name of application VNet."
  value       = module.vnet2.vnet_name
}

output "vnet2_id" {
  description = "ID of application VNet."
  value       = module.vnet2.vnet_id
}

# --------------------------------------------------
# Subnets
# --------------------------------------------------

output "vm_subnet_id" {
  description = "ID of the VM subnet."
  value       = module.vm_subnet.subnet_id
}

output "app_integration_subnet_id" {
  description = "ID of the App Service VNet Integration subnet."
  value       = module.app_integration_subnet.subnet_id
}

output "private_endpoint_subnet_id" {
  description = "ID of the Private Endpoint subnet."
  value       = module.private_endpoint_subnet.subnet_id
}

# --------------------------------------------------
# Network Security Group
# --------------------------------------------------

output "nsg_id" {
  description = "ID of the VM Network Security Group."
  value       = module.nsg.nsg_id
}

# --------------------------------------------------
# Linux Virtual Machines
# --------------------------------------------------

output "vm_ids" {
  description = "IDs of the Linux virtual machines."
  value = {
    for name, vm in module.virtual_machines :
    name => vm.vm_id
  }
}

output "vm_private_ips" {
  description = "Private IP addresses of the Linux virtual machines."
  value = {
    for name, vm in module.virtual_machines :
    name => vm.vm_private_ip
  }
}

# --------------------------------------------------
# VNet Peering
# --------------------------------------------------


output "vnet1_to_vnet2_peering_id" {
  description = "ID of workload-to-application VNet peering."
  value       = module.vnet_peering.vnet1_to_vnet2_peering_id
}

output "vnet2_to_vnet1_peering_id" {
  description = "ID of application-to-workload VNet peering."
  value       = module.vnet_peering.vnet2_to_vnet1_peering_id
}


# --------------------------------------------------
# Storage Account
# --------------------------------------------------

output "storage_account_name" {
  description = "Name of the Storage Account."
  value       = module.storage_account.storage_account_name
}

output "storage_account_id" {
  description = "ID of the Storage Account."
  value       = module.storage_account.storage_account_id
}

output "storage_account_blob_endpoint" {
  description = "Primary Blob endpoint of the Storage Account."
  value       = module.storage_account.storage_account_primary_blob_endpoint
}

# --------------------------------------------------
# Private DNS Zones
# --------------------------------------------------

output "storage_private_dns_zone_id" {
  description = "ID of the Blob Storage Private DNS zone."
  value       = module.private_dns_storage.private_dns_zone_id
}

output "webapp_private_dns_zone_id" {
  description = "ID of the Web App Private DNS zone."
  value       = module.private_dns_webapp.private_dns_zone_id
}

# --------------------------------------------------
# App Service Plan
# --------------------------------------------------

output "app_service_plan_id" {
  description = "ID of the Linux App Service Plan."
  value       = module.app_service_plan.app_service_plan_id
}

output "app_service_plan_name" {
  description = "Name of the Linux App Service Plan."
  value       = module.app_service_plan.app_service_plan_name
}

# --------------------------------------------------
# Linux Web App
# --------------------------------------------------

output "web_app_name" {
  description = "Name of the Linux Web App."
  value       = module.web_app.web_app_name
}

output "web_app_default_hostname" {
  description = "Default hostname of the Linux Web App."
  value       = module.web_app.web_app_default_hostname
}

# --------------------------------------------------
# Private Endpoints
# --------------------------------------------------

output "storage_private_endpoint_id" {
  description = "ID of the Storage Account Private Endpoint."
  value       = module.storage_private_endpoint.private_endpoint_id
}

output "webapp_private_endpoint_id" {
  description = "ID of the Web App Private Endpoint."
  value       = module.webapp_private_endpoint.private_endpoint_id
}

# --------------------------------------------------
# VNet Integration
# --------------------------------------------------

output "web_app_vnet_integration_id" {
  description = "ID of the Web App VNet Integration."
  value       = module.vnet_integration.vnet_integration_id
}
