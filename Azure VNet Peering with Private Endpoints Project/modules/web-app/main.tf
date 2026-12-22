
resource "azurerm_linux_web_app" "this" {
  name                = var.web_app_name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = var.app_service_plan_id

  https_only                    = true
  public_network_access_enabled = false

  site_config {
    always_on           = var.always_on
    minimum_tls_version = "1.2"
    ftps_state          = "Disabled"

    application_stack {
      python_version = var.python_version
    }
  }

  app_settings = var.app_settings

  tags = var.tags
}

