output "service_principal_details" {
  description = "Microsoft Entra ID service principal details"

  value = {
    for sp_key, sp in azuread_service_principal.this :
    sp_key => {
      object_id                    = sp.object_id
      client_id                    = sp.client_id
      display_name                 = sp.display_name
      account_enabled              = sp.account_enabled
      app_role_assignment_required = sp.app_role_assignment_required
    }
  }
}
