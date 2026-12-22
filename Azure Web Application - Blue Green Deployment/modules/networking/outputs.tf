output "vnet_id" {
  description = "Virtual network ID."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Virtual network name."
  value       = azurerm_virtual_network.this.name
}

output "web_subnet_id" {
  description = "Reserved web subnet ID."
  value       = azurerm_subnet.web.id
}

output "integration_subnet_id" {
  description = "App Service integration subnet ID."
  value       = azurerm_subnet.integration.id
}
