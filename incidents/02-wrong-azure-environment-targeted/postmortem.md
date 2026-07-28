# Remediation — Wrong Azure Environment Targeted

## Root Cause

The CI/CD job was labelled as a development deployment, but its actual configuration used production values.

The pipeline selected the production Terraform backend key, production Resource Group, and production Azure subscription.

The deployment design relied on naming and human attention rather than technical isolation.

## Immediate Fix

- Stop the incorrect pipeline before apply.
- Correct the Terraform backend configuration.
- Correct the environment-specific variable file.
- Verify the Azure subscription and Resource Group.
- Run a reviewed Terraform plan before restarting deployment.

## Terraform Controls

- Use a unique backend state key for dev, staging, and prod.
- Use separate environment variable files.
- Validate that Resource Group naming matches the selected environment.
- Do not hard-code production values in shared pipeline jobs.
- Keep real environment values outside the repository.

## Azure Controls

- Use a separate Azure identity for each environment.
- Scope each identity to its own Resource Group where possible.
- Do not grant development identities access to production.
- Prefer workload identity or OIDC over long-lived client secrets.

## CI/CD Controls

- Feature branches run validation only.
- The main branch deploys only to development.
- Release tags deploy to staging or prepare production plans.
- Production apply requires a protected environment and manual approval.
- Production credentials are environment-scoped and protected.
- CI/CD jobs print the selected environment, state key, subscription alias, and target Resource Group before plan or apply.

## Pre-Apply Checklist

```text
[ ] Correct branch, tag, or release source
[ ] Correct CI/CD environment name
[ ] Correct Azure subscription
[ ] Correct Terraform backend state key
[ ] Correct Terraform variable file
[ ] Correct target Resource Group
[ ] Correct Azure identity and RBAC scope
[ ] Reviewed Terraform plan
[ ] Production approval recorded, if applicable
```