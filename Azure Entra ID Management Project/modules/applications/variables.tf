variable "applications" {
  description = "Map of Microsoft Entra ID application registrations to manage"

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

  validation {
    condition = alltrue([
      for app in values(var.applications) :
      contains([
        "AzureADMyOrg",
        "AzureADMultipleOrgs",
        "AzureADandPersonalMicrosoftAccount",
        "PersonalMicrosoftAccount"
      ], app.sign_in_audience)
    ])

    error_message = "Each application must use a supported sign-in audience."
  }

  validation {
    condition = alltrue([
      for key in keys(var.applications) :
      length(trimspace(key)) > 0
    ])

    error_message = "Application map keys cannot be empty."
  }
}
