locals {
  enriched_users = {
    for user_key, user in var.users :
    user_key => merge(
      user,
      {
        department = try(
          var.user_attributes[user_key].department,
          null
        )

        job_title = try(
          var.user_attributes[user_key].job_title,
          null
        )

        usage_location = try(
          var.user_attributes[user_key].usage_location,
          null
        )
      }
    )
  }
}
