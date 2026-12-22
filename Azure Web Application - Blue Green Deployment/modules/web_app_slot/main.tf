
resource "azurerm_linux_web_app_slot" "this" {
  name           = var.name
  app_service_id = var.app_service_id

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
    ASPNETCORE_ENVIRONMENT   = "Staging"
    WEBSITE_RUN_FROM_PACKAGE = "1"
  }

  logs {
    detailed_error_messages = false
    failed_request_tracing  = false

    application_logs {
      file_system_level = "Information"
    }

    http_logs {
      file_system {
        retention_in_days = 3
        retention_in_mb   = 100
      }
    }
  }

  tags = var.tags
}

