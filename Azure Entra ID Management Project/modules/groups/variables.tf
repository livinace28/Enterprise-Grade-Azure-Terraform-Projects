
variable "groups" {
  description = "Map of Microsoft Entra ID security groups to manage"

  type = map(object({
    display_name     = string
    description      = optional(string)
    security_enabled = bool
    mail_enabled     = bool
    mail_nickname    = string
  }))

  validation {
    condition = alltrue([
      for group in values(var.groups) :
      group.security_enabled && !group.mail_enabled
    ])

    error_message = "This module supports security-enabled, non-mail-enabled groups only."
  }

  validation {
    condition = alltrue([
      for key in keys(var.groups) :
      length(trimspace(key)) > 0
    ])

    error_message = "Group map keys cannot be empty."
  }
}
