
variable "subscription_id" {
  description = "Azure subscription ID."
  type        = string
}

variable "location" {
  description = "Azure region for resource deployment."
  type        = string
  default     = "centralindia"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project name used for resource naming."
  type        = string
  default     = "aks-platform"
}

variable "tags" {
  description = "Common tags applied to Azure resources."
  type        = map(string)

  default = {
    environment = "dev"
    managed_by  = "terraform"
    project     = "aks-platform"
  }
}


variable "sql_admin_login" {
  description = "Azure SQL Server administrator username."
  type        = string
  sensitive   = true
}

variable "sql_admin_password" {
  description = "Azure SQL Server administrator password."
  type        = string
  sensitive   = true
}
