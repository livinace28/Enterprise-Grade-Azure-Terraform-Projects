
variable "storage_account_name" {
  description = "Globally unique storage account name (3-24 lowercase letters and numbers)"
  type        = string

  validation {
    condition = (
      length(var.storage_account_name) >= 3 &&
      length(var.storage_account_name) <= 24 &&
      can(regex("^[a-z0-9]+$", var.storage_account_name))
    )

    error_message = "Storage account name must contain 3-24 lowercase letters or numbers only."
  }
}

variable "resource_group_name" {
  description = "Resource group containing the storage account"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "account_tier" {
  description = "Storage account performance tier"
  type        = string
  default     = "Standard"
}

variable "account_replication_type" {
  description = "Storage account replication type"
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS", "GZRS", "RAGZRS"], var.account_replication_type)
    error_message = "Specify a supported Azure Storage replication type."
  }
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}
