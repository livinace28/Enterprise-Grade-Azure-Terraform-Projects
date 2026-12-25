
variable "server_name" {
  description = "Globally unique Azure SQL Server name."
  type        = string
}

variable "database_name" {
  description = "Azure SQL Database name."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the SQL Server."
  type        = string
}

variable "location" {
  description = "Azure region for the SQL resources."
  type        = string
}

variable "administrator_login" {
  description = "SQL Server administrator login."
  type        = string
  sensitive   = true
}

variable "administrator_password" {
  description = "SQL Server administrator password."
  type        = string
  sensitive   = true
}

variable "sku_name" {
  description = "Azure SQL Database service tier."
  type        = string
  default     = "S0"
}

variable "max_size_gb" {
  description = "Maximum database size in GB."
  type        = number
  default     = 10
}

variable "tags" {
  description = "Tags applied to Azure resources."
  type        = map(string)
  default     = {}
}

