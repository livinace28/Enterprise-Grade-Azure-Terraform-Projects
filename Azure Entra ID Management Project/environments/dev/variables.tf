variable "applications" {
  description = "Microsoft Entra ID application registrations for the dev environment"

  type = map(object({
    display_name      = string
    description       = optional(string)
    sign_in_audience  = string
    web_redirect_uris = optional(list(string), [])

    app_roles = optional(list(object({
      allowed_member_types = list(string)
      description          = string
      display_name         = string
      enabled              = bool
      id                   = string
      value                = string
    })), [])
  }))
}

variable "service_principals" {
  description = "Service Principals for the dev environment"

  type = map(object({
    account_enabled              = optional(bool, true)
    app_role_assignment_required = optional(bool, false)
  }))
}

variable "lifecycle_actions" {
  description = "Lifecycle status for users in the dev environment"
  type        = map(string)
  default     = {}
}
