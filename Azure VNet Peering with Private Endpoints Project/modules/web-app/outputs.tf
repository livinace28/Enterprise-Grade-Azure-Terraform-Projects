
output "web_app_id" {
  description = "Web App resource ID"
  value       = azurerm_linux_web_app.this.id
}

output "web_app_name" {
  description = "Web App name"
  value       = azurerm_linux_web_app.this.name
}

output "web_app_default_hostname" {
  description = "Default Web App hostname"
  value       = azurerm_linux_web_app.this.default_hostname
}

output "web_app_outbound_ip_addresses" {
  description = "Web App outbound IP addresses"
  value       = azurerm_linux_web_app.this.outbound_ip_addresses
}

