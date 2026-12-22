
variable "app_service_plan_name" {
  description = "App Service Plan name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the App Service Plan"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "sku_name" {
  description = "App Service Plan pricing tier"
  type        = string
  default     = "S1"
}

variable "worker_count" {
  description = "Number of App Service Plan workers"
  type        = number
  default     = 1
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}

