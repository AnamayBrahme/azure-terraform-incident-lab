variable "location" {
  description = "Planned Azure region."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Planned Resource Group name."
  type        = string
  default     = "rg-private-link-prod-weu-001"
}

variable "virtual_network_name" {
  description = "Planned application Virtual Network name."
  type        = string
  default     = "vnet-app-prod-weu-001"
}

variable "storage_account_name" {
  description = "Example Storage Account name; use a globally unique name in a real deployment."
  type        = string
  default     = "stappdataprodweu001"
}