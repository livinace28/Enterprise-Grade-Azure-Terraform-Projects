
resource "azurerm_virtual_network_peering" "vnet1_to_vnet2" {
  name                      = var.vnet1_to_vnet2_peering_name
  resource_group_name       = var.vnet1_resource_group_name
  virtual_network_name      = var.vnet1_name
  remote_virtual_network_id = var.vnet2_id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = var.allow_forwarded_traffic
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

resource "azurerm_virtual_network_peering" "vnet2_to_vnet1" {
  name                      = var.vnet2_to_vnet1_peering_name
  resource_group_name       = var.vnet2_resource_group_name
  virtual_network_name      = var.vnet2_name
  remote_virtual_network_id = var.vnet1_id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = var.allow_forwarded_traffic
  allow_gateway_transit        = false
  use_remote_gateways          = false
}

