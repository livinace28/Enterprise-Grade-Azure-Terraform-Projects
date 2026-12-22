output "web_app_id" {
  description = "ID of the Linux Web App."
  value       = azurerm_linux_web_app.this.id
}

output "web_app_name" {
  description = "Name of the Linux Web App."
  value       = azurerm_linux_web_app.this.name
}

output "web_app_default_hostname" {
  description = "Default hostname of the Linux Web App."
  value       = azurerm_linux_web_app.this.default_hostname
}

output "web_app_identity_principal_id" {
  description = "System-assigned Managed Identity principal ID."
  value       = azurerm_linux_web_app.this.identity[0].principal_id
}
