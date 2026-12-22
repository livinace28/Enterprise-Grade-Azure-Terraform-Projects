
output "vnet_integration_id" {
  description = "App Service VNet Integration resource ID"
  value       = azurerm_app_service_virtual_network_swift_connection.this.id
}

output "web_app_id" {
  description = "Web App connected to the VNet"
  value       = azurerm_app_service_virtual_network_swift_connection.this.app_service_id
}

output "subnet_id" {
  description = "Subnet used for VNet Integration"
  value       = azurerm_app_service_virtual_network_swift_connection.this.subnet_id
}
