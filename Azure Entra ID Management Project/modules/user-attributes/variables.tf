
variable "users" {
  description = "Map of existing users and their current attributes"

  type = map(object({
    user_principal_name = string
    display_name        = string
    mail_nickname       = string
    given_name          = string
    surname             = string
    initial_password    = string
  }))
}

variable "user_attributes" {
  description = "Map of additional profile attributes for existing users"

  type = map(object({
    department     = optional(string)
    job_title      = optional(string)
    usage_location = optional(string)
  }))

  validation {
    condition = alltrue([
      for key in keys(var.user_attributes) :
      length(trimspace(key)) > 0
    ])

    error_message = "User attribute map keys cannot be empty."
  }
}
