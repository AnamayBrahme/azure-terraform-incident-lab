provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "app" {
  name     = "rg-private-link-prod-weu-001"
  location = "westeurope"

  tags = {
    project     = "azure-terraform-incident-lab"
    incident    = "05-private-endpoint-dns-failure"
    environment = "prod"
    managed_by  = "terraform"
  }
}

resource "azurerm_virtual_network" "app" {
  name                = "vnet-app-prod-weu-001"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  address_space       = ["10.20.0.0/16"]

  tags = azurerm_resource_group.app.tags
}

resource "azurerm_subnet" "application" {
  name                 = "snet-application"
  resource_group_name  = azurerm_resource_group.app.name
  virtual_network_name = azurerm_virtual_network.app.name
  address_prefixes     = ["10.20.1.0/24"]
}

resource "azurerm_subnet" "private_endpoints" {
  name                 = "snet-private-endpoints"
  resource_group_name  = azurerm_resource_group.app.name
  virtual_network_name = azurerm_virtual_network.app.name
  address_prefixes     = ["10.20.2.0/24"]
}

resource "azurerm_storage_account" "app" {
  name                          = "stappdataprodweu001"
  resource_group_name           = azurerm_resource_group.app.name
  location                      = azurerm_resource_group.app.location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  public_network_access_enabled = false
  min_tls_version               = "TLS1_2"

  tags = azurerm_resource_group.app.tags
}

resource "azurerm_private_endpoint" "storage_blob" {
  name                = "pe-storage-blob-prod-weu-001"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  subnet_id           = azurerm_subnet.private_endpoints.id

  private_service_connection {
    name                           = "psc-storage-blob-prod-weu-001"
    private_connection_resource_id = azurerm_storage_account.app.id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }

  tags = azurerm_resource_group.app.tags
}