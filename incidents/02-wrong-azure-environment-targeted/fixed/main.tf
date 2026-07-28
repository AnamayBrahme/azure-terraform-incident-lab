provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}

locals {
  common_tags = {
    project     = "azure-terraform-incident-lab"
    incident    = "02-wrong-azure-environment-targeted"
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "azurerm_resource_group" "platform" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}