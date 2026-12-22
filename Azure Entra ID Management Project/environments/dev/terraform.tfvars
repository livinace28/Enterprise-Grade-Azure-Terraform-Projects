applications = {
  entra_terraform_dev = {
    display_name      = "app-entra-terraform-dev"
    description       = "Development App Registration managed through Terraform"
    sign_in_audience  = "AzureADMyOrg"
    web_redirect_uris = []

    app_roles = [
      {
        allowed_member_types = ["Application"]
        description          = "Allows an application to read reports"
        display_name         = "Reports Reader"
        enabled              = true
        id                   = "xxxxxx-ca27-xxxxx-a1fb-xxxxxxxxxxxx"
        value                = "Reports.Read"
      }
    ]
  }

  reports_client_dev = {
    display_name      = "app-reports-client-dev"
    description       = "Client application for Reports API access"
    sign_in_audience  = "AzureADMyOrg"
    web_redirect_uris = []
  }
}

service_principals = {
  entra_terraform_dev = {
    account_enabled              = true
    app_role_assignment_required = false
  }

  reports_client_dev = {
    account_enabled              = true
    app_role_assignment_required = false
  }
}

lifecycle_actions = {
  test_user_01 = "active"
  test_user_02 = "active"
  test_user_03 = "disabled" # instead of active, use disabled and the user will be disabled
}

# Why use entra_terraform_dev?
# This key matches the application key we defined earlier:
# This matching key lets us connect the correct App Registration to its Service Principal without manually copying the client ID.
