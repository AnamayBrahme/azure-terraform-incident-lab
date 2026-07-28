# Remediation — Unexpected Resource Replacement

## Root Cause

A production Storage Account naming change was treated as a simple configuration update.

Azure Storage Account names are immutable. Terraform correctly identified that the new name required a new Storage Account.

The plan proposed replacement because Terraform could not rename the existing Azure resource in place.

## Immediate Fix

- Stop the pipeline before apply.
- Keep the existing Storage Account name.
- Add `prevent_destroy = true` to the critical Storage Account.
- Review the plan again.

## Safe Refactor Fix

If only the Terraform resource label changes, add a `moved` block:

```hcl
moved {
  from = azurerm_storage_account.platform
  to   = azurerm_storage_account.production
}
```

Do not use a `moved` block to pretend that two differently named Azure Storage Accounts are the same resource.

## Migration Fix

If a new Storage Account name is mandatory:

1. Create a new Storage Account with a unique name.
2. Configure encryption, networking, diagnostics, tags, and RBAC.
3. Migrate data.
4. Recreate Private Endpoint and Private DNS integration if needed.
5. Update application configuration and secrets.
6. Test health, read/write access, and monitoring.
7. Cut over application traffic.
8. Retain the old account until rollback criteria expire.
9. Destroy the old account only after formal approval.

## CI/CD Prevention

- Generate Terraform plan artifacts for every environment.
- Fail production pipeline if the plan includes delete actions without approval.
- Require manual approval for plans containing replacement actions.
- Add protected production environment controls.
- Require review from platform owner for stateful resources.
- Store a list of critical Terraform resource addresses.
- Add `prevent_destroy` to critical stateful resources.

## Key Lesson

A valid Terraform plan is not automatically a safe plan.

A replacement must be reviewed as a potential migration or outage event.