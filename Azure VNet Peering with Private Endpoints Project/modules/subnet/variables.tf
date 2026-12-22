variable "subnet_name" {
  description = "Subnet name"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "virtual_network_name" {
  description = "Virtual network name"
  type        = string
}

variable "address_prefixes" {
  description = "Subnet address prefixes"
  type        = list(string)
}

variable "private_endpoint_network_policies" {
  description = "Private endpoint network policy setting"
  type        = string
  default     = "Disabled"
}

variable "delegation" {
  description = "Optional subnet delegation"

  type = object({
    name = string

    service_delegation = object({
      name    = string
      actions = list(string)
    })
  })

  default = null
}
