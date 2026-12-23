output "resource_group" {
  description = "Name of the resource group."
  value       = azurerm_resource_group.this.name
}

output "lake_endpoint" {
  description = "Data Lake Storage Gen2 endpoint."
  value       = azurerm_storage_account.lake.primary_dfs_endpoint
}

output "data_factory" {
  description = "Name of the data factory."
  value       = azurerm_data_factory.this.name
}
