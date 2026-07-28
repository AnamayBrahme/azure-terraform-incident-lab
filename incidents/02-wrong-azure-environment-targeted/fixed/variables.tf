variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be one of: dev, staging, prod."
  }
}

variable "location" {
  description = "Azure region for this environment."
  type        = string
  default     = "westeurope"
}

variable "resource_group_name" {
  description = "Resource Group name for the selected environment."
  type        = string

  validation {
    condition = (
      var.environment == "dev" && can(regex("^rg-platform-dev-", var.resource_group_name))
    ) || (
      var.environment == "staging" && can(regex("^rg-platform-staging-", var.resource_group_name))
    ) || (
      var.environment == "prod" && can(regex("^rg-platform-prod-", var.resource_group_name))
    )

    error_message = "Resource Group name must match the selected environment prefix."
  }
}

variable "subscription_id" {
  description = "Azure subscription ID for the selected environment. Do not commit real IDs."
  type        = string
  sensitive   = true
}