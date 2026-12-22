
output "vm_id" {
  description = "Virtual machine ID"
  value       = azurerm_linux_virtual_machine.this.id
}

output "vm_name" {
  description = "Virtual machine name"
  value       = azurerm_linux_virtual_machine.this.name
}

output "vm_private_ip" {
  description = "VM private IP address"
  value       = azurerm_network_interface.this.private_ip_address
}

output "nic_id" {
  description = "Network interface ID"
  value       = azurerm_network_interface.this.id
}

