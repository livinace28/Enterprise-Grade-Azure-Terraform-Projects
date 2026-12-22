
variable "name" {
  description = "Name of the deployment slot."
  type        = string
  default     = "stage"
}

variable "app_service_id" {
  description = "ID of the parent Linux Web App."
  type        = string
}

variable "integration_subnet_id" {
  description = "Delegated subnet ID for VNet integration."
  type        = string
}

variable "tags" {
  description = "Tags applied to the deployment slot."
  type        = map(string)
  default     = {}
}

