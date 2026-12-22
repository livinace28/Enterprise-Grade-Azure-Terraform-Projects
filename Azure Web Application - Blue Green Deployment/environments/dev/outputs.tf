output "resource_group_name" {
  description = "Created resource group name."
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "Created resource group ID."
  value       = module.resource_group.resource_group_id
}

output "resource_group_location" {
  description = "Created resource group location."
  value       = module.resource_group.resource_group_location
}

output "vnet_name" {
  description = "Created virtual network name."
  value       = module.networking.vnet_name
}

output "vnet_id" {
  description = "Created virtual network ID."
  value       = module.networking.vnet_id
}

output "web_subnet_id" {
  description = "Reserved web subnet ID."
  value       = module.networking.web_subnet_id
}

output "integration_subnet_id" {
  description = "App Service integration subnet ID."
  value       = module.networking.integration_subnet_id
}

output "storage_account_name" {
  description = "Application storage account name."
  value       = module.storage_account.storage_account_name
}

output "storage_account_id" {
  description = "Application storage account ID."
  value       = module.storage_account.storage_account_id
}

output "storage_container_name" {
  description = "Application blob container name."
  value       = module.storage_account.storage_container_name
}

output "storage_blob_endpoint" {
  description = "Application Blob Storage endpoint."
  value       = module.storage_account.storage_blob_endpoint
}

output "app_service_plan_name" {
  description = "App Service Plan name."
  value       = module.app_service_plan.app_service_plan_name
}

output "app_service_plan_id" {
  description = "App Service Plan resource ID."
  value       = module.app_service_plan.app_service_plan_id
}

output "web_app_name" {
  description = "Production Web App name."
  value       = module.web_app.web_app_name
}

output "web_app_default_hostname" {
  description = "Production Web App hostname."
  value       = module.web_app.web_app_default_hostname
}

output "web_app_slot_name" {
  description = "Deployment slot name."
  value       = module.web_app_slot.slot_name
}

output "web_app_slot_default_hostname" {
  description = "Stage deployment slot hostname."
  value       = module.web_app_slot.slot_default_hostname
}
