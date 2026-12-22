variable "name" {
  description = "Name of the Linux Web App."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Web App."
  type        = string
}

variable "location" {
  description = "Azure region for the Web App."
  type        = string
}

variable "service_plan_id" {
  description = "ID of the App Service Plan."
  type        = string
}

variable "tags" {
  description = "Tags applied to the Web App."
  type        = map(string)
  default     = {}
}

variable "integration_subnet_id" {
  description = "ID of the delegated subnet used for App Service VNet integration."
  type        = string
}
