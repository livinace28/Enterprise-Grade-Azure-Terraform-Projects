
variable "cluster_name" {
  description = "Name of the AKS cluster."
  type        = string
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS cluster."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group."
  type        = string
}

variable "location" {
  description = "Azure region for the AKS cluster."
  type        = string
}

variable "aks_subnet_id" {
  description = "ID of the subnet assigned to AKS."
  type        = string
}

variable "acr_id" {
  description = "ID of the Azure Container Registry."
  type        = string
}

variable "node_vm_size" {
  description = "VM size for the AKS system node pool."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "node_count" {
  description = "Initial number of AKS nodes."
  type        = number
  default     = 2
}

variable "min_node_count" {
  description = "Minimum number of AKS nodes."
  type        = number
  default     = 1
}

variable "max_node_count" {
  description = "Maximum number of AKS nodes."
  type        = number
  default     = 3
}

variable "pod_cidr" {
  description = "CIDR range assigned to Kubernetes pods."
  type        = string
  default     = "10.244.0.0/16"
}

variable "service_cidr" {
  description = "CIDR range assigned to Kubernetes services."
  type        = string
  default     = "10.0.0.0/16"
}

variable "dns_service_ip" {
  description = "IP address assigned to Kubernetes DNS service."
  type        = string
  default     = "10.0.0.10"
}

variable "tags" {
  description = "Tags assigned to AKS resources."
  type        = map(string)
  default     = {}
}


variable "control_plane_identity_id" {
  description = "Resource ID of the user-assigned managed identity for AKS."
  type        = string
}
