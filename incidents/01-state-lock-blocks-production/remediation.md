# Remediation — Terraform State Lock

## Immediate remediation

1. Read the Terraform lock error and record its metadata.
2. Check for active production Terraform jobs.
3. Confirm whether the lock is active or stale.
4. Do not bypass locking with `-lock=false`.
5. If the lock is confirmed stale, run `terraform force-unlock` with the exact lock ID.
6. Run `terraform plan` after unlocking.
7. Review the plan before running an approved `terraform apply`.

## Why terraform force-unlock is used carefully

`terraform force-unlock` removes the lock for the current Terraform backend configuration.

It does not change Azure infrastructure directly.

However, unlocking an active Terraform operation could allow two concurrent runs to write to the same state file. This creates a risk of conflicting Azure changes and incorrect Terraform state.

## Why terraform apply -lock=false is rejected

```bash
terraform apply -lock=false
```

This command disables Terraform's concurrency protection.

It can allow multiple applies to write to the same state at once and must not be used as a quick fix in a shared or production environment.

## Recovery validation

After resolving the lock:

```bash
terraform plan
```

Review whether Terraform proposes:

- Expected pending changes
- Changes already partially completed by the interrupted run
- Unexpected replacement or destruction
- Drift caused by partial deployment activity

Only continue after the plan has been reviewed and approved.