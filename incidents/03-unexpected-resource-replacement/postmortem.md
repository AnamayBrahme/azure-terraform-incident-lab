# Postmortem — Unexpected Terraform Resource Replacement

## Incident Summary

A production Terraform plan proposed destroying and recreating an Azure Storage Account after a naming-standard change.

The replacement was detected during plan review before Terraform apply.

## Root Cause

The Storage Account name changed from:

```text
stplatformprodweu001
```

to:

```text
stplatformproductionweu001
```

Azure Storage Account names are immutable.

Terraform correctly marked the name change as a replacement operation.

## Why This Was Risky

The Storage Account could contain application data and have dependent configuration, including:

- Application connection settings
- RBAC assignments
- Private Endpoints
- Private DNS
- Diagnostic settings
- Monitoring
- Backups

An unreviewed replacement could have caused downtime, broken dependencies, or data loss.

## Resolution

The team stopped the deployment before apply.

The existing Storage Account name was preserved.

A `prevent_destroy` lifecycle rule was added.

A future naming change now requires a documented migration plan rather than an in-place Terraform update.

## Prevention

- Review all Terraform plans before production apply.
- Flag delete and replacement actions in CI/CD.
- Use `prevent_destroy` for critical stateful resources.
- Use `moved` blocks for Terraform address refactoring.
- Do not confuse Terraform label changes with Azure resource-name changes.
- Require an approved migration plan for immutable Azure properties.

## Key Lesson

Terraform plan output is an infrastructure change review.

The `forces replacement` marker must be treated as a potential migration, downtime, or data-loss event.