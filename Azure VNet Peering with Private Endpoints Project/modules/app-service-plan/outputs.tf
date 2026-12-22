
output "app_service_plan_id" {
  description = "App Service Plan resource ID"
  value       = azurerm_service_plan.this.id
}

output "app_service_plan_name" {
  description = "App Service Plan name"
  value       = azurerm_service_plan.this.name
}

output "app_service_plan_sku" {
  description = "App Service Plan SKU"
  value       = azurerm_service_plan.this.sku_name
}

