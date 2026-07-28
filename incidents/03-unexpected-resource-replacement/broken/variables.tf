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

variable "storage_account_name" {
  description = "Storage Account name. Changing this Azure resource name forces replacement."
  type        = string
  default     = "stplatformproductionweu001"

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage Account names must contain 3 to 24 lowercase letters and numbers."
  }
}