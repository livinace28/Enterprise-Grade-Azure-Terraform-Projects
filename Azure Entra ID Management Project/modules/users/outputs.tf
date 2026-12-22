
output "user_details" {
  description = "Created Entra ID user details"

  value = {
    for username, user in azuread_user.this :
    username => {
      object_id           = user.object_id
      user_principal_name = user.user_principal_name
      display_name        = user.display_name
      account_enabled     = user.account_enabled
    }
  }
}
