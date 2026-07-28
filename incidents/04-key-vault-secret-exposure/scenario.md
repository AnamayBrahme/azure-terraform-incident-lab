# Incident 04 — Azure Key Vault Secret Appears in Terraform State or CI Logs

## Summary

A production application uses a database password stored in Azure Key Vault.

Terraform reads the secret value from Key Vault and passes it into an Azure App Service application setting. The deployment succeeds, but the secret value becomes visible in Terraform state and is also printed in a CI/CD job log during troubleshooting.

## Environment

```text
Cloud platform: Microsoft Azure
Infrastructure tool: Terraform
Deployment platform: GitLab CI/CD
Secret store: Azure Key Vault
Application platform: Azure App Service
Environment: Production
Secret name: database-password
```

## Unsafe Secret Flow

```text
Azure Key Vault
    │
    │ Terraform reads the secret value
    ▼
Terraform data source
    │
    ├── Terraform state file
    ├── Terraform plan and plan JSON
    ├── CI/CD job logs
    └── App Service application setting
```

## Impact

The database password must be treated as compromised.

Anyone with access to the following locations may have been able to view it:

- Terraform state storage
- Terraform plan artifacts
- GitLab CI/CD job logs
- Git history, if committed
- Developer laptops or temporary files

## Objective

Redesign the deployment so Terraform does not read, store, output, or pass the secret value.

Terraform must provision only:

- Azure Key Vault
- Azure App Service
- Managed Identity
- Azure RBAC access
- Key Vault reference string

The App Service must retrieve the secret directly from Key Vault at runtime.

## Safety Boundary

This is a documentation and Terraform-validation lab.

No real secret values, Azure subscription IDs, Key Vaults, App Services, or CI/CD credentials are used.