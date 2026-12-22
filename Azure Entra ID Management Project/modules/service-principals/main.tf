resource "azuread_service_principal" "this" {
  for_each = var.service_principals

  client_id                    = each.value.client_id
  account_enabled              = each.value.account_enabled
  app_role_assignment_required = each.value.app_role_assignment_required
}
