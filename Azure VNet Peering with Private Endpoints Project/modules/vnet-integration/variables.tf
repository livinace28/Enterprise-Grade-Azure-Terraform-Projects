
variable "web_app_id" {
  description = "Azure Web App resource ID"
  type        = string
}

variable "subnet_id" {
  description = "Delegated subnet ID for App Service VNet Integration"
  type        = string
}
