
variable "web_app_name" {
  description = "Globally unique Azure Web App name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Web App"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "app_service_plan_id" {
  description = "App Service Plan resource ID"
  type        = string
}

variable "python_version" {
  description = "Python runtime version"
  type        = string
  default     = "3.12"
}

variable "always_on" {
  description = "Keep the Web App loaded"
  type        = bool
  default     = true
}

variable "app_settings" {
  description = "Application settings"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}

