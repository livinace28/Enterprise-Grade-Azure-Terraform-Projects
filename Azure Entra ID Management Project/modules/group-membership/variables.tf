
variable "users" {
  description = "Map of user logical keys to Entra ID user object IDs"
  type        = map(string)
}

variable "groups" {
  description = "Map of group logical keys to Entra ID group object IDs"
  type        = map(string)
}

variable "memberships" {
  description = "Map of user-to-group membership relationships"

  type = map(object({
    user_key  = string
    group_key = string
  }))

  validation {
    condition = alltrue([
      for membership in values(var.memberships) :
      length(trimspace(membership.user_key)) > 0 &&
      length(trimspace(membership.group_key)) > 0
    ])

    error_message = "Every membership must contain a non-empty user_key and group_key."
  }
}
