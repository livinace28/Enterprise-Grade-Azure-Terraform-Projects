
resource "azurerm_app_service_virtual_network_swift_connection" "this" {
  app_service_id = var.web_app_id
  subnet_id      = var.subnet_id
}
