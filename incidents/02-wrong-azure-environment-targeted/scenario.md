# Incident 02 — Wrong Azure Environment Targeted by CI/CD

## Summary

A CI/CD pipeline intended to deploy development infrastructure accidentally targets the production Azure environment.

The pipeline uses a shared Terraform configuration, but the job is configured with production values for the Azure subscription, Resource Group, Terraform backend state key, or environment variable file.

This creates a risk that a normal development change modifies production infrastructure.

## Environment Model

```text
Development
- Subscription: Azure Development Subscription
- Resource Group: rg-platform-dev-weu-001
- State key: envs/dev/platform.tfstate

Staging
- Subscription: Azure Staging Subscription
- Resource Group: rg-platform-staging-weu-001
- State key: envs/staging/platform.tfstate

Production
- Subscription: Azure Production Subscription
- Resource Group: rg-platform-prod-weu-001
- State key: envs/prod/platform.tfstate
```

## Incident Timeline

```text
10:00 — Developer merges a change intended for development
10:01 — CI/CD pipeline starts the development deployment job
10:02 — Pipeline initializes Terraform with the production backend key
10:03 — Pipeline loads production variable values
10:04 — Terraform plan targets production Resource Group resources
10:05 — Deployment is stopped before apply
```

## Impact

If the pipeline had continued, it could have:

- Modified production Azure resources
- Applied development configuration to production
- Changed production network security rules
- Created unexpected production costs
- Replaced production resources
- Used the wrong Terraform state file
- Bypassed the expected production approval process

## Objective

Design Terraform and CI/CD configuration so that development, staging, and production are isolated.

A development pipeline must not have the Azure permissions, backend configuration, or secrets required to modify production.

## Scope

- Terraform backend separation
- Terraform variable separation
- Azure subscription and Resource Group targeting
- CI/CD branch and environment rules
- Azure RBAC scope
- Production approval controls

No Azure infrastructure is deployed in this incident lab.