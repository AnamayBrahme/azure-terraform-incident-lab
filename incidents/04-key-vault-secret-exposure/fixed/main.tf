provider "azurerm" {
  features {}
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "app" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    project     = "azure-terraform-incident-lab"
    incident    = "04-key-vault-secret-exposure"
    environment = "prod"
    managed_by  = "terraform"
  }
}

resource "azurerm_key_vault" "app" {
  name                       = var.key_vault_name
  location                   = azurerm_resource_group.app.location
  resource_group_name        = azurerm_resource_group.app.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  enable_rbac_authorization  = true
  purge_protection_enabled   = true
  soft_delete_retention_days = 90

  tags = azurerm_resource_group.app.tags
}

resource "azurerm_service_plan" "app" {
  name                = "asp-app-prod-weu-001"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  os_type             = "Linux"
  sku_name            = "P0v3"

  tags = azurerm_resource_group.app.tags
}

resource "azurerm_linux_web_app" "api" {
  name                = var.app_service_name
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  service_plan_id     = azurerm_service_plan.app.id
  https_only          = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    application_stack {
      dotnet_version = "8.0"
    }
  }

  app_settings = {
    DATABASE_PASSWORD = "@Microsoft.KeyVault(SecretUri=${azurerm_key_vault.app.vault_uri}secrets/${var.database_secret_name}/)"
  }

  tags = azurerm_resource_group.app.tags
}

resource "azurerm_role_assignment" "api_reads_key_vault_secrets" {
  scope                = azurerm_key_vault.app.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_linux_web_app.api.identity[0].principal_id
}