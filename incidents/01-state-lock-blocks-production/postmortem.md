# Postmortem — Terraform State Lock Blocks Production Deployment

## Root Cause

A production CI/CD job acquired the Terraform Azure Blob remote-state lock and was interrupted before Terraform released it.

The Azure Blob lease remained associated with the production state file, blocking the next Terraform operation.

## Why the Lock Was Correct

The lock protected the production state from concurrent writes.

Without locking, two Terraform deployments could use inconsistent state and make conflicting changes to Azure infrastructure.

## Resolution

The platform team:

1. Reviewed lock metadata.
2. Confirmed no Terraform job was still active.
3. Confirmed the lock was stale.
4. Removed the lock using `terraform force-unlock`.
5. Ran `terraform plan`.
6. Reviewed the plan for partial changes.
7. Continued the approved production deployment.

## Preventive Controls

- Use a separate Terraform state key for each environment.
- Limit production Terraform deployments to one concurrent pipeline.
- Use CI/CD concurrency groups or resource locks.
- Use one controlled Terraform job for `init`, `plan`, and `apply`.
- Use sensible job timeouts and cancellation procedures.
- Restrict state-container access to approved engineers and CI/CD identities.
- Require plan review before production apply.
- Document a state-lock response runbook.

## Key Lesson

A Terraform state lock is a production safety control. Investigate the owner before unlocking, and always review `terraform plan` after recovering from an interrupted deployment.