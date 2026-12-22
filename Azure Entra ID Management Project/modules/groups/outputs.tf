
output "group_details" {
  description = "Details of Entra ID security groups managed by this module"

  value = {
    for group_key, group in azuread_group.this :
    group_key => {
      object_id        = group.object_id
      display_name     = group.display_name
      description      = group.description
      security_enabled = group.security_enabled
      mail_enabled     = group.mail_enabled
    }
  }
}
