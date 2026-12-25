
output "sql_server_id" {
  description = "ID of the Azure SQL Server."
  value       = azurerm_mssql_server.this.id
}

output "sql_server_name" {
  description = "Name of the Azure SQL Server."
  value       = azurerm_mssql_server.this.name
}

output "sql_server_fqdn" {
  description = "Fully qualified domain name of the SQL Server."
  value       = azurerm_mssql_server.this.fully_qualified_domain_name
}

output "sql_database_id" {
  description = "ID of the Azure SQL Database."
  value       = azurerm_mssql_database.this.id
}

output "sql_database_name" {
  description = "Name of the Azure SQL Database."
  value       = azurerm_mssql_database.this.name
}

