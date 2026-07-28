terraform {
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-prod-weu-001"
    storage_account_name = "sttfstateprodweu001"
    container_name       = "tfstate"
    key                  = "envs/production/platform.terraform.tfstate"
  }
}