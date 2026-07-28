variable "location" {
  description = "Planned Azure region for this incident example."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Planned Resource Group name."
  type        = string
  default     = "rg-platform-prod-weu-001"
}

variable "existing_storage_account_name" {
  description = "Immutable name of the existing production Storage Account. Change only through an approved migration."
  type        = string
  default     = "stplatformprodweu001"

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.existing_storage_account_name))
    error_message = "Storage Account names must contain 3 to 24 lowercase letters and numbers."
  }
}