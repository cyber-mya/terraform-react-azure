output "resource_group_name" {
  value = azurerm_resource_group.rg.name
}

output "storage_account_name" {
  value = azurerm_storage_account.sa.name
}

# Output: static website endpoint
output "static_website_url" {
  description = "Static website endpoint URL"
  value       = azurerm_storage_account.sa.primary_web_endpoint
}

