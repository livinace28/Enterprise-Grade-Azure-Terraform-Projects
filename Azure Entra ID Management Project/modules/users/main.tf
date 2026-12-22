
resource "azuread_user" "this" {
  for_each = var.users

  user_principal_name = each.value.user_principal_name
  display_name        = each.value.display_name
  mail_nickname       = each.value.mail_nickname

  given_name = each.value.given_name
  surname    = each.value.surname

  department     = each.value.department
  job_title      = each.value.job_title
  usage_location = each.value.usage_location

  password              = each.value.initial_password
  force_password_change = true
  account_enabled       = each.value.account_enabled
}
