variable "service_principals" {
  description = "Map of Microsoft Entra ID service principals to manage"

  type = map(object({
    client_id                    = string
    account_enabled              = optional(bool, true)
    app_role_assignment_required = optional(bool, false)
  }))

  validation {
    condition = alltrue([
      for sp in values(var.service_principals) :
      length(trimspace(sp.client_id)) > 0
    ])

    error_message = "Every service principal must have a valid client_id."
  }

  validation {
    condition = alltrue([
      for key in keys(var.service_principals) :
      length(trimspace(key)) > 0
    ])

    error_message = "Service principal map keys cannot be empty."
  }
}
