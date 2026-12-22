
variable "users" {
  description = "Map of Entra ID users to manage"

  type = map(object({
    user_principal_name = string
    display_name        = string
    mail_nickname       = string
    given_name          = string
    surname             = string
    department          = optional(string)
    job_title           = optional(string)
    usage_location      = optional(string)
    initial_password    = string
    account_enabled     = optional(bool, true)
  }))
}
