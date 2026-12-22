
output "membership_details" {
  description = "Entra ID user-to-group membership details"

  value = {
    for membership_key, membership in azuread_group_member.this :
    membership_key => {
      group_object_id  = membership.group_object_id
      member_object_id = membership.member_object_id
    }
  }
}
