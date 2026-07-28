# Remediation — Azure Key Vault Secret Exposure

## Root Cause

Terraform read an Azure Key Vault secret value and passed it into an App Service application setting.

The secret value passed through Terraform and was exposed through Terraform state and CI/CD logs.

## Immediate Fix

- Treat the exposed secret as compromised.
- Rotate or revoke the secret.
- Remove the secret value from Terraform data sources, variables, locals, outputs, and application settings.
- Remove unsafe CI/CD commands such as `echo`, `env`, `terraform output -raw`, and debug tracing around secret handling.

## Secure Terraform Design

Terraform creates:

- Azure Key Vault
- Azure App Service
- System-assigned Managed Identity
- Key Vault Secrets User RBAC assignment
- Key Vault reference string in the App Service configuration

Terraform does not create, read, output, or pass the secret value.

## Runtime Secret Flow

```text
Application starts
    │
    ▼
App Service uses Managed Identity
    │
    ▼
Azure Key Vault verifies RBAC permission
    │
    ▼
Key Vault returns secret directly to App Service
```

## CI/CD Controls

- Use masked and protected variables only when a pipeline must handle a secret.
- Scope production variables to the protected production environment.
- Do not echo secrets or run `env` in deployment jobs.
- Do not enable `set -x` around secret-handling commands.
- Restrict CI/CD log and artifact access.
- Do not upload Terraform state or plan files broadly.
- Run GitLab secret detection in merge-request pipelines.
- Keep `*.tfstate`, `*.tfvars`, `.env`, private keys, and credentials out of Git.

## Key Lesson

Sensitive Terraform output is not the same as secret-free Terraform design.

The safest approach is to ensure Terraform never receives the application secret value.