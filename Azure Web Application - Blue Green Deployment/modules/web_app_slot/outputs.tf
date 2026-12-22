
output "slot_id" {
  description = "ID of the Linux Web App deployment slot."
  value       = azurerm_linux_web_app_slot.this.id
}

output "slot_name" {
  description = "Name of the deployment slot."
  value       = azurerm_linux_web_app_slot.this.name
}

output "slot_default_hostname" {
  description = "Default hostname of the deployment slot."
  value       = azurerm_linux_web_app_slot.this.default_hostname
}

output "slot_identity_principal_id" {
  description = "System-assigned Managed Identity principal ID."
  value       = azurerm_linux_web_app_slot.this.identity[0].principal_id
}

