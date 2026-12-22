variable "client_service_principals" {
  description = "Map of client Service Principal keys to object IDs"
  type        = map(string)
}

variable "resource_service_principals" {
  description = "Map of resource Service Principal keys to object IDs"
  type        = map(string)
}

variable "assignments" {
  description = "App role assignments between client and resource Service Principals"

  type = map(object({
    client_key   = string
    resource_key = string
    app_role_id  = string
  }))

  validation {
    condition = alltrue([
      for assignment in values(var.assignments) :
      length(trimspace(assignment.client_key)) > 0 &&
      length(trimspace(assignment.resource_key)) > 0 &&
      length(trimspace(assignment.app_role_id)) > 0
    ])
    error_message = "Client key, resource key, and app role ID must not be empty."
  }
}
