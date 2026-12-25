
output "aks_id" {
  description = "ID of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.id
}

output "aks_name" {
  description = "Name of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.name
}

output "aks_fqdn" {
  description = "FQDN of the AKS cluster."
  value       = azurerm_kubernetes_cluster.this.fqdn
}

output "aks_control_plane_identity_id" {
  description = "Resource ID of the AKS control-plane managed identity."
  value       = var.control_plane_identity_id
}


output "kubelet_identity_object_id" {
  description = "Object ID of the AKS kubelet identity."
  value       = azurerm_kubernetes_cluster.this.kubelet_identity[0].object_id
}

output "kube_config_raw" {
  description = "Raw Kubernetes configuration."
  value       = azurerm_kubernetes_cluster.this.kube_config_raw
  sensitive   = true
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL used by AKS Workload Identity."
  value       = azurerm_kubernetes_cluster.this.oidc_issuer_url
}
