resource "azurerm_resource_group" "rg" {
  name     = "react-${terraform.workspace}-rg"
  location = var.location
  tags = merge(var.tags, {
    environment = terraform.workspace
  })
}
