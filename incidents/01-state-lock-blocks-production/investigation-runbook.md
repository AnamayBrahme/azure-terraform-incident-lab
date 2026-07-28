# Investigation Runbook — Terraform State Lock

## Severity

```text
Production deployment blocked
```

## Immediate rule

Do not use:

```bash
terraform apply -lock=false
```

The Terraform state lock prevents concurrent writes to the same state file. Bypassing the lock can allow multiple Terraform operations to modify production infrastructure at the same time.

## Step 1 — Record lock metadata

Capture the following values from the error:

```text
Lock ID
State path
Operation type
Lock owner
Terraform version
Lock creation time
```

Example:

```text
Lock ID: 8da21ca2-03d5-fb79-a257-5caa5c942fc3
Owner: gitlab-ci@production-runner-01
Operation: OperationTypeApply
Created: 2026-07-28 09:01:12 UTC
```

## Step 2 — Check CI/CD pipeline status

Check the deployment platform for:

- An active production Terraform pipeline
- A queued pipeline waiting to run
- A job waiting for manual approval
- A recently cancelled job
- A runner crash or timeout
- A retry job using the same production state

If an active deployment matches the lock owner and state path, do not unlock the state.

## Step 3 — Check with the lock owner

If the lock belongs to a named engineer, contact them.

Example question:

```text
Are you currently running Terraform against envs/production/platform.terraform.tfstate?
```

If the lock belongs to a CI/CD runner, confirm whether the related job is still active.

## Step 4 — Classify the lock

| Evidence | Classification | Action |
|---|---|---|
| Matching pipeline is actively applying Terraform | Active lock | Wait or coordinate a safe cancellation |
| Engineer confirms Terraform is running | Active lock | Wait for completion |
| Pipeline was cancelled or runner failed | Likely stale lock | Confirm no retry is active |
| Lock is old and no matching job exists | Stale lock | Use approved unlock procedure |
| Ownership cannot be verified | Unknown risk | Escalate and do not unlock |

## Step 5 — Confirm stale lock conditions

Before unlocking, confirm all of the following:

- No active Terraform apply is using this state
- No queued pipeline will resume the same deployment
- The lock owner is not running Terraform
- The lock ID exactly matches the current error
- The incident has been documented

## Step 6 — Remove confirmed stale lock

Run from the Terraform directory configured for the affected backend:

```bash
terraform force-unlock LOCK_ID
```

Example:

```bash
terraform force-unlock 8da21ca2-03d5-fb79-a257-5caa5c942fc3
```

Terraform asks for confirmation. Verify the lock ID and type:

```text
yes
```

For controlled automation only:

```bash
terraform force-unlock -force 8da21ca2-03d5-fb79-a257-5caa5c942fc3
```

## Step 7 — Reconcile before deployment

Do not run `terraform apply` immediately after unlocking.

First run:

```bash
terraform plan
```

Review all changes because the interrupted deployment could have partially created or modified Azure resources before it stopped.

Only run an approved deployment after reviewing the plan:

```bash
terraform apply
```