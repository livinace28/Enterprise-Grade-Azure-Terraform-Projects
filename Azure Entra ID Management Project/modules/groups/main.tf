
resource "azuread_group" "this" {
  for_each = var.groups

  display_name     = each.value.display_name
  description      = each.value.description
  security_enabled = each.value.security_enabled
  mail_enabled     = each.value.mail_enabled
  mail_nickname    = each.value.mail_nickname
}
