
resource "azurerm_linux_web_app" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = var.service_plan_id

  https_only                = true
  virtual_network_subnet_id = var.integration_subnet_id

  site_config {
    always_on = true

    application_stack {
      dotnet_version = "10.0"
    }
  }

  identity {
    type = "SystemAssigned"
  }

  app_settings = {
    ASPNETCORE_ENVIRONMENT   = "Production"
    WEBSITE_RUN_FROM_PACKAGE = "1"
  }

  sticky_settings {
    app_setting_names = [
      "ASPNETCORE_ENVIRONMENT",
      "WEBSITE_RUN_FROM_PACKAGE"
    ]
  }

  tags = var.tags
}
