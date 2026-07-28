provider "azurerm" {
  features {}
}

data "azurerm_key_vault_secret" "database_password" {
  name         = "database-password"
  key_vault_id = var.key_vault_id
}

resource "azurerm_linux_web_app" "api" {
  name                = "app-api-prod-weu-001"
  resource_group_name = "rg-app-prod-weu-001"
  location            = "westeurope"
  service_plan_id     = "/subscriptions/00000000-0000-0000-0000-000000000003/resourceGroups/rg-app-prod-weu-001/providers/Microsoft.Web/serverfarms/asp-app-prod-weu-001"
  
  app_settings = {
    DATABASE_PASSWORD = data.azurerm_key_vault_secret.database_password.value
     }
}

output "database_password" {
  description = "Unsafe output included only to demonstrate the incident."
  value       = data.azurerm_key_vault_secret.database_password.value
  sensitive   = true
}