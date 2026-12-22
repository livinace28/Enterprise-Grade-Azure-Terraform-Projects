output "role_assignment_id" {
  description = "ID of the created role assignment."
  value       = azurerm_role_assignment.this.id
}
