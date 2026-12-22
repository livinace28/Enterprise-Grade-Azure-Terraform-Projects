resource "azuread_application" "this" {
  for_each = var.applications

  display_name     = each.value.display_name
  description      = each.value.description
  sign_in_audience = each.value.sign_in_audience

  dynamic "web" {
    for_each = length(each.value.web_redirect_uris) > 0 ? [1] : []

    content {
      redirect_uris = each.value.web_redirect_uris
    }
  }

  dynamic "app_role" {
    for_each = each.value.app_roles

    content {
      allowed_member_types = app_role.value.allowed_member_types
      description          = app_role.value.description
      display_name         = app_role.value.display_name
      enabled              = app_role.value.enabled
      id                   = app_role.value.id
      value                = app_role.value.value
    }
  }
}
