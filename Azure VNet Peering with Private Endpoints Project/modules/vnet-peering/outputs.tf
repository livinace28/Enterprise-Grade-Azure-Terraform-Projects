
output "vnet1_to_vnet2_peering_id" {
  description = "ID of the workload-to-application VNet peering."
  value       = azurerm_virtual_network_peering.vnet1_to_vnet2.id
}

output "vnet2_to_vnet1_peering_id" {
  description = "ID of the application-to-workload VNet peering."
  value       = azurerm_virtual_network_peering.vnet2_to_vnet1.id
}
