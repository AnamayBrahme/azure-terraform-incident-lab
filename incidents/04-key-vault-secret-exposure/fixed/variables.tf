variable "location" {
  description = "Planned Azure region for the incident example."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Planned production Resource Group name."
  type        = string
  default     = "rg-app-prod-weu-001"
}

variable "key_vault_name" {
  description = "Example Key Vault name. Use a globally unique name in a real deployment."
  type        = string
  default     = "kv-app-prod-weu-001"
}

variable "app_service_name" {
  description = "Example App Service name. Use a globally unique name in a real deployment."
  type        = string
  default     = "app-api-prod-weu-001"
}

variable "database_secret_name" {
  description = "Key Vault secret name. This is a secret identifier, not the secret value."
  type        = string
  default     = "database-password"
}