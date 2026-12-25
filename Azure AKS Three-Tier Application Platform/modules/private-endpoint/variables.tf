
variable "name" {
  description = "Name of the Private Endpoint."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Private Endpoint."
  type        = string
}

variable "location" {
  description = "Azure region for the Private Endpoint."
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the Private Endpoint will be deployed."
  type        = string
}

variable "private_connection_resource_id" {
  description = "Resource ID of the target Azure service."
  type        = string
}

variable "subresource_names" {
  description = "Target service subresource names."
  type        = list(string)
  default     = ["sql"]
}

variable "private_dns_zone_ids" {
  description = "Private DNS zone IDs associated with the endpoint."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to the Private Endpoint."
  type        = map(string)
  default     = {}
}

