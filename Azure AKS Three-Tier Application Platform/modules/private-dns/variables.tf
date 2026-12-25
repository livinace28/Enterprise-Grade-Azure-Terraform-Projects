
variable "zone_name" {
  description = "Private DNS zone name."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Private DNS zone."
  type        = string
}

variable "virtual_network_id" {
  description = "Virtual Network ID to link with the Private DNS zone."
  type        = string
}

variable "link_name" {
  description = "Name of the Private DNS zone VNet link."
  type        = string
}

variable "registration_enabled" {
  description = "Whether automatic DNS record registration is enabled."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to the Private DNS zone."
  type        = map(string)
  default     = {}
}

