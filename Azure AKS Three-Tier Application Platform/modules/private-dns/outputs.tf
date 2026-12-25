
output "private_dns_zone_id" {
  description = "ID of the Private DNS zone."
  value       = azurerm_private_dns_zone.this.id
}

output "private_dns_zone_name" {
  description = "Name of the Private DNS zone."
  value       = azurerm_private_dns_zone.this.name
}

output "private_dns_zone_link_id" {
  description = "ID of the Private DNS zone VNet link."
  value       = azurerm_private_dns_zone_virtual_network_link.this.id
}

