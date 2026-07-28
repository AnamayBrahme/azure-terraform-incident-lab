# Incident 01 — Terraform State Lock Blocks a Production Deployment

## Summary

A production Terraform deployment fails because the Azure remote state file is locked.

The platform team uses Terraform with an Azure Blob Storage backend. A previous CI/CD deployment was interrupted after acquiring the Terraform state lock. A second production deployment cannot continue because Terraform detects that the same state file is already locked.

## Environment

```text
Cloud platform: Microsoft Azure
Infrastructure tool: Terraform
Remote backend: Azure Blob Storage
Deployment method: CI/CD pipeline
Environment: Production
State key: envs/production/platform.terraform.tfstate
```

## Timeline

```text
09:00 — Production pipeline A starts terraform apply
09:01 — Pipeline A acquires the Terraform state lock
09:02 — Pipeline runner is interrupted or cancelled
09:05 — Production pipeline B starts
09:05 — Pipeline B fails while attempting to acquire the state lock
```

## Impact

The urgent production infrastructure change cannot be deployed.

The state lock prevents another Terraform process from modifying the same production state concurrently. This is a safety control that avoids conflicting infrastructure changes and possible state corruption.

## Objective

Determine whether the Terraform state lock belongs to an active deployment or is stale.

If the lock is stale, remove it safely, review the resulting Terraform plan, and resume the production deployment through the approved CI/CD process.

## Scope

- Terraform remote state
- Azure Blob Storage backend
- Azure Blob lease-based locking
- CI/CD deployment coordination
- Safe Terraform state recovery

No Azure resources are created for this documentation-based simulation.