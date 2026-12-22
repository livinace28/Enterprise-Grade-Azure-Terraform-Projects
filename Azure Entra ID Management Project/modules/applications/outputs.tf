output "application_details" {
  description = "Microsoft Entra ID application registration details"

  value = {
    for app_key, app in azuread_application.this :
    app_key => {
      object_id        = app.object_id
      client_id        = app.client_id
      display_name     = app.display_name
      sign_in_audience = app.sign_in_audience
      app_roles        = app.app_role
    }
  }
}
