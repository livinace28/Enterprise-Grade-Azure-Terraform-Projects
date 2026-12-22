output "storage_account_name" {
  description = "Application storage account name."
  value       = azurerm_storage_account.this.name
}

output "storage_account_id" {
  description = "Application storage account ID."
  value       = azurerm_storage_account.this.id
}

output "storage_container_name" {
  description = "Application blob container name."
  value       = azurerm_storage_container.this.name
}

output "storage_blob_endpoint" {
  description = "Blob service endpoint."
  value       = azurerm_storage_account.this.primary_blob_endpoint
}
