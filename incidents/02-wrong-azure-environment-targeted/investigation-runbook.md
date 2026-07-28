# Investigation Runbook — Wrong Azure Environment Targeted

## Severity

```text
High — potential unintended production change
```

## Immediate response

If a development or staging pipeline appears to target production:

1. Stop the pipeline before `terraform apply`.
2. Do not rerun the job until configuration is reviewed.
3. Record the pipeline ID, commit SHA, branch or tag, and job logs.
4. Check whether Terraform completed any Azure changes.
5. Run a reviewed Terraform plan against the intended environment.

## Step 1 — Identify the deployment context

Verify:

```text
Git branch or release tag
CI/CD environment name
Terraform backend key
Terraform variable file
Azure subscription ID
Azure tenant ID
Target Resource Group
Azure identity used by the job
```

## Step 2 — Check backend configuration

Expected state keys:

```text
Development: envs/dev/platform.tfstate
Staging: envs/staging/platform.tfstate
Production: envs/prod/platform.tfstate
```

If a development job initializes with the production state key, stop the job.

## Step 3 — Check Terraform variables

Expected environment-to-Resource-Group mapping:

```text
dev     → rg-platform-dev-weu-001
staging → rg-platform-staging-weu-001
prod    → rg-platform-prod-weu-001
```

If the `environment` variable and Resource Group prefix do not match, treat the configuration as invalid.

## Step 4 — Check Azure identity scope

Confirm the identity used by the development pipeline has no role assignment on production resources.

Expected access model:

```text
Dev CI identity     → Dev Resource Group only
Staging CI identity → Staging Resource Group only
Prod CI identity    → Prod Resource Group only
```

## Step 5 — Check production deployment controls

Confirm that production requires:

- Protected branch or approved release tag
- Protected CI/CD environment
- Manual deployment action
- Authorized reviewer
- Production-only credentials
- Reviewed Terraform plan

## Step 6 — Recover safely

If the wrong environment was targeted before apply:

1. Cancel the pipeline.
2. Correct the backend, tfvars file, and environment configuration.
3. Confirm the correct Azure identity.
4. Run `terraform plan` for the intended environment.
5. Review the plan.
6. Restart the approved deployment workflow.

If Terraform applied changes to production:

1. Stop further deployment activity.
2. Review Terraform state and Azure Activity Log.
3. Compare the approved production configuration with current Azure resources.
4. Prepare a reviewed remediation plan.
5. Apply remediation through the production approval process.