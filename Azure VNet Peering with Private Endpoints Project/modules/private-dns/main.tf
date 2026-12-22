
resource "azurerm_private_dns_zone" "this" {
  name                = var.private_dns_zone_name
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "links" {
  for_each = var.virtual_network_links

  name                 = each.value.name
  private_dns_zone_id  = azurerm_private_dns_zone.this.id
  virtual_network_id   = each.value.virtual_network_id
  registration_enabled = false
}
