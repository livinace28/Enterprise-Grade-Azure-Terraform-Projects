
resource "azuread_group_member" "this" {
  for_each = var.memberships

  group_object_id  = var.groups[each.value.group_key]
  member_object_id = var.users[each.value.user_key]
}
