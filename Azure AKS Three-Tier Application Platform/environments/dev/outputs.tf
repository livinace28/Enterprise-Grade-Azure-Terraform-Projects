
output "resource_group_name" {
  description = "Name of the created resource group."
  value       = module.resource_group.resource_group_name
}

output "resource_group_id" {
  description = "ID of the created resource group."
  value       = module.resource_group.resource_group_id
}

output "resource_group_location" {
  description = "Location of the created resource group."
  value       = module.resource_group.resource_group_location
}


output "aks_name" {
  description = "Name of the AKS cluster."
  value       = module.aks.aks_name
}

output "aks_id" {
  description = "ID of the AKS cluster."
  value       = module.aks.aks_id
}

output "aks_fqdn" {
  description = "FQDN of the AKS cluster."
  value       = module.aks.aks_fqdn
}

output "acr_name" {
  description = "Name of the Azure Container Registry."
  value       = module.container_registry.acr_name
}

output "acr_login_server" {
  description = "Login server of the Azure Container Registry."
  value       = module.container_registry.acr_login_server
}


output "sql_server_name" {
  description = "Name of the Azure SQL Server."
  value       = module.sql_database.sql_server_name
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of the Azure SQL Server."
  value       = module.sql_database.sql_server_fqdn
}

output "sql_database_name" {
  description = "Name of the Azure SQL Database."
  value       = module.sql_database.sql_database_name
}


output "private_dns_zone_name" {
  description = "Name of the SQL Private DNS zone."
  value       = module.private_dns.private_dns_zone_name
}

output "private_endpoint_name" {
  description = "Name of the SQL Private Endpoint."
  value       = module.sql_private_endpoint.private_endpoint_name
}

output "private_endpoint_id" {
  description = "ID of the SQL Private Endpoint."
  value       = module.sql_private_endpoint.private_endpoint_id
}

output "private_endpoint_network_interface_ids" {
  description = "Network interface IDs of the SQL Private Endpoint."
  value       = module.sql_private_endpoint.private_endpoint_network_interface_ids
}

output "virtual_network_name" {
  description = "Name of the virtual network."
  value       = module.networking.vnet_name
}

output "virtual_network_id" {
  description = "ID of the virtual network."
  value       = module.networking.vnet_id
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet."
  value       = module.networking.aks_subnet_id
}

output "private_endpoint_subnet_id" {
  description = "ID of the Private Endpoint subnet."
  value       = module.networking.private_endpoint_subnet_id
}
output "product_web_identity_client_id" {
  description = "Client ID used by Product Web Workload Identity."
  value       = module.product_web_identity.identity_client_id
}

output "key_vault_uri" {
  description = "Azure Key Vault URI for Product Web Data Protection."
  value       = module.key_vault.key_vault_uri
}

output "data_protection_key_id" {
  description = "Versionless Key Vault RSA key identifier."
  value       = module.key_vault.data_protection_key_id
}

output "aks_oidc_issuer_url" {
  description = "AKS OIDC issuer URL."
  value       = module.aks.oidc_issuer_url
}
