variable "scope" {
  description = "Azure resource scope for the role assignment."
  type        = string
}

variable "principal_id" {
  description = "Object ID of the Entra ID principal receiving the role."
  type        = string
}

variable "role_definition_name" {
  description = "Name of the Azure RBAC role."
  type        = string
}
