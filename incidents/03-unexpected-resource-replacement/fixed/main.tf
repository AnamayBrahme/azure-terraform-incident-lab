provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "platform" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = "azure-terraform-incident-lab"
    incident    = "03-unexpected-resource-replacement"
    environment = "prod"
    managed_by  = "terraform"
  }
}

resource "azurerm_storage_account" "production" {
  name                     = var.existing_storage_account_name
  resource_group_name      = azurerm_resource_group.platform.name
  location                 = azurerm_resource_group.platform.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = azurerm_resource_group.platform.tags

  lifecycle {
    prevent_destroy = true
  }
}