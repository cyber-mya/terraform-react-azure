# Create a storage account
resource "azurerm_storage_account" "sa" {
  name                     = lower("react${terraform.workspace}sa")
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"

  # Optional: CORS (supported directly in v4)
  blob_properties {
    cors_rule {
      allowed_headers    = ["*"]
      allowed_methods    = ["GET", "HEAD"]
      allowed_origins    = ["*"]
      exposed_headers    = ["*"]
      max_age_in_seconds = 3600
    }
  }

  tags = merge(var.tags, {
    environment = terraform.workspace
  })
}

# Enable static website hosting
resource "azurerm_storage_account_static_website" "website" {
  storage_account_id = azurerm_storage_account.sa.id
  index_document     = "index.html"
  error_404_document = "index.html"
}

# ✅ Output: website endpoint
output "static_website_url" {
  description = "Static website endpoint URL"
  value       = azurerm_storage_account.sa.primary_web_endpoint
}
