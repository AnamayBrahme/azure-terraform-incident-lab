# Postmortem — Azure Key Vault Secret Exposure

## Incident Summary

A production database password stored in Azure Key Vault was read by Terraform and passed into an Azure App Service application setting.

The value was retained in Terraform state and printed in a GitLab CI/CD log during troubleshooting.

## Root Cause

The infrastructure design used Terraform as a secret transport mechanism:

```text
Key Vault → Terraform → App Service
```

This meant Terraform handled the secret value and created multiple possible exposure paths.

## Resolution

The exposed password was rotated.

Terraform configuration was changed to create:

- App Service Managed Identity
- Azure RBAC role assignment
- Key Vault reference string

The new design allows App Service to read the secret directly from Key Vault at runtime.

## Prevention

- Do not read secret values with Terraform unless there is an approved exception.
- Do not pass secret values through Terraform variables, locals, outputs, or app settings.
- Use Managed Identity and Key Vault references.
- Restrict access to Terraform state and CI/CD artifacts.
- Use protected and masked CI/CD variables only when unavoidable.
- Add secret detection to merge-request pipelines.
- Rotate secrets immediately after any exposure.

## Key Lesson

Azure Key Vault is not enough if Terraform reads the secret value.

The secret remains protected only when the workload retrieves it directly through an authorized identity.