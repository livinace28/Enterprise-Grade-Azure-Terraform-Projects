
variable "private_dns_zone_name" {
  description = "Private DNS zone name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Private DNS zone"
  type        = string
}

variable "virtual_network_links" {
  description = "Virtual networks to link with this Private DNS zone"

  type = map(object({
    name               = string
    virtual_network_id = string
  }))
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
