locals {
  lifecycle_managed_users = {
    for user_key, user in var.users :
    user_key => merge(
      user,
      {
        account_enabled = lower(
          trimspace(
            lookup(var.lifecycle_actions, user_key, "active")
          )
        ) == "active"
      }
    )
  }
}
