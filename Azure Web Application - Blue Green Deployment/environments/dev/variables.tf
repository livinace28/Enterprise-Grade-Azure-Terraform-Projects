variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "Central India"
}

variable "resource_group_name" {
  description = "Application resource group"
  type        = string
  default     = "rg-webapp-bluegreen-dev"
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
  default     = "vnet-webapp-bluegreen-dev"
}

variable "vnet_address_space" {
  description = "VNet address space"
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "storage_account_name" {
  description = "Globally unique application storage account name."
  type        = string
  default     = "yjbwebappdatadev"
}

variable "app_service_plan_name" {
  description = "Name of the Linux App Service Plan."
  type        = string
  default     = "asp-webapp-bluegreen-dev"
}

variable "web_app_name" {
  description = "Globally unique name of the Linux Web App."
  type        = string
  default     = "xxxx-webapp-bluegreen-dev"
}
