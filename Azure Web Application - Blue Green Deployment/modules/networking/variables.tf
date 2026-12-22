variable "resource_group_name" {
  description = "Resource group where the VNet will be created."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name."
  type        = string
}

variable "vnet_address_space" {
  description = "VNet address space."
  type        = list(string)
}

variable "web_subnet_name" {
  description = "Reserved web subnet name."
  type        = string
  default     = "snet-web"
}

variable "web_subnet_address_prefixes" {
  description = "Reserved web subnet address prefixes."
  type        = list(string)
  default     = ["10.20.1.0/24"]
}

variable "integration_subnet_name" {
  description = "App Service integration subnet name."
  type        = string
  default     = "snet-appservice-integration"
}

variable "integration_subnet_address_prefixes" {
  description = "App Service integration subnet address prefixes."
  type        = list(string)
  default     = ["10.20.2.0/27"]
}
