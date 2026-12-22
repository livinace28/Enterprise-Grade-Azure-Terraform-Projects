variable "users" {
  description = "Existing Entra ID users whose lifecycle is managed"

  type = map(object({
    user_principal_name = string
    display_name        = string
    mail_nickname       = string
    given_name          = string
    surname             = string
    initial_password    = string
    department          = optional(string)
    job_title           = optional(string)
    usage_location      = optional(string)
  }))
}

variable "lifecycle_actions" {
  description = "Lifecycle status for each Entra ID user"

  type = map(string)

  validation {
    condition = alltrue([
      for status in values(var.lifecycle_actions) :
      contains(["active", "disabled"], lower(trimspace(status)))
    ])

    error_message = "Lifecycle status must be either active or disabled."
  }

  validation {
    condition = alltrue([
      for user_key in keys(var.lifecycle_actions) :
      contains(keys(var.users), user_key)
    ])

    error_message = "Lifecycle actions must reference existing user keys."
  }
}
