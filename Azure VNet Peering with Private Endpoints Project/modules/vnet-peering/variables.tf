
variable "vnet1_to_vnet2_peering_name" {
  description = "Peering name from VNet 1 to VNet 2"
  type        = string
}

variable "vnet2_to_vnet1_peering_name" {
  description = "Peering name from VNet 2 to VNet 1"
  type        = string
}

variable "vnet1_name" {
  description = "Name of VNet 1"
  type        = string
}

variable "vnet2_name" {
  description = "Name of VNet 2"
  type        = string
}

variable "vnet1_id" {
  description = "Resource ID of VNet 1"
  type        = string
}

variable "vnet2_id" {
  description = "Resource ID of VNet 2"
  type        = string
}

variable "vnet1_resource_group_name" {
  description = "Resource group containing VNet 1"
  type        = string
}

variable "vnet2_resource_group_name" {
  description = "Resource group containing VNet 2"
  type        = string
}

variable "allow_forwarded_traffic" {
  description = "Whether forwarded traffic is allowed across the peering"
  type        = bool
  default     = false
}

