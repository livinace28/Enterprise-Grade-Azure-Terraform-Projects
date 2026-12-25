
variable "identity_name" {
  description = "Name of the user-assigned managed identity."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the managed identity."
  type        = string
}

variable "location" {
  description = "Azure region for the managed identity."
  type        = string
}

variable "role_definition_name" {
  description = "Azure RBAC role assigned to the managed identity."
  type        = string
  default     = "Network Contributor"
}

variable "scope" {
  description = "Azure resource ID where the role is assigned."
  type        = string
}

variable "tags" {
  description = "Tags applied to the managed identity."
  type        = map(string)
  default     = {}
}
