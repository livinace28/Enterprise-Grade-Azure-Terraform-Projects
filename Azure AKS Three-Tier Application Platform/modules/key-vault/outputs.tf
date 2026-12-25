
output "key_vault_id" {
  description = "Resource ID of the Key Vault."
  value       = azurerm_key_vault.this.id
}

output "key_vault_uri" {
  description = "URI of the Key Vault."
  value       = azurerm_key_vault.this.vault_uri
}

output "data_protection_key_id" {
  description = "Versionless identifier of the Data Protection RSA key."
  value       = azurerm_key_vault_key.data_protection.versionless_id
}
