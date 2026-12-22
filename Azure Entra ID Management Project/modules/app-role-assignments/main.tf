resource "azuread_app_role_assignment" "this" {
  for_each = var.assignments

  app_role_id         = each.value.app_role_id
  principal_object_id = var.client_service_principals[each.value.client_key]
  resource_object_id  = var.resource_service_principals[each.value.resource_key]
}
