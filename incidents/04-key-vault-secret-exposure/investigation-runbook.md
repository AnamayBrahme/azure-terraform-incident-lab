# Investigation Runbook — Secret Exposure Through Terraform or CI/CD

## Severity

```text
Critical — secret must be treated as compromised
```

## Immediate response

1. Stop the unsafe CI/CD pipeline.
2. Do not print Terraform outputs, variables, or environment variables.
3. Rotate or revoke the exposed secret immediately.
4. Restrict access to logs, artifacts, and Terraform state.
5. Replace the Terraform secret-value flow with Managed Identity and Key Vault references.

## Step 1 — Identify all exposure paths

Check:

- Terraform state files and state versions
- Terraform plan files and JSON plan artifacts
- GitLab job logs
- CI/CD artifacts
- Git history
- Terraform outputs
- `.tfvars` and `.env` files
- Local developer files
- Chat messages, screenshots, and tickets

## Step 2 — Determine what leaked

Record:

```text
Secret name
Secret type
Environment
Key Vault name
Exposure location
Exposure time
People or systems with access
Applications using the secret
```

## Step 3 — Rotate the secret

Treat the current value as compromised.

Create a replacement secret value and update the affected system.

Do not rely on deleting a Git commit, log line, or artifact. The old value must no longer be valid.

## Step 4 — Remove secret value from Terraform

Remove:

```hcl
data "azurerm_key_vault_secret" "secret" {
  # ...
}
```

when its `.value` is passed to another Terraform resource.

Remove secret-value outputs and secret-value variables.

Use a Key Vault reference, secret name, URI, or managed identity-based runtime access instead.

## Step 5 — Verify the fixed design

Confirm:

```text
Terraform state does not contain the secret value
Terraform outputs do not reveal the secret value
CI logs do not print secret values
App Service uses a Key Vault reference
App Service Managed Identity has only required Key Vault access
```