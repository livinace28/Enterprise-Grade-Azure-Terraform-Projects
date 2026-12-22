variable "name" {
  description = "Name of the App Service Plan."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group where the App Service Plan will be created."
  type        = string
}

variable "location" {
  description = "Azure region for the App Service Plan."
  type        = string
}

variable "sku_name" {
  description = "Pricing tier of the App Service Plan."
  type        = string
  default     = "S1"
}

variable "tags" {
  description = "Tags applied to the App Service Plan."
  type        = map(string)
  default     = {}
}
