
output "private_endpoint_id" {
  description = "ID of the Private Endpoint."
  value       = azurerm_private_endpoint.this.id
}

output "private_endpoint_name" {
  description = "Name of the Private Endpoint."
  value       = azurerm_private_endpoint.this.name
}


output "private_endpoint_network_interface_ids" {
  description = "Network interface IDs associated with the Private Endpoint."
  value = [
    for nic in azurerm_private_endpoint.this.network_interface : nic.id
  ]
}
