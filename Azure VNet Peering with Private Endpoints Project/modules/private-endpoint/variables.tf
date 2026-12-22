
variable "private_endpoint_name" {
  description = "Private Endpoint name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the Private Endpoint"
  type        = string
}

variable "subnet_id" {
  description = "Private Endpoint subnet ID"
  type        = string
}

variable "private_connection_resource_id" {
  description = "Resource ID of the target Azure service"
  type        = string
}

variable "subresource_names" {
  description = "Target service subresource names, such as blob or sites"
  type        = list(string)
}

variable "private_dns_zone_ids" {
  description = "Private DNS zone IDs associated with this endpoint"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
